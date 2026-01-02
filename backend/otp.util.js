const connectDB = require('./db');

const OTP_EXPIRY_MIN = 10;

const generateOtp = () =>
  Math.floor(100000 + Math.random() * 900000).toString();

const saveOtp = async (contact, type, otp) => {
  const db = await connectDB();
  const col = db.collection('otp_requests');

  await col.deleteMany({ contact, type });

  await col.insertOne({
    contact,
    type,
    otp,
    createdAt: new Date(),
    expiresAt: new Date(Date.now() + OTP_EXPIRY_MIN * 60000),
  });
};

const verifyOtp = async (contact, type, otp) => {
  const db = await connectDB();
  const col = db.collection('otp_requests');

  const record = await col.findOne({ contact, type, otp });
  if (!record) return { ok: false, msg: 'Invalid OTP' };

  if (new Date() > record.expiresAt)
    return { ok: false, msg: 'OTP expired' };

  await col.deleteMany({ contact, type });
  return { ok: true };
};

module.exports = { generateOtp, saveOtp, verifyOtp };
