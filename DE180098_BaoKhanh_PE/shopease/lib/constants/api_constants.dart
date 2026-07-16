// ============================================================
// File: api_constants.dart
// Mô tả: Các hằng số liên quan tới REST API backend.
//
// Tách riêng để dễ chỉnh sửa khi deploy (đổi URL mà không phải
// sửa nhiều file).
// ============================================================

import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;

class ApiConstants {
  /// baseUrl: URL gốc của backend. Tự chọn theo nền tảng đang chạy:
  ///
  /// - Flutter Web  -> http://localhost:3000/api
  ///     (Trình duyệt Chrome trên cùng máy với backend, trỏ thẳng localhost).
  /// - Android      -> http://10.0.2.2:3000/api
  ///     (Android emulator chạy trong máy ảo. localhost trong máy ảo
  ///     KHÔNG trỏ về máy thật. Phải dùng 10.0.2.2 để trỏ về localhost
  ///     của máy thật).
  /// - iOS          -> http://localhost:3000/api
  ///     (iOS simulator chia sẻ mạng với máy host).
  /// - Thiết bị thật -> thay bằng IP LAN của máy (vd: 192.168.1.100:3000).
  /// - Production    -> HTTPS domain (vd: https://api.shopease.com).
  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:3000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  /// Timeout mỗi request (30 giây). Nếu server không phản hồi trong
  /// 30s -> ApiException("Không thể kết nối tới server").
  static const Duration timeout = Duration(seconds: 30);

  // ============================================================
  // Endpoints - khớp với routes trong backend Node.js.
  // ============================================================
  static const String register = '/auth/register';   // POST
  static const String login = '/auth/login';         // POST
  static const String me = '/auth/me';               // GET (yêu cầu token)
  static const String updateProfile = '/auth/profile'; // PUT

  static const String products = '/products';        // GET / POST / PUT / DELETE

  static const String orders = '/orders';            // GET / POST
  static const String revenue = '/orders/revenue';   // GET (yêu cầu token)
  static const String revenueChart = '/orders/revenue-chart'; // GET

  static const String reviews = '/reviews';          // GET / POST / DELETE

  static const String favorites = '/favorites';      // GET / POST / DELETE
  static const String favoriteCheck = '/favorites/check'; // GET /:productId

  // ============================================================
  // Keys lưu trong SharedPreferences.
  // (Hiện tại StorageService dùng string literal - vẫn giữ ở đây để
  // tham khảo/tái sử dụng trong tương lai).
  // ============================================================
  static const String tokenKey = 'auth_token';
  static const String userKey = 'current_user';
  static const String rememberMeEmailKey = 'remember_me_email';
}