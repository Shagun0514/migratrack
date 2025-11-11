const mongoose = require('mongoose');

const lifestyleLogSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  date: {
    type: Date,
    required: true,
    default: Date.now
  },
  waterIntake: { type: Number, default: 0, min: 0, max: 10 },
  sleepHours: { type: Number, default: 0, min: 0, max: 24 },
  caffeine: { type: Boolean, default: false },
  alcohol: { type: Boolean, default: false },
  exercise: { type: Boolean, default: false },
  weatherData: {
    temperature: Number,
    humidity: Number,
    pressure: Number,
    cloudiness: Number
  }
}, { timestamps: true });

lifestyleLogSchema.index({ userId: 1, date: 1 }, { unique: true });

module.exports = mongoose.model('LifestyleLog', lifestyleLogSchema);
