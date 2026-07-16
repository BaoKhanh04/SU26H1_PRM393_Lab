// ============================================================
// File: cart_provider.dart
// Mô tả: Provider quản lý giỏ hàng (local, không lưu server).
//
// Giỏ hàng là danh sách các CartItemModel (product + quantity).
// Khi user Checkout, OrderProvider sẽ gửi danh sách này lên server.
//
// Chú ý: Giỏ hàng KHÔNG persist giữa các lần mở app (chưa dùng DB).
// Mỗi lần mở app, giỏ trống. (Có thể dùng SharedPreferences sau nếu cần.)
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  /// _items: danh sách sản phẩm trong giỏ.
  /// private: chỉ truy cập qua getter.
  final List<CartItemModel> _items = [];

  /// items: getter trả về danh sách (UI render ListView).
  List<CartItemModel> get items => _items;

  /// itemCount: tổng số lượng (cộng dồn quantity).
  /// Hiển thị badge số trên icon giỏ hàng ở AppBar.
  int get itemCount {
    return _items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// totalPrice: tổng tiền của giỏ hàng.
  /// Cộng dồn subtotal (= price * quantity) của từng item.
  double get totalPrice {
    return _items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  /// addToCart: thêm sản phẩm vào giỏ.
  ///
  /// Logic:
  ///   - Nếu sản phẩm đã có trong giỏ -> tăng quantity lên 1.
  ///   - Nếu chưa có -> thêm mới với quantity = 1.
  ///
  /// [product]: ProductModel cần thêm.
  void addToCart(ProductModel product) {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex != -1) {
      // Tăng quantity lên 1.
      _items[existingIndex] = _items[existingIndex].copyWith(
        quantity: _items[existingIndex].quantity + 1,
      );
    } else {
      // Thêm mới.
      _items.add(CartItemModel(product: product, quantity: 1));
    }
    notifyListeners();
  }

  /// removeFromCart: xoá sản phẩm khỏi giỏ (bất kể quantity).
  /// [productId]: id sản phẩm cần xoá.
  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  /// increaseQuantity: tăng quantity của 1 sản phẩm lên 1.
  /// Gọi khi user nhấn nút "+" trong giỏ.
  void increaseQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
      notifyListeners();
    }
  }

  /// decreaseQuantity: giảm quantity của 1 sản phẩm đi 1.
  /// Nếu về 0 -> tự động xoá khỏi giỏ.
  void decreaseQuantity(String productId) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index != -1) {
      if (_items[index].quantity > 1) {
        // Giảm quantity.
        _items[index] = _items[index].copyWith(
          quantity: _items[index].quantity - 1,
        );
      } else {
        // quantity = 1 -> xoá khỏi giỏ.
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// clearCart: xoá toàn bộ giỏ hàng.
  /// Gọi sau khi Checkout thành công.
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}