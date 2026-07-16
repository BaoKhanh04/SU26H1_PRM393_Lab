// ============================================================
// File: reviewRoutes.js
// ============================================================

const express = require('express');
const router = express.Router();
const reviewController = require('../controllers/reviewController');
const { protect } = require('../middleware/auth');

// Tất cả review đều cần đăng nhập.
router.post('/', protect, reviewController.createReview);
router.get('/', protect, reviewController.getProductReviews);
router.delete('/:id', protect, reviewController.deleteReview);

module.exports = router;