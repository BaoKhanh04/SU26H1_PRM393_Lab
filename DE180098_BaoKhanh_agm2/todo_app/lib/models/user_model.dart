/// user_model.dart — Model dữ liệu người dùng.
///
/// Entity object (POJO) lưu trữ thông tin tài khoản.
/// Có 2 method chuyển đổi quan trọng:
/// - `toMap()`: chuyển → Map để lưu vào SQLite
/// - `fromMap()`: chuyển ← Map (đọc từ SQLite)
/// - `copyWith()`: tạo bản sao với một số trường thay đổi (immutable update)
///
/// Bảng `users` trong SQLite:
/// ```sql
/// CREATE TABLE users (
///   id          TEXT PRIMARY KEY,
///   username    TEXT UNIQUE NOT NULL,
///   email       TEXT UNIQUE NOT NULL,
///   password    TEXT NOT NULL,
///   avatar      TEXT NOT NULL,
///   createdAt   TEXT NOT NULL,
///   focusTime   INTEGER NOT NULL DEFAULT 0
/// )
/// ```
class UserModel {
  /// ID duy nhất (UUID v4).
  final String id;
  /// Tên đăng nhập (unique).
  final String username;
  /// Email (unique).
  final String email;
  /// Avatar hiện tại ('avatar_1' → 'avatar_6').
  final String avatar;
  /// Thời điểm tạo tài khoản.
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.avatar,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Tạo UserModel từ Map (đọc từ SQLite).
  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    id: map['id'] as String,
    username: map['username'] as String,
    email: map['email'] as String,
    avatar: map['avatar'] as String,
    createdAt: DateTime.parse(map['createdAt'] as String),
  );

  /// Chuyển thành Map để lưu vào SQLite.
  Map<String, dynamic> toMap() => {
    'id': id,
    'username': username,
    'email': email,
    'avatar': avatar,
    'createdAt': createdAt.toIso8601String(),
  };

  /// Tạo bản sao với một số trường thay đổi.
  ///
  /// Dùng khi cần cập nhật avatar mà không thay đổi các trường khác.
  UserModel copyWith({
    String? id,
    String? username,
    String? email,
    String? avatar,
    DateTime? createdAt,
  }) => UserModel(
    id: id ?? this.id,
    username: username ?? this.username,
    email: email ?? this.email,
    avatar: avatar ?? this.avatar,
    createdAt: createdAt ?? this.createdAt,
  );
}
