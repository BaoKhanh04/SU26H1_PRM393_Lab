// ============================================================
// File: review_provider.dart
// Mô tả: Provider quản lý danh sách review của từng sản phẩm.
//
// State:
//   - _reviewsByProduct: Map<productId, List<ReviewModel>> - cache theo từng sp.
//   - _isLoading: đang tải.
//
// Luồng:
//   1. ProductDetail mở -> loadReviews(productId) -> gọi API -> lưu cache.
//   2. User viết review mới -> createReview() -> thêm vào cache + notify.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/review_model.dart';
import '../services/database_service.dart';

class ReviewProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  /// _reviewsByProduct: cache review theo từng productId.
  final Map<String, List<ReviewModel>> _reviewsByProduct = {};

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  /// reviewsFor: lấy danh sách review của 1 sản phẩm.
  List<ReviewModel> reviewsFor(String productId) =>
      _reviewsByProduct[productId] ?? const [];

  /// loadReviews: tải review từ server và cache lại.
  Future<void> loadReviews(String productId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final list = await _db.getProductReviews(productId);
      _reviewsByProduct[productId] = list;
    } catch (e) {
      debugPrint('Lỗi loadReviews: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// createReview: gửi review mới lên server.
  /// Sau khi thành công -> thêm vào cache + notify (UI cập nhật ngay).
  /// Note: rating trung bình của Product được backend tự cập nhật.
  Future<bool> createReview({
    required String productId,
    required int rating,
    String comment = '',
  }) async {
    try {
      final review = await _db.createReview(
        productId: productId,
        rating: rating,
        comment: comment,
      );
      // Thêm vào đầu danh sách (mới nhất lên đầu).
      final list = List<ReviewModel>.from(reviewsFor(productId));
      list.insert(0, review);
      _reviewsByProduct[productId] = list;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Lỗi createReview: $e');
      return false;
    }
  }

  /// deleteReview: xoá review (của chính user đó).
  Future<bool> deleteReview(String reviewId, String productId) async {
    try {
      await _db.deleteReview(reviewId);
      final list = reviewsFor(productId)
          .where((r) => r.id != reviewId)
          .toList();
      _reviewsByProduct[productId] = list;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Lỗi deleteReview: $e');
      return false;
    }
  }

  /// clearCache: xoá cache (vd khi logout).
  void clearCache() {
    _reviewsByProduct.clear();
    notifyListeners();
  }
}