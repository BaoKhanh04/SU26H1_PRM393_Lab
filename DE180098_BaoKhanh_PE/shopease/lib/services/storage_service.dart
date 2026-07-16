// ============================================================
// File: storage_service.dart
// Mô tả: Service lưu trữ dữ liệu local bằng SharedPreferences.
//
// SharedPreferences là key-value storage trong Flutter.
// Mỗi lần đọc/ghi cần async (vì nó chạy trên native platform).
//
// Trong ShopEase, dùng để:
//   - Lưu JWT token sau khi đăng nhập.
//   - Lưu thông tin user hiện tại (để hiển thị mà không cần gọi lại API).
//   - Lưu email khi chọn Remember Me.
// ============================================================

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  /// init: Đảm bảo SharedPreferences đã sẵn sàng trước khi dùng.
  /// SharedPreferences cache instance trong native (Android/iOS), nên
  /// chỉ cần gọi `getInstance()` 1 lần lúc app start là đủ.
  static Future<void> init() async {
    await SharedPreferences.getInstance();
  }

  // ============================================================
  // TOKEN (JWT)
  // ============================================================

  /// Lưu JWT token sau khi login/register thành công.
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  /// Lấy JWT token hiện tại. Trả về null nếu chưa đăng nhập.
  /// Được dùng trong ApiClient để gắn vào header Authorization.
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  /// Xoá token (dùng khi đăng xuất).
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // ============================================================
  // USER INFO
  // ============================================================

  /// Lưu thông tin user (Map -> JSON string vì SharedPreferences chỉ
  /// hỗ trợ kiểu nguyên thuỷ: String, int, double, bool, List[String]).
  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user', jsonEncode(user));
  }

  /// Lấy thông tin user (JSON string -> Map). Trả về null nếu chưa có.
  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('current_user');
    if (userStr == null) return null;
    try {
      return jsonDecode(userStr) as Map<String, dynamic>;
    } catch (_) {
      // Nếu JSON lỗi (do thay đổi format), trả về null thay vì crash.
      return null;
    }
  }

  /// Xoá user (khi logout).
  static Future<void> clearUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user');
  }

  // ============================================================
  // REMEMBER ME
  // ============================================================

  /// Lưu email khi user tick "Remember Me" ở màn Login.
  static Future<void> saveRememberMeEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('remember_me_email', email);
  }

  /// Lấy email đã lưu (nếu có) để pre-fill vào ô Email lúc mở app.
  static Future<String?> getRememberMeEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('remember_me_email');
  }

  /// Xoá email Remember Me (khi user uncheck).
  static Future<void> clearRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('remember_me_email');
  }

  // ============================================================
  // LOGOUT - Xoá toàn bộ dữ liệu auth
  // ============================================================

  /// Xoá TẤT CẢ dữ liệu auth. Gọi khi user đăng xuất.
  static Future<void> clearAll() async {
    await clearToken();
    await clearUser();
    await clearRememberMe();
  }
}