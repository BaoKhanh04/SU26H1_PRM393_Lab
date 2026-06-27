/// backup_cache.dart — Cơ chế backup dự phòng cho tasks dùng SharedPreferences.
///
/// Vai trò: Khi SQLite gặp lỗi (đặc biệt trên web, nơi sqflite không hoạt động),
/// toàn bộ task data được lưu/đọc dưới dạng JSON string trong SharedPreferences.
///
/// Cơ chế hoạt động:
/// - `saveTasks(userId, tasks)`: serialize tasks → JSON → lưu vào SharedPreferences
/// - `loadTasksAsync(userId)`: đọc từ SharedPreferences → deserialize → trả về list
///
/// Key format: `backup_tasks_{userId}`
///
/// ⚠️ Lưu ý:
/// - Chỉ dùng làm FALLBACK khi SQLite thất bại
/// - SharedPreferences không phải database — giới hạn khoảng vài MB
/// - Trên web, đây là cơ chế lưu TRỰC TIẾP (không có SQLite)
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Lớp backup cache — lưu tasks vào SharedPreferences dạng JSON.
///
/// Dùng làm fallback khi sqflite không khả dụng (web platform).
class BackupCache {
  BackupCache._();

  /// Prefix cho key SharedPreferences của backup.
  static const String _prefix = 'backup_tasks_';

  /// Lưu danh sách task (đã serialize thành Map) vào SharedPreferences.
  ///
  /// `tasks`: danh sách Map đại diện cho các task (thường là `TaskModel.toMap()`).
  /// Key: `backup_tasks_{userId}`.
  ///
  /// Lỗi được bắt và in ra debug, KHÔNG throw — đây là cơ chế backup,
  /// không được phép crash app.
  static Future<void> saveTasks(
    String userId,
    List<Map<String, dynamic>> tasks,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = json.encode(tasks);
      await prefs.setString('$_prefix$userId', jsonStr);
    } catch (e) {
      debugPrint('BackupCache save error: $e');
    }
  }

  /// Đọc danh sách task từ SharedPreferences.
  ///
  /// Trả về list rỗng nếu:
  /// - Chưa có backup cho user này
  /// - JSON rỗng hoặc lỗi parse
  static Future<List<Map<String, dynamic>>> loadTasksAsync(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString('$_prefix$userId');
      if (jsonStr == null || jsonStr.isEmpty) {
        return [];
      }
      final decoded = json.decode(jsonStr);
      if (decoded is List) {
        // Chuyển từ List<dynamic> → List<Map<String, dynamic>>
        return decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint('BackupCache load error: $e');
      return [];
    }
  }
}
