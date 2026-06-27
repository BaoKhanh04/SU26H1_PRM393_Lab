/// auth_service.dart — Dịch vụ xác thực (login/register/logout), singleton static.
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/database/database_service.dart';
import 'package:todo_app/models/user_model.dart';

/// Kết quả auth: thành công hoặc thất bại kèm message lỗi.
class AuthResult {
  final bool success;
  final String? errorMessage;

  const AuthResult.success()
      : success = true,
        errorMessage = null;

  const AuthResult.failure(this.errorMessage) : success = false;
}

/// Singleton auth — toàn bộ method static.
class AuthService {
  AuthService._();

  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUserId = 'userId';

  /// User hiện tại (null khi chưa đăng nhập).
  static UserModel? _currentUser;
  static UserModel? get currentUser => _currentUser;

  /// Kiểm tra session còn hợp lệ không. Trả về true nếu user tồn tại trong DB.
  static Future<bool> checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (isLoggedIn) {
      final userId = prefs.getString(_keyUserId);
      if (userId != null) {
        final user = await DatabaseService.instance.getUserById(userId);
        if (user != null) {
          _currentUser = user;
          return true;
        }
      }
    }
    _currentUser = null;
    return false;
  }

  /// Đăng nhập bằng username/email + password.
  static Future<bool> login(String usernameOrEmail, String password) async {
    final userMap = await DatabaseService.instance.getUserByUsernameOrEmail(usernameOrEmail);
    if (userMap != null) {
      final dbPassword = userMap['password'] as String;
      if (dbPassword == password) {
        _currentUser = UserModel.fromMap(userMap);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_keyIsLoggedIn, true);
        await prefs.setString(_keyUserId, _currentUser!.id);
        return true;
      }
    }
    return false;
  }

  /// Đăng ký tài khoản mới. Lỗi: trùng username hoặc email.
  static Future<AuthResult> register(
    String username,
    String email,
    String password, [
    String avatar = 'avatar_1',
  ]) async {
    final existingByUsername = await DatabaseService.instance.getUserByUsername(username);
    if (existingByUsername != null) {
      return const AuthResult.failure('Username already exists');
    }

    final existingByEmail = await DatabaseService.instance.getUserByEmail(email);
    if (existingByEmail != null) {
      return const AuthResult.failure('Email already exists');
    }

    final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
    final user = UserModel(
      id: userId,
      username: username,
      email: email,
      avatar: avatar,
    );

    await DatabaseService.instance.insertUser(user, password);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserId, user.id);
    _currentUser = user;
    return const AuthResult.success();
  }

  /// Xóa session + in-memory user.
  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
    await prefs.remove(_keyUserId);
  }

  /// Cập nhật _currentUser in-memory sau khi đổi avatar/password.
  static void updateCurrentUser(UserModel user) {
    _currentUser = user;
  }

  /// Đổi avatar và lưu vào SQLite.
  static Future<void> updateAvatar(String avatar) async {
    if (_currentUser != null) {
      await DatabaseService.instance.updateUserAvatar(_currentUser!.id, avatar);
      _currentUser = _currentUser!.copyWith(avatar: avatar);
    }
  }

  /// Đổi password (yêu cầu xác minh password cũ).
  static Future<AuthResult> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    if (_currentUser == null) {
      return const AuthResult.failure('Not logged in');
    }

    final userMap = await DatabaseService.instance
        .getUserByUsernameOrEmail(_currentUser!.username);
    if (userMap == null) {
      return const AuthResult.failure('User not found');
    }

    final dbPassword = userMap['password'] as String;
    if (dbPassword != currentPassword) {
      return const AuthResult.failure('Incorrect current password');
    }

    await DatabaseService.instance.updateUserPassword(_currentUser!.id, newPassword);
    return const AuthResult.success();
  }
}