const Attack = require('../models/Attack');
const LifestyleLog = require('../models/LifestyleLog');
const User = require('../models/User');
const { getWeatherData, getWeatherAdvice } = require('../config/weather');

// @desc    Get monthly attack summary
// @route   GET /api/analytics/monthly
// @access  Private
exports.getMonthlyAnalytics = async (req, res) => {
  try {
    const { year, month } = req.query;

    const startDate = new Date(year, month - 1, 1);
    const endDate = new Date(year, month, 0, 23, 59, 59);

    const attacks = await Attack.find({
      userId: req.user.id,
      date: { $gte: startDate, $lte: endDate }
    });

    // Calculate analytics
    const totalAttacks = attacks.length;
    const avgIntensity = attacks.length > 0
      ? attacks.reduce((sum, a) => sum + (a.intensity || 0), 0) / attacks.length
      : 0;

    // Most common symptoms
    const symptomCounts = {};
    attacks.forEach(attack => {
      if (attack.symptoms) {
        attack.symptoms.forEach((severity, symptom) => {
          symptomCounts[symptom] = (symptomCounts[symptom] || 0) + 1;
        });
      }
    });

    const topSymptoms = Object.entries(symptomCounts)
      .sort((a, b) => b[1] - a[1])
      .slice(0, 5)
      .map(([symptom, count]) => ({ symptom, count }));

    res.status(200).json({
      success: true,
      analytics: {
        totalAttacks,
        avgIntensity: Math.round(avgIntensity * 10) / 10,
        topSymptoms,
        attacks
      }
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error generating monthly analytics',
      error: error.message
    });
  }
};

// @desc    Get weekly attack frequency
// @route   GET /api/analytics/weekly
// @access  Private
exports.getWeeklyFrequency = async (req, res) => {
  try {
    const today = new Date();
    const lastWeek = new Date(today.getTime() - 7 * 24 * 60 * 60 * 1000);

    const attacks = await Attack.find({
      userId: req.user.id,
      date: { $gte: lastWeek, $lte: today }
    }).sort({ date: 1 });

    // Group by day
    const dailyCounts = {};
    for (let i = 0; i < 7; i++) {
      const date = new Date(lastWeek.getTime() + i * 24 * 60 * 60 * 1000);
      const dateKey = date.toISOString().split('T')[0];
      dailyCounts[dateKey] = 0;
    }

    attacks.forEach(attack => {
      const dateKey = new Date(attack.date).toISOString().split('T')[0];
      if (dailyCounts[dateKey] !== undefined) {
        dailyCounts[dateKey]++;
      }
    });

    res.status(200).json({
      success: true,
      weeklyData: dailyCounts
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error generating weekly frequency',
      error: error.message
    });
  }
};

// @desc    Get weather-based advice
// @route   GET /api/analytics/weather-advice
// @access  Private
exports.getWeatherBasedAdvice = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);

    // Default to Delhi coordinates if user location not set
    let latitude = 28.6139; // Delhi
    let longitude = 77.2090; // Delhi
    
    if (user.location && user.location.latitude && user.location.longitude) {
      latitude = user.location.latitude;
      longitude = user.location.longitude;
    }

    const weatherData = await getWeatherData(latitude, longitude);
    const advice = getWeatherAdvice(weatherData);
    const { getAQILevel } = require('../config/weather');
    const aqiLevel = getAQILevel(weatherData.aqi);

    res.status(200).json({
      success: true,
      weather: {
        temperature: weatherData.temperature,
        feelsLike: weatherData.feelsLike,
        pressure: weatherData.pressure,
        humidity: weatherData.humidity,
        description: weatherData.description,
        aqi: weatherData.aqi,
        aqiLevel: aqiLevel,
        windSpeed: weatherData.windSpeed,
      },
      advice
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error generating weather advice',
      error: error.message
    });
  }
};


// @desc    Get trigger analysis
// @route   GET /api/analytics/triggers
// @access  Private
exports.getTriggerAnalysis = async (req, res) => {
  try {
    const attacks = await Attack.find({ userId: req.user.id })
      .sort({ date: -1 })
      .limit(50);

    const lifestyleLogs = await LifestyleLog.find({ userId: req.user.id })
      .sort({ date: -1 })
      .limit(50);

    // Analyze correlations
    const triggers = {
      weather: { lowPressure: 0, highTemp: 0, highHumidity: 0 },
      lifestyle: { lowSleep: 0, caffeine: 0, alcohol: 0, noExercise: 0 }
    };

    attacks.forEach(attack => {
      if (attack.weatherConditions) {
        if (attack.weatherConditions.pressure < 1000) triggers.weather.lowPressure++;
        if (attack.weatherConditions.temperature > 35) triggers.weather.highTemp++;
        if (attack.weatherConditions.humidity > 80) triggers.weather.highHumidity++;
      }
    });

    // Find lifestyle logs around attack dates
    attacks.forEach(attack => {
      const attackDate = new Date(attack.date).setHours(0, 0, 0, 0);
      const log = lifestyleLogs.find(l => 
        new Date(l.date).setHours(0, 0, 0, 0) === attackDate
      );

      if (log) {
        if (log.sleepHours < 6) triggers.lifestyle.lowSleep++;
        if (log.caffeine) triggers.lifestyle.caffeine++;
        if (log.alcohol) triggers.lifestyle.alcohol++;
        if (!log.exercise) triggers.lifestyle.noExercise++;
      }
    });

    res.status(200).json({
      success: true,
      triggers,
      totalAttacksAnalyzed: attacks.length
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Error analyzing triggers',
      error: error.message
    });
  }
};
