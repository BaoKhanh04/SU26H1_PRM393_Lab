// ============================================================
// File: favoriteRoutes.js
// ============================================================

const express = require('express');
const router = express.Router();
const favoriteController = require('../controllers/favoriteController');
const { protect } = require('../middleware/auth');

// Đặt /check/:id TRƯỚC /:id để tránh bị match nhầm.
router.get('/check/:productId', protect, favoriteController.checkFavorite);

router.get('/', protect, favoriteController.getFavorites);
router.post('/', protect, favoriteController.addFavorite);
router.delete('/:productId', protect, favoriteController.removeFavorite);

module.exports = router;