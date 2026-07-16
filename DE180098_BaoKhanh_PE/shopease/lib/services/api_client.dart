// ============================================================
// File: api_client.dart
// Mô tả: HTTP client tập trung, dùng cho MỌI API call trong app.
//
// Đặc điểm:
//   - Singleton: chỉ tạo 1 instance duy nhất.
//   - Tự động thêm JWT token vào header Authorization nếu có.
//   - Wrap response trả về thành Map<String, dynamic>.
//   - Tự throw ApiException khi statusCode không phải 2xx.
//
// Tại sao Singleton?
//   - Tái sử dụng kết nối HTTP (http.Client() quản lý connection pool).
//   - Quản lý token tập trung ở 1 chỗ.
//   - Tránh khởi tạo lại nhiều lần -> tiết kiệm tài nguyên.
// ============================================================

import 'dart:convert';
import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';
import 'storage_service.dart';

class ApiClient {
  /// _instance: instance duy nhất của ApiClient (Singleton pattern).
  static final ApiClient _instance = ApiClient._internal();

  /// Constructor private: cấm tạo instance mới từ bên ngoài.
  /// Chỉ ApiClient tự tạo qua `_internal()`.
  ApiClient._internal();

  /// Getter truy cập instance duy nhất.
  /// Cách dùng: `ApiClient.instance.get('/products')`.
  static ApiClient get instance => _instance;

  /// _client: http.Client, dùng để gửi request.
  /// Giữ ở instance level để tái sử dụng connection.
  final http.Client _client = http.Client();

  // ============================================================
  // Public methods: wrapper cho các HTTP method phổ biến.
  // ============================================================

  /// GET: lấy dữ liệu (vd: GET /api/products).
  Future<Map<String, dynamic>> get(String endpoint) async {
    return _sendRequest('GET', endpoint);
  }

  /// POST: tạo mới (vd: POST /api/auth/register).
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest('POST', endpoint, body: body);
  }

  /// PUT: cập nhật (vd: PUT /api/products/:id).
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _sendRequest('PUT', endpoint, body: body);
  }

  /// DELETE: xoá (vd: DELETE /api/products/:id).
  Future<Map<String, dynamic>> delete(String endpoint) async {
    return _sendRequest('DELETE', endpoint);
  }

  // ============================================================
  // _sendRequest: hàm chung xử lý MỌI request.
  //
  // Các bước xử lý:
  //   1. Tạo Uri đầy đủ từ baseUrl + endpoint.
  //   2. Lấy token từ SharedPreferences (nếu có).
  //   3. Tạo headers với Authorization.
  //   4. Gọi method HTTP tương ứng với timeout.
  //   5. Parse response JSON.
  //   6. Nếu statusCode không phải 2xx -> throw ApiException.
  // ============================================================
  Future<Map<String, dynamic>> _sendRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    // Bước 1: Tạo URL đầy đủ.
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    // Bước 2: Lấy token (có thể null nếu chưa login).
    final token = await StorageService.getToken();

    // Bước 3: Headers. Nếu có token -> thêm Authorization.
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Format chuẩn: "Bearer <token>".
      if (token != null) 'Authorization': 'Bearer $token',
    };

    // Bước 4: Gọi HTTP.
    http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers).timeout(
                ApiConstants.timeout,
              );
          break;
        case 'POST':
          response = await _client
              .post(uri, headers: headers, body: jsonEncode(body))
              .timeout(ApiConstants.timeout);
          break;
        case 'PUT':
          response = await _client
              .put(uri, headers: headers, body: jsonEncode(body))
              .timeout(ApiConstants.timeout);
          break;
        case 'DELETE':
          response = await _client.delete(uri, headers: headers).timeout(
                ApiConstants.timeout,
              );
          break;
        default:
          throw ApiException(
            statusCode: 0,
            message: 'Phương thức HTTP không hỗ trợ: $method',
          );
      }
    } catch (e) {
      // Lỗi mạng/timeout/...
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message:
            'Không thể kết nối tới server. Hãy kiểm tra backend đã chạy chưa.',
      );
    }

    // Bước 5: Parse JSON.
    Map<String, dynamic> jsonBody;
    try {
      jsonBody = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      // Server không trả JSON hợp lệ -> lỗi.
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Server trả về dữ liệu không hợp lệ.',
      );
    }

    // Bước 6: Kiểm tra statusCode.
    // 2xx (200-299) = thành công. Khác = lỗi.
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        // Lấy message từ server (vd: "Email đã tồn tại").
        message: (jsonBody['message'] as String?) ?? 'Lỗi không xác định.',
      );
    }

    return jsonBody;
  }
}