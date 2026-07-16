// ============================================================
// File: auth_bridge.dart
// Mô tả: Cầu nối (bridge) giữa AuthProvider và GoRouter.
//
// Vấn đề kỹ thuật:
//   - GoRouter cần một Listenable để gọi refreshListenable.
//   - AuthProvider extends ChangeNotifier (đã là Listenable).
//   - Nhưng `AppRoutes.router` là `static final` - được khởi tạo NGAY
//     khi class AppRoutes được load, tức là TRƯỚC khi widget tree chạy
//     và TRƯỚC khi MultiProvider tạo AuthProvider.
//   - Vì vậy không thể truyền trực tiếp AuthProvider vào GoRouter.
//
// Giải pháp:
//   - Tạo một ChangeNotifier "trung gian" (_AuthRefreshNotifier).
//   - AuthProvider sẽ forward notifyListeners() sang đây.
//   - GoRouter subscribe vào ChangeNotifier trung gian.
//
// Khi AuthProvider thay đổi (login thành công / logout):
//   AuthProvider.notifyListeners()
//      -> addListener(onAuthChanged)
//      -> _AuthRefreshNotifier.notifyListeners()
//      -> GoRouter refreshListenable phát signal
//      -> GoRouter gọi lại `redirect`
//      -> Tự navigate tới /login hoặc / dựa trên token trong storage.
// ============================================================

import 'package:flutter/foundation.dart';

import '../providers/auth_provider.dart';

/// authRefreshNotifier: instance duy nhất cho toàn app.
/// Được GoRouter sử dụng làm refreshListenable.
final AuthRefreshNotifier authRefreshNotifier = AuthRefreshNotifier();

/// AuthRefreshNotifier: ChangeNotifier trung gian.
class AuthRefreshNotifier extends ChangeNotifier {
  /// Gọi từ AuthProvider mỗi khi state thay đổi.
  /// Forward sang GoRouter để router refresh.
  void onAuthChanged() => notifyListeners();
}

/// Extension trên AuthProvider: forward notifyListeners().
extension AuthProviderRouterSync on AuthProvider {
  /// Bridge AuthProvider -> AuthRefreshNotifier.
  /// Gọi 1 lần trong main.dart khi tạo AuthProvider:
  ///   ChangeNotifierProvider(create: (_) => AuthProvider()..attachToRouter())
  void attachToRouter() {
    addListener(authRefreshNotifier.onAuthChanged);
  }
}
