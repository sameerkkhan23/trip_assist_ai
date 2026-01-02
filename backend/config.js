module.exports = {
  mongoURI: process.env.MONGO_URI,
  twilio: {
    accountSid: process.env.TWILIO_ACCOUNT_SID,
    authToken: process.env.TWILIO_AUTH_TOKEN,
    whatsappFrom: process.env.TWILIO_WHATSAPP_FROM,
  },
  jwtSecret: process.env.JWT_SECRET,
};
