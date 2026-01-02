require('dotenv').config();
const express = require('express');
const bodyParser = require('body-parser');
const cors = require('cors');
const multer = require('multer');
const pdf = require('pdf-parse');
const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const { ObjectId } = require('mongodb');
const nodemailer = require('nodemailer');

const connectDB = require('./db');
const { sendMessage, sendWelcomeMessage } = require('./whatsapp-service');
const { generateOtp, saveOtp, verifyOtp } = require('./otp.util');

const app = express();
const router = express.Router();
const port = 3000;
const upload = multer({ storage: multer.memoryStorage() });

const JWT_SECRET = 'your-super-secret-key-that-is-long-and-secure';

/* ===================== MIDDLEWARE ===================== */
app.use(cors());
app.use(bodyParser.json());
app.use('/api', router);

/* ===================== EMAIL SETUP ===================== */
const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: 'your-email@gmail.com',
    pass: 'your-email-password', // use app password
  },
});

/* ===================== JWT MIDDLEWARE ===================== */
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  if (!token) return res.sendStatus(401);

  jwt.verify(token, JWT_SECRET, (err, user) => {
    if (err) return res.sendStatus(403);
    req.user = user;
    next();
  });
};

/* ===================== AUTH ROUTES ===================== */

/* --- Signup --- */
router.post('/auth/signup', async (req, res) => {
  try {
    const { name, email, phone, password } = req.body;
    if (!name || !email || !phone || !password)
      return res.status(400).json({ message: 'All fields required' });

    const db = await connectDB();
    if (await db.collection('users').findOne({ email }))
      return res.status(409).json({ message: 'User already exists' });

    const hashedPassword = await bcrypt.hash(password, 10);
    const result = await db.collection('users').insertOne({
      name,
      email,
      phone,
      password: hashedPassword,
      createdAt: new Date(),
    });

    const token = jwt.sign({ userId: result.insertedId }, JWT_SECRET, {
      expiresIn: '24h',
    });

    res.status(201).json({ token });
  } catch (err) {
    res.status(500).json({ message: 'Signup failed' });
  }
});

/* --- Login --- */
router.post('/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const db = await connectDB();

    const user = await db.collection('users').findOne({ email });
    if (!user || !(await bcrypt.compare(password, user.password)))
      return res.status(401).json({ message: 'Invalid credentials' });

    const token = jwt.sign({ userId: user._id }, JWT_SECRET, {
      expiresIn: '24h',
    });

    res.json({ token });
  } catch (err) {
    res.status(500).json({ message: 'Login error' });
  }
});

/* --- Send OTP (Auth / Forgot / Login) --- */
router.post('/auth/send-otp', async (req, res) => {
  const { contact, method } = req.body;
  if (!contact || !method)
    return res.status(400).json({ message: 'Contact & method required' });

  const otp = generateOtp();
  await saveOtp(contact, 'AUTH', otp);

  if (method === 'email') {
    await transporter.sendMail({
      to: contact,
      subject: 'Your OTP',
      text: `Your OTP is ${otp}. Valid for 10 minutes.`,
    });
  } else {
    await sendMessage(contact, `Your OTP is ${otp}. Valid for 10 minutes.`);
  }

  res.json({ message: 'OTP sent successfully' });
});

/* --- Verify OTP (Auth) --- */
router.post('/auth/verify-otp', async (req, res) => {
  const { contact, otp } = req.body;

  const result = await verifyOtp(contact, 'AUTH', otp);
  if (!result.ok)
    return res.status(400).json({ message: result.msg });

  const token = jwt.sign({ contact }, JWT_SECRET, { expiresIn: '24h' });
  res.json({ token });
});

/* ===================== STATS ===================== */
router.get('/stats', authenticateToken, async (req, res) => {
  const db = await connectDB();
  const [itineraries, travelers, notifications] = await Promise.all([
    db.collection('itineraries').countDocuments(),
    db.collection('travelers').countDocuments(),
    db.collection('notifications').countDocuments(),
  ]);

  res.json({ itineraries, travelers, notifications });
});

/* ===================== ITINERARIES ===================== */

router.get('/itineraries', authenticateToken, async (req, res) => {
  const db = await connectDB();
  const data = await db
    .collection('itineraries')
    .find({})
    .sort({ createdAt: -1 })
    .toArray();
  res.json(data);
});

router.post(
  '/itineraries/upload',
  authenticateToken,
  upload.single('itinerary'),
  async (req, res) => {
    try {
      const { title, destination, startDate, endDate, travelerType } = req.body;
      if (!req.file)
        return res.status(400).json({ message: 'File required' });

      let days = [];
      if (req.file.mimetype === 'application/pdf') {
        const data = await pdf(req.file.buffer);
        days.push({ day: 1, activities: [{ description: data.text }] });
      }

      const db = await connectDB();
      const result = await db.collection('itineraries').insertOne({
        title,
        destination,
        startDate: new Date(startDate),
        endDate: new Date(endDate),
        travelerType,
        days,
        createdAt: new Date(),
      });

      res.status(201).json({ id: result.insertedId });
    } catch (err) {
      res.status(500).json({ message: 'Upload failed' });
    }
  }
);

/* ===================== TRAVELERS ===================== */

router.post('/travelers/send-otp', authenticateToken, async (req, res) => {
  const { phone } = req.body;
  if (!phone) return res.status(400).json({ message: 'Phone required' });

  const otp = generateOtp();
  await saveOtp(phone, 'TRAVELER', otp);
  await sendMessage(phone, `Your traveler OTP is ${otp}`);

  res.json({ message: 'Traveler OTP sent' });
});

router.post(
  '/itineraries/:itineraryId/travelers',
  authenticateToken,
  async (req, res) => {
    const { itineraryId } = req.params;
    const { name, phone, otp } = req.body;

    const verify = await verifyOtp(phone, 'TRAVELER'
