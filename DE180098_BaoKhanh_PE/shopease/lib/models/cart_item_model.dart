// ============================================================
// File: cart_item_model.dart
// Mô tả: Model biểu diễn 1 dòng trong giỏ hàng.
//
// Giỏ hàng là 1 list các CartItemModel. Mỗi item = 1 sản phẩm + số lượng.
// CartItemModel cũng được dùng để nhúng vào OrderModel (khi checkout).
// ============================================================

import 'product_model.dart';

class CartItemModel {
  /// product: thông tin sản phẩm (ProductModel).
  final ProductModel product;

  /// quantity: số lượng user muốn mua.
  final int quantity;

  CartItemModel({required this.product, required this.quantity});

  /// subtotal: getter tính thành tiền của item này.
  ///
  /// Đây là computed property - không lưu trữ, tính toán mỗi lần gọi.
  /// Ví dụ: 1 laptop 15tr, quantity = 2 -> subtotal = 30tr.
  double get subtotal => product.price * quantity;

  /// copyWith: tạo bản mới với 1 số thuộc tính thay đổi.
  /// Dùng khi user tăng/giảm quantity trong giỏ.
  CartItemModel copyWith({ProductModel? product, int? quantity}) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  /// toMap: chuyển sang JSON để gửi lên server khi checkout.
  /// Server sẽ embed thông tin này vào Order.
  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'name': product.name,
      'description': product.description,
      'price': product.price,
      'imageUrl': product.imageUrl,
      'quantity': quantity,
      'subtotal': subtotal,
    };
  }
}