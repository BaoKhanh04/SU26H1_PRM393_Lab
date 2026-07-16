// ============================================================
// File: productRoutes.js
// Mô tả: Định nghĩa các route CRUD sản phẩm.
// Mount ở prefix /api/products (xem server.js).
// ============================================================

const express = require('express');
const router = express.Router();

const productController = require('../controllers/productController');
const { protect } = require('../middleware/auth');

// ============================================================
// Routes công khai (không cần token):
//
// GET /api/products - Lấy tất cả (có ?q= để search, ?sort= để sort).
// GET /api/products/:id - Lấy 1 sản phẩm theo id.
// ============================================================
router.get('/', productController.getAllProducts);
router.get('/:id', productController.getProductById);

// ============================================================
// Routes yêu cầu đăng nhập (có token):
//
// POST   /api/products        - Tạo mới.
// PUT    /api/products/:id    - Cập nhật.
// DELETE /api/products/:id    - Xóa.
// ============================================================
router.post('/', protect, productController.createProduct);
router.put('/:id', protect, productController.updateProduct);
router.delete('/:id', protect, productController.deleteProduct);

// Export router.
module.exports = router;