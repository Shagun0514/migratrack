const mongoose = require('mongoose');

const attackSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  date: {
    type: Date,
    required: true
  },
  symptoms: {
    type: Map,
    of: Number,
    required: true
  },
  duration: Number,
  intensity: { type: Number, min: 1, max: 10 },
  notes: String,
  weatherConditions: {
    temperature: Number,
    humidity: Number,
    pressure: Number,
    cloudiness: Number
  }
}, { timestamps: true });

attackSchema.index({ userId: 1, date: -1 });

module.exports = mongoose.model('Attack', attackSchema);
