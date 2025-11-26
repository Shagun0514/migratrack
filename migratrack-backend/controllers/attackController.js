const Attack = require('../models/Attack');
const User = require('../models/User');
const { getWeatherData } = require('../config/weather');

// @desc    Log new migraine attack
// @route   POST /api/attacks
// @access  Private
exports.logAttack = async (req, res) => {
  try {
    const { date, symptoms, duration, intensity, notes } = req.body;

    // Get weather data if user has location
    let weatherConditions = null;
    const user = await User.findById(req.user.id);
    
    if (user.location && user.location.latitude && user.location.longitude) {
      weatherConditions = await getWeatherData(
        user.location.latitude,
        user.location.longitude
      );
    }

    // Create attack
    const attack = await Attack.create({
      userId: req.user.id,
      date,
      symptoms,
      duration,
      intensity,
      notes,
      weatherConditions
    });

    // Update user's last attack date and streak
    user.lastAttackDate = date;
    user.attackFreeStreak = 0; // Reset streak
    await user.save();

    res.status(201).json({
      success: true,
      message: 'Attack logged successfully',
      attack
    });
  } catch (error) {
    console.error('Log attack error:', error);
    res.status(500).json({
      success: false,
      message: 'Error logging attack',
      error: error.message
    });
  }
};

// @desc    Get all attacks for user
// @route   GET /api/attacks
// @access  Private
exports.getAttacks = async (req, res) => {
  try {
    const { startDate, endDate, limit } = req.query;

    let query = { userId: req.user.id };

    // Filter by date range if provided
    if (startDate || endDate) {
      query.date = {};
      if (startDate) query.date.$gte = new Date(startDate);
      if (endDate) query.date.$lte = new Date(endDate);
    }

    const attacks = await Attack.find(query)
      .sort({ date: -1 })
      .limit(limit ? parseInt(limit) : 100);

    res.status(200).json({
      success: true,
      count: attacks.length,
      attacks
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching attacks',
      error: error.message
    });
  }
};

// @desc    Get single attack by ID
// @route   GET /api/attacks/:id
// @access  Private
exports.getAttackById = async (req, res) => {
  try {
    const attack = await Attack.findById(req.params.id);

    if (!attack) {
      return res.status(404).json({
        success: false,
        message: 'Attack not found'
      });
    }

    // Make sure attack belongs to user
    if (attack.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to access this attack'
      });
    }

    res.status(200).json({
      success: true,
      attack
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error fetching attack',
      error: error.message
    });
  }
};

// @desc    Update attack
// @route   PUT /api/attacks/:id
// @access  Private
exports.updateAttack = async (req, res) => {
  try {
    let attack = await Attack.findById(req.params.id);

    if (!attack) {
      return res.status(404).json({
        success: false,
        message: 'Attack not found'
      });
    }

    // Make sure attack belongs to user
    if (attack.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to update this attack'
      });
    }

    attack = await Attack.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true
    });

    res.status(200).json({
      success: true,
      message: 'Attack updated successfully',
      attack
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error updating attack',
      error: error.message
    });
  }
};

// @desc    Delete attack
// @route   DELETE /api/attacks/:id
// @access  Private
exports.deleteAttack = async (req, res) => {
  try {
    const attack = await Attack.findById(req.params.id);

    if (!attack) {
      return res.status(404).json({
        success: false,
        message: 'Attack not found'
      });
    }

    // Make sure attack belongs to user
    if (attack.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Not authorized to delete this attack'
      });
    }

    await attack.deleteOne();

    res.status(200).json({
      success: true,
      message: 'Attack deleted successfully'
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error deleting attack',
      error: error.message
    });
  }
};
