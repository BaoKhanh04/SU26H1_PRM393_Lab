// ============================================================
// File: voucherRoutes.js
// ============================================================

const express = require('express');
const router = express.Router();
const voucherController = require('../controllers/voucherController');
const { protect } = require('../middleware/auth');

// Lấy danh sách voucher (cần auth - chỉ user đăng nhập mới thấy).
router.get('/', protect, voucherController.getAllVouchers);

// Áp dụng voucher vào đơn hàng.
router.post('/apply', protect, voucherController.applyVoucher);

// Đánh dấu voucher đã sử dụng (sau khi checkout thành công).
router.post('/mark-used', protect, voucherController.markVoucherUsed);

// Tạo voucher (admin / seed).
router.post('/', protect, voucherController.createVoucher);

module.exports = router;