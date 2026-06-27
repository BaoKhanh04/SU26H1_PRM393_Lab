import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/constants/task_prompts.dart';
import 'package:todo_app/models/weather_model.dart';
import 'package:todo_app/models/recommendation_model.dart';

/// Đại diện cho lỗi khi gọi Gemini API.
class GeminiException implements Exception {
  final String message;
  final bool isRateLimit;
  final bool isAuthError;
  final bool isServerError;
  final bool isNetworkError;

  GeminiException(
    this.message, {
    this.isRateLimit = false,
    this.isAuthError = false,
    this.isServerError = false,
    this.isNetworkError = false,
  });

  @override
  String toString() => message;
}

/// Dịch vụ tương tác với Gemini API.
class GeminiService {
  GeminiService._();

  /// Instance duy nhất của GeminiService.
  static final GeminiService instance = GeminiService._();

  static const String _geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent';
  static const String _geminiApiKey =
      'GEMINI-API-KEY';

  /// Sinh danh sách task từ mô tả của người dùng.
  Future<List<TaskModel>> generateTasks(
    String userPrompt,
    int quantity,
  ) async {
    final n = quantity.clamp(1, TaskPrompts.maxAiItems);

    final fullPrompt = TaskPrompts.generateTasksPrompt(
      quantity: n,
      userPrompt: userPrompt,
    );

    final apiUrl = '$_geminiBaseUrl?key=$_geminiApiKey';

    final body = jsonEncode({
      'contents': [{'parts': [{'text': fullPrompt}]}],
      'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 3072},
    });

    const retryDelays = [3, 8];

    for (int retry = 0; retry <= retryDelays.length; retry++) {
      if (retry > 0) {
        await Future.delayed(Duration(seconds: retryDelays[retry - 1]));
      }

      try {
        final response = await http
            .post(Uri.parse(apiUrl),
                headers: {'Content-Type': 'application/json'}, body: body)
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final text =
              data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
          return _parseTasks(text, n);
        }

        if (response.statusCode == 429) {
          throw GeminiException('Rate limit exceeded. Please wait a moment and try again.',
              isRateLimit: true);
        }
        if (response.statusCode == 403) {
          throw GeminiException('API key is restricted or invalid. Please check your Gemini API key.',
              isAuthError: true);
        }
        if (response.statusCode == 503 || response.statusCode == 500) {
          if (retry < retryDelays.length) continue;
          throw GeminiException('Gemini server is temporarily unavailable. Please try again in a few minutes.',
              isServerError: true);
        }

        throw GeminiException('API error ${response.statusCode}. Please try again.');
      } on GeminiException {
        rethrow;
      } catch (e) {
        if (e.toString().contains('SocketException') ||
            e.toString().contains('TimeoutException') ||
            e.toString().contains('HandshakeException')) {
          if (retry < retryDelays.length) continue;
          throw GeminiException('Network error. Please check your internet connection.',
              isNetworkError: true);
        }
        if (retry < retryDelays.length) continue;
        throw GeminiException('Connection failed. Please try again.',
            isNetworkError: true);
      }
    }

    return _generateFallbackTasks(n);
  }

  /// Chuyển đổi dữ liệu văn bản từ API thành danh sách TaskModel.
  List<TaskModel> _parseTasks(String text, int quantity) {
    String jsonStr = _stripCodeFence(text);

    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      final tasks = <TaskModel>[];
      final now = DateTime.now();

      for (int i = 0; i < jsonList.length && tasks.length < quantity; i++) {
        final item = jsonList[i];
        if (item is! Map) continue;
        final name = (item['name'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        final description = (item['description'] ?? '').toString().trim();
        final categoryStr = (item['category'] ?? 'personal').toString();
        final priorityStr = (item['priority'] ?? 'medium').toString();
        final deadlineStr = (item['deadline'] ?? '').toString();

        final category = _parseCategory(categoryStr);
        final priority = _parsePriority(priorityStr);
        final deadline = _parseAndValidateDeadline(deadlineStr, now, priority);

        tasks.add(TaskModel(
          id: 'ai_${now.millisecondsSinceEpoch}_${tasks.length}',
          name: name.length > 60 ? name.substring(0, 60) : name,
          description: description.length > 200
              ? description.substring(0, 200)
              : description,
          category: category,
          priority: priority,
          deadline: deadline,
        ));
      }

      return tasks;
    } catch (_) {
      return _generateFallbackTasks(quantity);
    }
  }

  /// Phân tách một task thành danh sách các subtask.
  Future<List<String>> generateSubtasks(
    String taskName,
    String description,
    int quantity, {
    String? customPrompt,
  }) async {
    final n = quantity.clamp(1, TaskPrompts.maxAiItems);
    final fullPrompt = TaskPrompts.generateSubtasksPrompt(
      taskName: taskName,
      description: description,
      quantity: n,
      customPrompt: customPrompt,
    );

    final apiUrl = '$_geminiBaseUrl?key=$_geminiApiKey';
    const retryDelays = [3, 8];

    for (int retry = 0; retry <= retryDelays.length; retry++) {
      if (retry > 0) {
        await Future.delayed(Duration(seconds: retryDelays[retry - 1]));
      }

      try {
        final response = await http
            .post(Uri.parse(apiUrl),
                headers: {'Content-Type': 'application/json'},
                body: jsonEncode({
                  'contents': [{'parts': [{'text': fullPrompt}]}],
                  'generationConfig': {
                    'temperature': 0.7,
                    'maxOutputTokens': 768,
                  },
                }))
            .timeout(const Duration(seconds: 30));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final text =
              data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
          return _parseSubtasks(text, n);
        }

        if (response.statusCode == 429) {
          throw GeminiException('Rate limit exceeded. Please wait.',
              isRateLimit: true);
        }
        if (response.statusCode == 403) {
          throw GeminiException('API key is restricted or invalid.',
              isAuthError: true);
        }
        if (response.statusCode == 503 || response.statusCode == 500) {
          if (retry < retryDelays.length) continue;
          throw GeminiException('Gemini server is temporarily unavailable. Please try again.',
              isServerError: true);
        }
        if (retry < retryDelays.length) continue;
        throw GeminiException('API error ${response.statusCode}. Please try again.');
      } on GeminiException {
        rethrow;
      } catch (e) {
        if (e.toString().contains('SocketException') ||
            e.toString().contains('TimeoutException') ||
            e.toString().contains('HandshakeException')) {
          if (retry < retryDelays.length) continue;
          throw GeminiException('Network error. Please check your internet connection.',
              isNetworkError: true);
        }
        if (retry < retryDelays.length) continue;
        throw GeminiException('Connection failed. Please try again.',
            isNetworkError: true);
      }
    }
    return [];
  }

  /// Chuyển đổi dữ liệu văn bản từ API thành danh sách tên subtask.
  List<String> _parseSubtasks(String text, int quantity) {
    String jsonStr = _stripCodeFence(text);

    try {
      final List<dynamic> jsonList = jsonDecode(jsonStr);
      return jsonList
          .take(quantity)
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    } catch (_) {
      final lines = jsonStr
          .replaceAll('[', '')
          .replaceAll(']', '')
          .split(',')
          .map((l) => l.trim().replaceAll('"', '').trim())
          .where((l) => l.isNotEmpty && !l.startsWith('{'))
          .take(quantity)
          .toList();
      return lines;
    }
  }

  /// Lấy gợi ý công việc phù hợp với tình hình thời tiết.
  Future<RecommendationModel> getWeatherRecommendations({
    required String username,
    required WeatherModel weather,
    required String city,
    required List<TaskModel> tasks,
    String? cachedAdviceJson,
  }) async {
    if (cachedAdviceJson != null && cachedAdviceJson.isNotEmpty) {
      try {
        final Map<String, dynamic> parsed = jsonDecode(cachedAdviceJson);
        return RecommendationModel.fromJson(parsed, username);
      } catch (_) {}
    }

    final taskNames = tasks.map((t) => t.name).toList();
    final fullPrompt = TaskPrompts.generateWeatherRecommendationPrompt(
      username: username,
      temperature: weather.temperature,
      condition: weather.condition,
      humidity: weather.humidity,
      windSpeed: weather.windSpeed,
      city: city,
      todayTaskNames: taskNames,
    );

    final apiUrl = '$_geminiBaseUrl?key=$_geminiApiKey';

    final body = jsonEncode({
      'contents': [{'parts': [{'text': fullPrompt}]}],
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 1024,
      },
    });

    try {
      final response = await http
          .post(Uri.parse(apiUrl),
              headers: {'Content-Type': 'application/json'}, body: body)
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = _stripCodeFence(
          data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '',
        );
        try {
          final Map<String, dynamic> parsed = jsonDecode(text);
          return RecommendationModel.fromJson(parsed, username);
        } catch (_) {
          return RecommendationModel(
            greeting: 'Hello $username',
            today: 'Today in $city: ${weather.condition}, ${weather.temperature.toStringAsFixed(1)}°C.',
            recommended: taskNames.take(2).toList(),
            avoid: 'Deep work during late hours without rest.',
          );
        }
      }
    } catch (_) {}

    return RecommendationModel.fallback(username);
  }

  /// Loại bỏ các thẻ code block (markdown code fence) khỏi chuỗi kết quả.
  static String _stripCodeFence(String text) {
    String s = text.trim();
    if (s.startsWith('```json')) {
      s = s.substring(7);
    } else if (s.startsWith('```')) {
      s = s.substring(3);
    }
    if (s.endsWith('```')) {
      s = s.substring(0, s.length - 3);
    }
    return s.trim();
  }

  /// Chuyển đổi chuỗi danh mục sang TaskCategory enum.
  static TaskCategory _parseCategory(String str) {
    switch (str.toLowerCase()) {
      case 'study':    return TaskCategory.study;
      case 'work':     return TaskCategory.work;
      case 'health':   return TaskCategory.health;
      case 'personal': return TaskCategory.personal;
      default:         return TaskCategory.personal;
    }
  }

  /// Chuyển đổi chuỗi mức độ ưu tiên sang TaskPriority enum.
  static TaskPriority _parsePriority(String str) {
    switch (str.toLowerCase()) {
      case 'high':   return TaskPriority.high;
      case 'medium': return TaskPriority.medium;
      case 'low':    return TaskPriority.low;
      default:       return TaskPriority.medium;
    }
  }

  /// Xác định mức độ ưu tiên dự phòng dựa trên chỉ mục.
  static TaskPriority _inferPriorityForFallback(int index) {
    if (index == 0) return TaskPriority.high;
    if (index == 1) return TaskPriority.high;
    if (index == 2) return TaskPriority.medium;
    return TaskPriority.low;
  }

  /// Tính toán thời hạn dự phòng dựa trên mức độ ưu tiên.
  static DateTime _calculateDeadline(
    DateTime now,
    TaskPriority priority,
    int index,
  ) {
    final hour = 23;
    final minute = 59;
    switch (priority) {
      case TaskPriority.high:
        final daysAhead = (index % 2) + 1;
        return DateTime(now.year, now.month, now.day + daysAhead, hour, minute);
      case TaskPriority.medium:
        final daysAhead = 3 + (index % 3);
        return DateTime(now.year, now.month, now.day + daysAhead, hour, minute);
      case TaskPriority.low:
        final daysAhead = 7 + (index % 5);
        return DateTime(now.year, now.month, now.day + daysAhead, hour, minute);
    }
  }

  /// Chuyển đổi và kiểm tra tính hợp lệ của chuỗi thời hạn.
  static DateTime _parseAndValidateDeadline(
    String? str,
    DateTime now,
    TaskPriority priority,
  ) {
    if (str == null || str.isEmpty) {
      return _calculateDeadline(now, priority, 0);
    }

    try {
      final parts = str.split(' ');
      if (parts.length >= 2) {
        final dateParts = parts[0].split('-');
        final timeParts = parts[1].split(':');
        if (dateParts.length == 3 && timeParts.length >= 2) {
          final parsed = DateTime(
            int.parse(dateParts[0]),
            int.parse(dateParts[1]),
            int.parse(dateParts[2]),
            int.parse(timeParts[0]),
            int.parse(timeParts[1]),
          );

          final minFuture = now.add(const Duration(hours: 1));
          if (parsed.isAfter(minFuture)) {
            final maxFuture = now.add(const Duration(days: 30));
            if (parsed.isBefore(maxFuture)) {
              return parsed;
            }
            return _calculateDeadline(now, priority, 0);
          }
          return _calculateDeadline(now, priority, 0);
        }
      }
      return _calculateDeadline(now, priority, 0);
    } catch (e) {
      return _calculateDeadline(now, priority, 0);
    }
  }

  /// Tạo danh sách task dự phòng khi không nhận được kết quả từ API.
  static List<TaskModel> _generateFallbackTasks(int quantity) {
    final tasks = <TaskModel>[];
    final now = DateTime.now();

    for (int i = 0; i < quantity; i++) {
      final priority = _inferPriorityForFallback(i);
      final deadline = _calculateDeadline(now, priority, i);

      tasks.add(TaskModel(
        id: 'ai_${now.millisecondsSinceEpoch}_$i',
        name: 'Task ${i + 1}',
        description: 'Generated task',
        category: TaskCategory.work,
        priority: priority,
        deadline: deadline,
      ));
    }
    return tasks;
  }
}
