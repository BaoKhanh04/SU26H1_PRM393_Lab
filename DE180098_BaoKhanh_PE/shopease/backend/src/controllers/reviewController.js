// ============================================================
// File: reviewController.js
// Mô tả: Controller xử lý đánh giá sản phẩm.
//
// Endpoint: /api/reviews
//
// Luồng tổng thể:
//   - User bấm "Đánh giá" trên trang chi tiết -> POST /api/reviews.
//   - Server lưu review + tự cập nhật rating trung bình + reviewCount
//     của Product tương ứng.
//   - User xem danh sách review -> GET /api/reviews?productId=...
// ============================================================

// Import models.
const Review = require('../models/Review');
const Product = require('../models/Product');

// ============================================================
// HÀM createReview: Tạo đánh giá mới.
// Endpoint: POST /api/reviews (yêu cầu auth).
// Body: { productId, rating (1-5), comment }.
// ============================================================
exports.createReview = async (req, res, next) => {
  try {
    const { productId, rating, comment } = req.body;

    // Validate cơ bản.
    if (!productId || !rating) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu productId hoặc rating.',
      });
    }

    if (rating < 1 || rating > 5) {
      return res.status(400).json({
        success: false,
        message: 'Rating phải từ 1 đến 5.',
      });
    }

    // Kiểm tra product có tồn tại không.
    const product = await Product.findById(productId);
    if (!product) {
      return res.status(404).json({
        success: false,
        message: 'Sản phẩm không tồn tại.',
      });
    }

    // Tạo review. Cache userName + userAvatar để hiển thị nhanh.
    const review = await Review.create({
      productId,
      userId: req.user.id,
      userName: req.user.fullName,
      userAvatar: req.user.avatar,
      rating,
      comment: comment || '',
    });

    // ============================================================
    // Cập nhật rating + reviewCount của Product.
    //
    // Tính rating mới = (rating_cũ * reviewCount_cũ + rating_mới) / (reviewCount_cũ + 1).
    // Lưu ý: nếu reviewCount = 0 (chưa có review nào), ta chỉ lấy rating mới.
    // ============================================================
    const newCount = product.reviewCount + 1;
    const newRating =
      product.reviewCount === 0
        ? rating
        : (product.rating * product.reviewCount + rating) / newCount;

    await Product.findByIdAndUpdate(productId, {
      rating: Math.round(newRating * 10) / 10, // Làm tròn 1 chữ số thập phân.
      reviewCount: newCount,
    });

    res.status(201).json({
      success: true,
      message: 'Đánh giá thành công.',
      data: { review },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getProductReviews: Lấy danh sách review của 1 sản phẩm.
// Endpoint: GET /api/reviews?productId=... (yêu cầu auth).
// ============================================================
exports.getProductReviews = async (req, res, next) => {
  try {
    const { productId } = req.query;
    if (!productId) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu productId.',
      });
    }

    // Lấy review mới nhất trước.
    const reviews = await Review.find({ productId })
      .sort({ createdAt: -1 })
      .limit(50); // Giới hạn 50 review gần nhất để tải nhanh.

    res.status(200).json({
      success: true,
      count: reviews.length,
      data: { reviews },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM deleteReview: Xoá review (chỉ chủ review hoặc admin).
// Endpoint: DELETE /api/reviews/:id (yêu cầu auth).
// ============================================================
exports.deleteReview = async (req, res, next) => {
  try {
    const review = await Review.findById(req.params.id);
    if (!review) {
      return res.status(404).json({
        success: false,
        message: 'Review không tồn tại.',
      });
    }

    // Chỉ cho xoá review của chính mình.
    if (review.userId.toString() !== req.user.id) {
      return res.status(403).json({
        success: false,
        message: 'Bạn không có quyền xoá review này.',
      });
    }

    await Review.findByIdAndDelete(req.params.id);

    // Cập nhật lại rating + reviewCount của Product.
    const product = await Product.findById(review.productId);
    if (product && product.reviewCount > 1) {
      // Tính lại rating = (rating_cũ * count - rating_bị_xoá) / (count - 1).
      const newCount = product.reviewCount - 1;
      const newRating =
        (product.rating * product.reviewCount - review.rating) / newCount;
      await Product.findByIdAndUpdate(review.productId, {
        rating: Math.round(newRating * 10) / 10,
        reviewCount: newCount,
      });
    } else if (product) {
      // Xoá review cuối cùng -> reset về mặc định.
      await Product.findByIdAndUpdate(review.productId, {
        rating: 4.5,
        reviewCount: 0,
      });
    }

    res.status(200).json({
      success: true,
      message: 'Xoá review thành công.',
    });
  } catch (error) {
    next(error);
  }
};