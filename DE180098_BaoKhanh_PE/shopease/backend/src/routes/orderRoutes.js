// ============================================================
// File: orderRoutes.js
// Mô tả: Định nghĩa các route liên quan đến đơn hàng.
// Mount ở prefix /api/orders.
//
// TẤT CẢ route orders đều yêu cầu đăng nhập (có token).
// ============================================================

const express = require('express');
const router = express.Router();

const orderController = require('../controllers/orderController');
const { protect } = require('../middleware/auth');

// ============================================================
// QUAN TRỌNG: Route /revenue PHẢI đặt TRƯỚC /:id.
// Nếu đặt sau, request GET /api/orders/revenue sẽ bị match với
// /:id (với id = "revenue") -> controller getAllOrders.
// ============================================================

// GET /api/orders/revenue
// Tính doanh thu với filter day/month/year qua query string.
router.get('/revenue', protect, orderController.getRevenue);

// GET /api/orders/revenue-chart
// Lấy dữ liệu doanh thu theo ngày (để vẽ biểu đồ).
router.get('/revenue-chart', protect, orderController.getRevenueChart);

// POST /api/orders
// Tạo đơn hàng mới (Checkout).
router.post('/', protect, orderController.createOrder);

// GET /api/orders
// Lấy tất cả đơn hàng của user hiện tại.
router.get('/', protect, orderController.getAllOrders);

// Export router.
module.exports = router;