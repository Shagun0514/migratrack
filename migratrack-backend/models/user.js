const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Please provide a name'],
    trim: true
  },
  email: {
    type: String,
    required: [true, 'Please provide an email'],
    unique: true,
    lowercase: true,
    match: [/^\w+([.-]?\w+)*@\w+([.-]?\w+)*(\.\w{2,3})+$/, 'Please provide a valid email']
  },
  phoneNumber: {
    type: String,
    required: [true, 'Please provide a phone number']
  },
  password: {
    type: String,
    required: [true, 'Please provide a password'],
    minlength: 6,
    select: false
  },
  location: {
    address: String,
    latitude: Number,
    longitude: Number
  },
  profile: {
    firstName: String,
    surname: String,
    birthdate: Date,
    trackPeriod: { type: Boolean, default: false },
    optInResearch: { type: Boolean, default: false },
    optInEmails: { type: Boolean, default: false }
  },
  attackFreeStreak: {
    type: Number,
    default: 0
  },
  dateOfBirth: {
  type: String,
  default: null
},
periodTracking: {
  type: Boolean,
  default: false
},
  lastAttackDate: Date,
  createdAt: {
    type: Date,
    default: Date.now
  }
}, { timestamps: true });

userSchema.pre('save', async function(next) {
  if (!this.isModified('password')) return next();
  const salt = await bcrypt.genSalt(10);
  this.password = await bcrypt.hash(this.password, salt);
});

userSchema.methods.matchPassword = async function(enteredPassword) {
  return await bcrypt.compare(enteredPassword, this.password);
};

userSchema.methods.updateStreakDays = function() {
  if (this.lastAttackDate) {
    const today = new Date();
    const lastAttack = new Date(this.lastAttackDate);
    const diffTime = Math.abs(today - lastAttack);
    this.attackFreeStreak = Math.floor(diffTime / (1000 * 60 * 60 * 24));
  }
  return this.attackFreeStreak;
};

module.exports = mongoose.model('User', userSchema);
