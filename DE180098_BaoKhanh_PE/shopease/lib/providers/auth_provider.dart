// ============================================================
// File: auth_provider.dart
// Mô tả: Provider quản lý state xác thực (đăng nhập/đăng ký/logout).
//
// Sử dụng package `provider` - pattern ChangeNotifier của Flutter.
// UI nghe AuthProvider và rebuild khi state thay đổi (notifyListeners).
//
// State quản lý:
//   - _currentUser: UserModel? - user hiện tại (null nếu chưa login).
//   - _token: String? - JWT token.
//   - _isLoading: bool - đang xử lý request hay không.
//   - lastError: String? - lỗi cuối cùng (nếu có).
// ============================================================

import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  /// _authService: gọi REST API đăng ký/đăng nhập.
  final AuthService _authService = AuthService.instance;

  // ============================================================
  // State nội bộ.
  // ============================================================
  UserModel? _currentUser;
  String? _token;
  bool _isLoading = false;
  String? lastError;

  // ============================================================
  // Public getters - UI dùng để đọc state.
  // ============================================================
  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _token != null && _currentUser != null;
  String? get fullName => _currentUser?.fullName;
  String? get email => _currentUser?.email;

  /// Constructor: khôi phục trạng thái đăng nhập từ SharedPreferences.
  ///
  /// Lý do: khi mở app lại sau khi đã login, không muốn user phải login lại.
  AuthProvider() {
    _loadSavedAuth();
  }

  /// _loadSavedAuth: đọc token + user từ SharedPreferences.
  ///
  /// Nếu có token hợp lệ -> set _currentUser và thông báo cho UI.
  Future<void> _loadSavedAuth() async {
    final savedToken = await StorageService.getToken();
    final savedUser = await StorageService.getUser();
    if (savedToken != null && savedUser != null) {
      _token = savedToken;
      _currentUser = UserModel.fromMap(savedUser);
      notifyListeners();
    }
  }

  /// register: đăng ký tài khoản mới.
  ///
  /// Trả về true nếu thành công, false nếu thất bại.
  /// Trong trường hợp lỗi, lastError sẽ chứa message để UI hiển thị.
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      // Gọi AuthService -> REST API.
      final data = await _authService.register(
        fullName: fullName,
        email: email,
        password: password,
      );

      // Lưu vào state.
      _token = data['token'] as String;
      _currentUser = UserModel.fromMap(data['user'] as Map<String, dynamic>);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      // Bắt mọi exception (ApiException, FormatException, ...).
      _isLoading = false;
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// login: đăng nhập bằng email + password.
  ///
  /// [rememberMe]: nếu true -> lưu email vào SharedPreferences.
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    lastError = null;
    notifyListeners();

    try {
      final data = await _authService.login(
        email: email,
        password: password,
      );

      _token = data['token'] as String;
      _currentUser = UserModel.fromMap(data['user'] as Map<String, dynamic>);

      // Remember Me: lưu/xoá email.
      if (rememberMe) {
        await StorageService.saveRememberMeEmail(email);
      } else {
        await StorageService.clearRememberMe();
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// logout: đăng xuất.
  /// Xoá token + user ở local + state. UI sẽ tự điều hướng về Login.
  Future<void> logout() async {
    await _authService.logout();
    _token = null;
    _currentUser = null;
    notifyListeners();
  }

  /// updateProfile: cập nhật thông tin user hiện tại.
  /// Sau khi thành công -> cập nhật _currentUser + lưu local.
  Future<bool> updateProfile({
    String? fullName,
    String? phone,
    String? address,
    String? avatar,
  }) async {
    try {
      final data = await _authService.updateProfile(
        fullName: fullName,
        phone: phone,
        address: address,
        avatar: avatar,
      );
      _currentUser = UserModel.fromMap(data);
      notifyListeners();
      return true;
    } catch (e) {
      lastError = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// refreshUser: gọi GET /api/auth/me để lấy thông tin mới nhất từ server.
  Future<void> refreshUser() async {
    try {
      final data = await _authService.getCurrentUser();
      _currentUser = UserModel.fromMap(data);
      notifyListeners();
    } catch (e) {
      debugPrint('Lỗi refreshUser: $e');
    }
  }

  /// loadRememberedEmail: lấy email đã lưu (Remember Me).
  /// Màn Login dùng để pre-fill ô Email.
  Future<String?> loadRememberedEmail() async {
    return await StorageService.getRememberMeEmail();
  }
}