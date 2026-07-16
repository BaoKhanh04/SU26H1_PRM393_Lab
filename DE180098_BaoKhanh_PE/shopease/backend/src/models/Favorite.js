// ============================================================
// File: Favorite.js
// Mô tả: Định nghĩa Schema cho collection "favorites" trong MongoDB.
// Mỗi document = 1 user thích 1 sản phẩm (mỗi cặp user-product là 1 document).
//
// Mục đích: lưu danh sách sản phẩm yêu thích của từng user,
// đồng bộ giữa các thiết bị.
// ============================================================

const mongoose = require('mongoose');

const favoriteSchema = new mongoose.Schema(
  {
    // userId: user thích sản phẩm.
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },

    // productId: sản phẩm được thích.
    productId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
      required: true,
    },
  },
  { timestamps: true }
);

// Unique compound index: mỗi user chỉ thích 1 sản phẩm 1 lần.
favoriteSchema.index({ userId: 1, productId: 1 }, { unique: true });

module.exports = mongoose.model('Favorite', favoriteSchema);