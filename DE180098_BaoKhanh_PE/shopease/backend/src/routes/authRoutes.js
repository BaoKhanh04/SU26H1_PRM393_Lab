// ============================================================
// File: authRoutes.js
// Mô tả: Định nghĩa các route liên quan đến xác thực.
// Mount ở prefix /api/auth (xem server.js).
// ============================================================

// Import express để tạo router.
const express = require('express');
const router = express.Router();

// Import controller và middleware.
const authController = require('../controllers/authController');
const { protect } = require('../middleware/auth');

// ============================================================
// POST /api/auth/register
// Đăng ký tài khoản mới. Không cần token.
// Body: { fullName, email, password }
// ============================================================
router.post('/register', authController.register);

// ============================================================
// POST /api/auth/login
// Đăng nhập. Không cần token.
// Body: { email, password }
// Trả về: { token, user }.
// ============================================================
router.post('/login', authController.login);

// ============================================================
// GET /api/auth/me
// Lấy thông tin user hiện tại.
// BẮT BUỘC có token (middleware protect chạy trước).
// Header: Authorization: Bearer <token>
// ============================================================
router.get('/me', protect, authController.getMe);

// ============================================================
// PUT /api/auth/profile
// Cập nhật thông tin cá nhân (fullName, phone, address, avatar).
// BẮT BUỘC có token.
// Body: { fullName?, phone?, address?, avatar? }.
// ============================================================
router.put('/profile', protect, authController.updateProfile);

// Export router để server.js mount.
module.exports = router;