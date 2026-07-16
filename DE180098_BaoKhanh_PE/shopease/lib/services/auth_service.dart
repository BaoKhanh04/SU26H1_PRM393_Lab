// ============================================================
// File: auth_service.dart
// Mô tả: Service xử lý xác thực (đăng ký/đăng nhập/lấy profile).
//
// AuthService gọi REST API backend Node.js + MongoDB.
// Toàn bộ HTTP thông qua ApiClient (đã wrap sẵn token).
//
// Luồng:
//   - register() -> POST /api/auth/register -> lưu token + user vào SharedPreferences.
//   - login()    -> POST /api/auth/login    -> lưu token + user vào SharedPreferences.
//   - logout()   -> xoá local storage (không gọi server).
//   - getCurrentUser() -> GET /api/auth/me (lấy thông tin mới nhất).
// ============================================================

import '../constants/api_constants.dart';
import 'api_client.dart';
import 'storage_service.dart';

class AuthService {
  /// Singleton: dùng chung 1 instance cho toàn app.
  static final AuthService instance = AuthService._();
  AuthService._();

  /// _client: HTTP client đã wrap sẵn JWT.
  final ApiClient _client = ApiClient.instance;

  /// register: đăng ký tài khoản mới.
  ///
  /// Gửi POST /api/auth/register với body {fullName, email, password}.
  /// Server trả về { token, user } và lưu vào SharedPreferences.
  /// Throw ApiException nếu thất bại (vd: email trùng, sai format, ...).
  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _client.post(ApiConstants.register, {
      'fullName': fullName,
      'email': email,
      'password': password,
    });

    // Lưu token và user vào SharedPreferences.
    // Khi mở app lần sau, user vẫn đăng nhập.
    final data = response['data'] as Map<String, dynamic>;
    await StorageService.saveToken(data['token'] as String);
    await StorageService.saveUser(data['user'] as Map<String, dynamic>);

    return data;
  }

  /// login: đăng nhập bằng email + password.
  ///
  /// POST /api/auth/login -> { token, user }.
  /// Tự động lưu token và user vào SharedPreferences.
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post(ApiConstants.login, {
      'email': email,
      'password': password,
    });

    final data = response['data'] as Map<String, dynamic>;
    await StorageService.saveToken(data['token'] as String);
    await StorageService.saveUser(data['user'] as Map<String, dynamic>);

    return data;
  }

  /// getCurrentUser: lấy thông tin user hiện đang đăng nhập.
  ///
  /// Gọi GET /api/auth/me với token trong header.
  /// Dùng để refresh thông tin user (vd: sau khi đổi tên).
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await _client.get(ApiConstants.me);
    return response['data']['user'] as Map<String, dynamic>;
  }

  /// updateProfile: cập nhật thông tin cá nhân.
  ///
  /// PUT /api/auth/profile với body {fullName?, phone?, address?, avatar?}.
  /// Server trả về user mới -> lưu đè vào SharedPreferences.
  Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? avatar,
  }) async {
    final body = <String, dynamic>{};
    if (fullName != null) body['fullName'] = fullName;
    if (phone != null) body['phone'] = phone;
    if (address != null) body['address'] = address;
    if (avatar != null) body['avatar'] = avatar;

    final response = await _client.put(ApiConstants.updateProfile, body);
    final user = response['data']['user'] as Map<String, dynamic>;
    // Cập nhật local cache.
    await StorageService.saveUser(user);
    return user;
  }

  /// logout: đăng xuất.
  ///
  /// Không cần gọi server (JWT là stateless - server không quản lý session).
  /// Chỉ cần xoá local: token + user + rememberMe.
  Future<void> logout() async {
    await StorageService.clearAll();
  }

  /// isLoggedIn: kiểm tra đã đăng nhập chưa.
  ///
  /// Trả về true nếu SharedPreferences có token.
  /// Dùng ở main.dart / router để quyết định mở Login hay Home.
  Future<bool> isLoggedIn() async {
    final token = await StorageService.getToken();
    return token != null && token.isNotEmpty;
  }
}