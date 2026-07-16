// ============================================================
// File: order_model.dart
// Mô tả: Model đơn hàng. Tương ứng với schema Order trong backend MongoDB.
//
// Một OrderModel đại diện cho 1 đơn hàng user đã checkout.
// Mỗi order có nhiều items (sản phẩm + số lượng) - thể hiện qua CartItemModel.
// ============================================================

import 'cart_item_model.dart';
import 'product_model.dart';

class OrderModel {
  /// id: ObjectId từ MongoDB `_id`.
  final String id;

  /// userId: ObjectId của user đã đặt đơn hàng.
  final String userId;

  /// items: danh sách các sản phẩm trong đơn.
  final List<CartItemModel> items;

  /// totalPrice: tổng tiền TRƯỚC khi giảm giá.
  final double totalPrice;

  /// discount: số tiền được giảm (do voucher).
  final double discount;

  /// finalTotal: tổng tiền SAU khi giảm (user thực trả).
  /// Nếu không có voucher, finalTotal = totalPrice.
  final double finalTotal;

  /// voucherCode: mã voucher đã dùng (null nếu không áp dụng).
  final String? voucherCode;

  /// itemCount: tổng số lượng sản phẩm (cộng dồn quantity).
  final int itemCount;

  /// status: trạng thái (pending / completed / cancelled).
  final String status;

  /// createdAt: thời điểm tạo đơn (ISO 8601).
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.discount,
    required this.finalTotal,
    this.voucherCode,
    required this.itemCount,
    required this.status,
    required this.createdAt,
  });

  /// fromMap: tạo OrderModel từ JSON trả về từ backend.
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    final rawItems = (map['items'] as List<dynamic>? ?? []);
    final List<CartItemModel> cartItems = rawItems
        .map((item) => CartItemModel(
              product: ProductModel(
                id: (item['productId'] ?? '').toString(),
                name: (item['name'] ?? '').toString(),
                description: (item['description'] ?? '').toString(),
                price: ((item['price'] as num?) ?? 0).toDouble(),
                imageUrl: (item['imageUrl'] ?? '').toString(),
              ),
              quantity: ((item['quantity'] as num?) ?? 0).toInt(),
            ))
        .toList();

    // Parse createdAt và convert về local time để so sánh với _selectedDate.
    DateTime createdAt;
    try {
      createdAt = DateTime.parse(map['createdAt'].toString()).toLocal();
    } catch (_) {
      createdAt = DateTime.now();
    }

    // Parse discount + finalTotal + voucherCode (có thể không có ở bản cũ).
    final totalPrice = ((map['totalPrice'] as num?) ?? 0).toDouble();
    final discount = ((map['discount'] as num?) ?? 0).toDouble();
    // finalTotal có thể không có ở order cũ -> fallback về totalPrice.
    final finalTotal =
        ((map['finalTotal'] as num?) ?? totalPrice).toDouble();

    return OrderModel(
      id: (map['_id'] ?? map['id']).toString(),
      userId: (map['userId'] ?? '').toString(),
      items: cartItems,
      totalPrice: totalPrice,
      discount: discount,
      finalTotal: finalTotal,
      voucherCode: map['voucherCode'] as String?,
      itemCount: ((map['itemCount'] as num?) ?? 0).toInt(),
      status: (map['status'] ?? 'completed').toString(),
      createdAt: createdAt,
    );
  }
}