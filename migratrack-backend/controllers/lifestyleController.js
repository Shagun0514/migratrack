const LifestyleLog = require('../models/LifestyleLog');
const { getWeatherData } = require('../config/weather');
const User = require('../models/User');

// @desc    Log/Update daily lifestyle data
// @route   POST /api/lifestyle
// @access  Private
exports.logLifestyle = async (req, res) => {
  try {
    const { date, waterIntake, sleepHours, caffeine, alcohol, exercise } = req.body;

    // Get weather data if user has location
    let weatherData = null;
    const user = await User.findById(req.user.id);
    
    if (user.location && user.location.latitude && user.location.longitude) {
      weatherData = await getWeatherData(
        user.location.latitude,
        user.location.longitude
      );
    }

    // Check if log exists for this date
    const existingLog = await LifestyleLog.findOne({
      userId: req.user.id,
      date: new Date(date).setHours(0, 0, 0, 0)
    });

    let lifestyleLog;

    if (existingLog) {
      // Update existing log
      existingLog.waterIntake = waterIntake !== undefined ? waterIntake : existingLog.waterIntake;
      existingLog.sleepHours = sleepHours !== undefined ? sleepHours : existingLog.sleepHours;
      existingLog.caffeine = caffeine !== undefined ? caffeine : existingLog.caffeine;
      existingLog.alcohol = alcohol !== undefined ? alcohol : existingLog.alcohol;
      existingLog.exercise = exercise !== undefined ? exercise : existingLog.exercise;
      existingLog.weatherData = weatherData || existingLog.weatherData;
      
      lifestyleLog = await existingLog.save();
    } else {
      // Create new log
      lifestyleLog = await LifestyleLog.create({
        userId: req.user.id,
        date: new Date(date).setHours(0, 0, 0, 0),
        waterIntake,
        sleepHours,
        caffeine,
        alcohol,
        exercise,
        weatherData
      });
    }

    res.status(200).json({
      success: true,
      message: 'Lifestyle data logged successfully',
      lifestyleLog
    });
  } catch (error) {
    console.error('Log lifestyle error:', error);
    res.status(500).json({
      success: false,
      message: 'Error logging lifestyle data',
      error: error.message
    });
  }
};

// @desc    Get lifestyle logs for user
// @route   GET /api/lifestyle
// @access  Private
exports.getLifestyleLogs = async (req, res) => {
  try {
    const { startDate, endDate, limit } = req.query;

    let query = { userId: req.user.id };

    // Filter by date range if provided
    if (startDate || endDate) {
      query.date = {};
      if (startDate) query.date.$gte = new Date(startDate);
      if (endDate) query.date.$lte = new Date(endDate);
    }

    const logs = await LifestyleLog.find(query)
      .sort({ date: -1 })
      .limit(limit ? parseInt(limit) : 30);

    res.status(200).json({
      success: true,
      count: logs.length,
      logs
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching lifestyle logs',
      error: error.message
    });
  }
};

// @desc    Get today's lifestyle log
// @route   GET /api/lifestyle/today
// @access  Private
exports.getTodayLog = async (req, res) => {
  try {
    const today = new Date().setHours(0, 0, 0, 0);

    const log = await LifestyleLog.findOne({
      userId: req.user.id,
      date: today
    });

    if (!log) {
      return res.status(404).json({
        success: false,
        message: 'No log found for today'
      });
    }

    res.status(200).json({
      success: true,
      log
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching today\'s log',
      error: error.message
    });
  }
};
