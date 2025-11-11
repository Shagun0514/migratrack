const express = require('express');
const router = express.Router();
const {
  logLifestyle,
  getLifestyleLogs,
  getTodayLog
} = require('../controllers/lifestyleController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect); // All routes are protected

router.post('/', logLifestyle);
router.get('/', getLifestyleLogs);
router.get('/today', getTodayLog);

module.exports = router;
