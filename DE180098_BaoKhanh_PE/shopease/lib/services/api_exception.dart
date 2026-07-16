// ============================================================
// File: api_exception.dart
// Mô tả: Custom Exception dùng khi gọi API thất bại.
//
// Cho phép UI bắt lỗi cụ thể:
//   try {
//     await AuthService.instance.login(...);
//   } on ApiException catch (e) {
//     if (e.statusCode == 401) ...
//   }
//
// Implement Exception để có thể dùng cú pháp try/catch chuẩn.
// ============================================================

class ApiException implements Exception {
  /// statusCode: mã HTTP trả về từ server.
  ///   - 401: Unauthorized (token sai/hết hạn).
  ///   - 404: Not Found.
  ///   - 500: Internal Server Error.
  ///   - 0: Lỗi mạng/timeout/không kết nối được server.
  final int statusCode;

  /// message: thông báo lỗi thân thiện để hiển thị cho user.
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}