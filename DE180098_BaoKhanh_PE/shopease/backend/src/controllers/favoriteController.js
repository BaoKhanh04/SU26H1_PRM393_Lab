// ============================================================
// File: favoriteController.js
// Mô tả: Controller xử lý sản phẩm yêu thích của user.
//
// Endpoint: /api/favorites
//
// 4 hàm:
//   - POST   /api/favorites       : Thêm vào yêu thích.
//   - DELETE /api/favorites/:id   : Bỏ yêu thích.
//   - GET    /api/favorites       : Lấy danh sách yêu thích của user.
//   - GET    /api/favorites/check/:productId : Kiểm tra 1 sp có được thích không.
// ============================================================

const Favorite = require('../models/Favorite');
const Product = require('../models/Product');

// ============================================================
// POST /api/favorites - Thêm sản phẩm vào yêu thích.
// Body: { productId }.
// ============================================================
exports.addFavorite = async (req, res, next) => {
  try {
    const { productId } = req.body;
    if (!productId) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu productId.',
      });
    }

    // Kiểm tra sản phẩm có tồn tại không.
    const product = await Product.findById(productId);
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Sản phẩm không tồn tại.',
      });
    }

    // Dùng try-catch để bắt lỗi duplicate (đã thích rồi thì bỏ qua).
    try {
      const favorite = await Favorite.create({
        userId: req.user.id,
        productId,
      });
      return res.status(201).json({
        success: true,
        message: 'Đã thêm vào yêu thích.',
        data: { favorite },
      });
    } catch (err) {
      // E11000 = duplicate key (đã thích rồi) -> trả về success.
      if (err.code === 11000) {
        return res.status(200).json({
          success: true,
          message: 'Sản phẩm đã có trong yêu thích.',
        });
      }
      throw err;
    }
  } catch (error) {
    next(error);
  }
};

// ============================================================
// DELETE /api/favorites/:productId - Bỏ yêu thích.
// ============================================================
exports.removeFavorite = async (req, res, next) => {
  try {
    const result = await Favorite.findOneAndDelete({
      userId: req.user.id,
      productId: req.params.productId,
    });

    // result = null nếu không tìm thấy (chưa thích) -> vẫn success.
    res.status(200).json({
      success: true,
      message: result ? 'Đã bỏ yêu thích.' : 'Sản phẩm chưa có trong yêu thích.',
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// GET /api/favorites - Lấy danh sách yêu thích của user hiện tại.
// Trả về list product đầy đủ (đã populate).
// ============================================================
exports.getFavorites = async (req, res, next) => {
  try {
    // Lấy favorite trước, populate product để lấy thông tin đầy đủ.
    const favorites = await Favorite.find({ userId: req.user.id })
      .sort({ createdAt: -1 })
      .populate('productId'); // populate -> tham chiếu sang collection products.

    // Lọc ra những favorite mà product còn tồn tại (tránh lỗi nếu sp đã bị xoá).
    const valid = favorites.filter((f) => f.productId);

    res.status(200).json({
      success: true,
      count: valid.length,
      data: {
        favorites: valid.map((f) => f.productId), // Chỉ trả về product.
      },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// GET /api/favorites/check/:productId - Kiểm tra 1 sản phẩm có
// được thích không. Trả về { isFavorite: true/false }.
// ============================================================
exports.checkFavorite = async (req, res, next) => {
  try {
    const favorite = await Favorite.findOne({
      userId: req.user.id,
      productId: req.params.productId,
    });

    res.status(200).json({
      success: true,
      data: { isFavorite: !!favorite },
    });
  } catch (error) {
    next(error);
  }
};