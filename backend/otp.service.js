const connectDB = require("./db");

const OTP_EXPIRY_MINUTES = 5;

const generateOtp = () =>
  Math.floor(100000 + Math.random() * 900000).toString();

const saveOtp = async (phone, otp) => {
  const db = await connectDB();
  const collection = db.collection("otp_requests");

  await collection.deleteMany({ phone });

  await collection.insertOne({
    phone,
    otp,
    createdAt: new Date(),
    expiresAt: new Date(Date.now() + OTP_EXPIRY_MINUTES * 60000)
  });
};

const verifyOtp = async (phone, otp) => {
  const db = await connectDB();
  const collection = db.collection("otp_requests");

  const record = await collection.findOne({ phone, otp });

  if (!record) return { success: false, message: "Invalid OTP" };

  if (record.expiresAt < new Date())
    return { success: false, message: "OTP expired" };

  await collection.deleteMany({ phone });

  return { success: true };
};

module.exports = {
  generateOtp,
  saveOtp,
  verifyOtp
};
