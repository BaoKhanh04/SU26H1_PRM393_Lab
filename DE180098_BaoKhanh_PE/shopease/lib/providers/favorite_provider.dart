// ============================================================
// File: favorite_provider.dart
// Mô tả: Provider quản lý danh sách sản phẩm yêu thích của user.
//
// State:
//   - _favorites: List<ProductModel> - danh sách sp yêu thích.
//   - _favoriteIds: Set<String> - tập id để check nhanh (O(1)).
//
// Hai hàm chính:
//   - toggleFavorite(productId) -> thêm/xoá + cập nhật _favoriteIds ngay (UX mượt).
//   - isFavorite(productId) -> check nhanh.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/database_service.dart';

class FavoriteProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  List<ProductModel> _favorites = [];
  final Set<String> _favoriteIds = {};
  bool _isLoading = false;

  List<ProductModel> get favorites => _favorites;
  bool get isLoading => _isLoading;

  /// isFavorite: check nhanh 1 sp có được thích không.
  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  /// count: tổng số sản phẩm yêu thích.
  int get count => _favorites.length;

  /// loadFavorites: tải danh sách từ server (gọi khi mở màn hình Favorite).
  Future<void> loadFavorites() async {
    _isLoading = true;
    notifyListeners();
    try {
      _favorites = await _db.getFavorites();
      _favoriteIds
        ..clear()
        ..addAll(_favorites.map((p) => p.id));
    } catch (e) {
      debugPrint('Lỗi loadFavorites: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// toggleFavorite: thêm nếu chưa có, xoá nếu đã có.
  /// Cập nhật UI ngay lập tức (optimistic update) rồi gọi API.
  Future<bool> toggleFavorite(ProductModel product) async {
    final id = product.id;
    final wasFavorite = _favoriteIds.contains(id);

    // Optimistic: cập nhật UI trước.
    if (wasFavorite) {
      _favoriteIds.remove(id);
      _favorites = _favorites.where((p) => p.id != id).toList();
    } else {
      _favoriteIds.add(id);
      _favorites = [product, ..._favorites];
    }
    notifyListeners();

    // Gọi API.
    try {
      if (wasFavorite) {
        await _db.removeFavorite(id);
      } else {
        await _db.addFavorite(id);
      }
      return !wasFavorite;
    } catch (e) {
      // Rollback nếu lỗi.
      if (wasFavorite) {
        _favoriteIds.add(id);
        _favorites = [product, ..._favorites];
      } else {
        _favoriteIds.remove(id);
        _favorites = _favorites.where((p) => p.id != id).toList();
      }
      notifyListeners();
      debugPrint('Lỗi toggleFavorite: $e');
      return wasFavorite;
    }
  }

  void clearCache() {
    _favorites = [];
    _favoriteIds.clear();
    notifyListeners();
  }
}