// ============================================================
// File: user_model.dart
// Mô tả: Model biểu diễn thông tin người dùng trong ứng dụng.
//
// Dữ liệu User đến từ 2 nguồn:
//   1. Backend Node.js trả về qua REST API (đăng ký/đăng nhập/me).
//   2. SharedPreferences (lưu local sau khi đăng nhập).
//
// Lưu ý quan trọng: KHÔNG lưu mật khẩu trong model này.
// ============================================================

class UserModel {
  // id: ObjectId từ MongoDB (server trả về dưới key "_id").
  final String id;

  // fullName: họ và tên người dùng.
  final String fullName;

  // email: địa chỉ email.
  final String email;

  // avatar: URL ảnh đại diện.
  final String avatar;

  // phone: số điện thoại.
  final String phone;

  // address: địa chỉ giao hàng.
  final String address;

  // createdAt: thời điểm tạo tài khoản (optional).
  final DateTime? createdAt;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatar = '',
    this.phone = '',
    this.address = '',
    this.createdAt,
  });

  /// fromMap: tạo UserModel từ JSON map.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    DateTime? createdAt;
    try {
      if (map['createdAt'] != null) {
        createdAt = DateTime.parse(map['createdAt'].toString()).toLocal();
      }
    } catch (_) {
      createdAt = null;
    }

    return UserModel(
      id: (map['_id'] ?? map['id']).toString(),
      fullName: (map['fullName'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      avatar: (map['avatar'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      createdAt: createdAt,
    );
  }

  /// toMap: chuyển UserModel thành Map (để lưu SharedPreferences).
  Map<String, dynamic> toMap() => {
        '_id': id,
        'fullName': fullName,
        'email': email,
        'avatar': avatar,
        'phone': phone,
        'address': address,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };

  /// copyWith: tạo bản mới với 1 số field thay đổi.
  UserModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? avatar,
    String? phone,
    String? address,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}