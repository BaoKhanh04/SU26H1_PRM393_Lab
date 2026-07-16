// ============================================================
// File: compare_provider.dart
// Mô tả: Provider quản lý chức năng so sánh 2 sản phẩm.
//
// State:
//   - _selected: List<ProductModel> - tối đa 2 sản phẩm được chọn.
//
// Luồng:
//   - User bấm "So sánh" trên ProductCard -> toggle vào _selected.
//   - Tối đa 2 sản phẩm; nếu thêm sp thứ 3 -> thay thế sp cũ nhất.
//   - Màn CompareScreen đọc _selected và render side-by-side.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';

class CompareProvider extends ChangeNotifier {
  final List<ProductModel> _selected = [];

  List<ProductModel> get selected => List.unmodifiable(_selected);
  bool get canCompare => _selected.length == 2;

  /// toggle: thêm nếu chưa có, bỏ nếu đã có.
  void toggle(ProductModel product) {
    final index = _selected.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _selected.removeAt(index);
    } else {
      if (_selected.length >= 2) {
        // Giữ tối đa 2 - thay thế sp cũ nhất (index 0).
        _selected.removeAt(0);
      }
      _selected.add(product);
    }
    notifyListeners();
  }

  void clear() {
    _selected.clear();
    notifyListeners();
  }

  bool contains(String productId) =>
      _selected.any((p) => p.id == productId);
}