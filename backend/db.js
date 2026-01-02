const { MongoClient } = require('mongodb');
const { mongoURI } = require('./config');

const connectDB = async () => {
  const client = await MongoClient.connect(mongoURI);
  return client.db();
};

module.exports = connectDB;
