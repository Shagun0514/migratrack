const express = require('express');
const router = express.Router();
const {
  logAttack,
  getAttacks,
  getAttackById,
  updateAttack,
  deleteAttack
} = require('../controllers/attackController');
const { protect } = require('../middleware/authMiddleware');

router.use(protect); // All routes are protected

router.route('/')
  .post(logAttack)
  .get(getAttacks);

router.route('/:id')
  .get(getAttackById)
  .put(updateAttack)
  .delete(deleteAttack);

module.exports = router;
