// ============================================================
// File: Review.js
// Mô tả: Định nghĩa Schema cho collection "reviews" trong MongoDB.
// Mỗi document = 1 đánh giá của user cho 1 sản phẩm.
//
// Lưu ý quan trọng: Trước khi thêm review mới, server sẽ tự cập nhật
// rating + reviewCount của Product tương ứng (xem reviewController.js).
// ============================================================

const mongoose = require('mongoose');

const reviewSchema = new mongoose.Schema(
  {
    // productId: id của Product được đánh giá.
    productId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Product',
      required: true,
    },

    // userId: user viết review.
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },

    // userName: cache tên user (để hiển thị nhanh, không cần populate).
    userName: {
      type: String,
      required: true,
    },

    // userAvatar: cache avatar user.
    userAvatar: {
      type: String,
      default: '',
    },

    // rating: số sao 1-5.
    rating: {
      type: Number,
      required: true,
      min: [1, 'Rating phải từ 1 đến 5'],
      max: [5, 'Rating phải từ 1 đến 5'],
    },

    // comment: nội dung đánh giá.
    comment: {
      type: String,
      default: '',
      maxlength: [1000, 'Bình luận tối đa 1000 ký tự'],
    },
  },
  { timestamps: true }
);

// Index giúp query nhanh theo productId.
reviewSchema.index({ productId: 1, createdAt: -1 });

module.exports = mongoose.model('Review', reviewSchema);