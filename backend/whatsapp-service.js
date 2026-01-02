const twilio = require('twilio');
const { twilio: twilioConfig } = require('./config');

const client = twilio(
  twilioConfig.accountSid,
  twilioConfig.authToken
);

const sendMessage = async (to, message) => {
  return client.messages.create({
    from: twilioConfig.whatsappFrom,
    to: `whatsapp:${to}`,
    body: message,
  });
};

module.exports = { sendMessage };
