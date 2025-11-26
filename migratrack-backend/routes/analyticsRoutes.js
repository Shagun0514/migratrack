const express = require('express');
const router = express.Router();
const {
  getMonthlyAnalytics,
  getWeeklyFrequency,
  getWeatherBasedAdvice,
  getTriggerAnalysis
} = require('../controllers/analyticsController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect); // All routes are protected

router.get('/monthly', getMonthlyAnalytics);
router.get('/weekly', getWeeklyFrequency);
router.get('/weather-advice', getWeatherBasedAdvice);
router.get('/triggers', getTriggerAnalysis);

module.exports = router;
