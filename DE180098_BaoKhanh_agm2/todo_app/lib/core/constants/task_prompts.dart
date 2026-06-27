/// task_prompts.dart — Các prompt template gửi sang Gemini API.
///
/// Mỗi prompt định nghĩa:
/// - Yêu cầu về format output (JSON schema)
/// - Các quy tắc cho AI tuân thủ
/// - Giới hạn số lượng item (max 10)
///
/// Tất cả prompt đều chỉ định rõ output phải là JSON thuần
/// (không markdown fence), không có comment hay preamble.
library;

/// Bộ prompt cho AI Task Manager.
class TaskPrompts {
  TaskPrompts._();

  /// Số lượng tối đa item AI có thể sinh ra trong một request.
  /// Dùng làm clamp để tránh Gemini trả về quá nhiều.
  static const int maxAiItems = 10;

  // ── Prompt: Sinh task từ mục tiêu ──────────────────────────────

  /// Prompt sinh danh sách task từ mô tả mục tiêu của user.
  ///
  /// Ví dụ: "chuẩn bị thi Flutter tuần sau"
  ///
  /// AI trả về JSON array gồm `quantity` task,
  /// mỗi task có: name, description, category, priority, deadline.
  static String generateTasksPrompt({
    required int quantity,
    required String userPrompt,
  }) {
    final n = quantity.clamp(1, maxAiItems);
    final today = _todayReference();
    return '''You are a task generation assistant. Create exactly $n tasks based on the user's request.

# Rules
1. Generate EXACTLY $n tasks. No more, no less.
2. The user request can be in any language and any length — interpret it generously.
3. Each task name: 3-60 characters, actionable and concrete.
4. Each description: 0-200 characters, a brief context (may be empty).
5. Categories: pick the best from {study, work, personal, health}.
6. Priorities: pick the best from {high, medium, low}.
7. Deadlines: distribute within the next 14 days from $today.
   - high priority => 1-3 days from $today
   - medium priority => 4-7 days from $today
   - low priority => 8-14 days from $today
   Time always 23:59 unless urgency suggests an earlier hour.
8. Deadline format MUST be exactly "YYYY-MM-DD HH:mm".
9. Output ONLY a JSON array — no markdown fence, no commentary, no preamble.

# Output schema
[
  {"name": "string", "description": "string", "category": "study|work|personal|health", "priority": "high|medium|low", "deadline": "YYYY-MM-DD HH:mm"},
  ... exactly $n entries ...
]

User request: """$userPrompt"""
''';
  }

  // ── Prompt: Phân rã task thành subtask ─────────────────────────

  /// Prompt phân rã một task thành danh sách subtask.
  ///
  /// AI trả về JSON array gồm `quantity` string (tên subtask).
  static String generateSubtasksPrompt({
    required String taskName,
    required String description,
    required int quantity,
    String? customPrompt,
  }) {
    final n = quantity.clamp(1, maxAiItems);
    final descPart = description.isNotEmpty ? ' Description: """$description"""' : '';
    final userHint = (customPrompt != null && customPrompt.isNotEmpty)
        ? '\nAdditional user instructions: """$customPrompt"""\n'
        : '';

    return '''You are a task breakdown assistant. Break the given task into EXACTLY $n subtasks.

Task: "$taskName"$descPart
$userHint
# Rules
1. Generate EXACTLY $n subtasks. No more, no less.
2. Each subtask: 3-8 words, concrete and actionable. Start with a verb.
3. Cover the natural flow of the task end-to-end (prep -> middle -> finish).
4. Output ONLY a JSON array of $n strings. No markdown, no commentary.

Example output for n=3: ["Gather materials", "Draft outline", "Review and submit"]
''';
  }

  /// Hint hiển thị cho user trong dialog sinh subtask bằng AI.
  static String subtaskDialogHint =
      'Subtasks will be generated based on the task above. You can adjust the quantity and add custom instructions.';

  // ── Prompt: Lời khuyên thời tiết ───────────────────────────

  /// Prompt sinh lời khuyên năng suất dựa trên thời tiết + task hôm nay.
  ///
  /// Trả về JSON object:
  /// - greeting: lời chào personalized
  /// - today: nhận xét thời tiết hôm nay
  /// - recommended: 2-3 hoạt động nên làm
  /// - avoid: 1 điều nên tránh
  static String generateWeatherRecommendationPrompt({
    required String username,
    required double temperature,
    required String condition,
    required int humidity,
    required double windSpeed,
    required String city,
    required List<String> todayTaskNames,
  }) {
    final tasksList = todayTaskNames.isEmpty
        ? '- No tasks scheduled for today.'
        : todayTaskNames.map((t) => '- $t').join('\n');

    return '''You are a personal productivity assistant. Provide a highly personalized and structured productivity recommendation based on the current weather and the user's tasks for today.

# Context
User's Name: $username
Location: $city
Current Weather:
- Temperature: ${temperature.toStringAsFixed(1)}°C
- Condition: $condition
- Humidity: $humidity%
- Wind Speed: ${windSpeed.toStringAsFixed(1)} km/h

User's Tasks for Today:
$tasksList

# Rules
1. Address the user by their name in a friendly greeting (e.g. "Good morning $username 👋" or "Good afternoon $username 👋" depending on weather/time context).
2. For the `today` section: describe how the weather affects the day's flow (e.g., "☀️ Weather is suitable for outdoor tasks.").
3. For the `recommended` list: list 2-3 concrete recommended activities or tasks. Try to suggest actual tasks from the user's list above, with emojis appended. If there are no tasks, suggest realistic productivity or well-being activities suited to the weather (e.g. "Running 🏃" if clear, "Read a book inside 📚" if rainy).
4. For the `avoid` section: suggest 1 specific thing to avoid based on weather or fatigue (e.g., "Deep work at 12PM because of heat.").
5. Output ONLY a valid JSON object matching the output schema. Do NOT include markdown code fences (like ```json), commentary, or preambles.

# Output Schema
{
  "greeting": "Personalized greeting",
  "today": "Weather statement with emoji",
  "recommended": ["Task/Activity 1", "Task/Activity 2"],
  "avoid": "Avoid statement"
}
''';
  }

  /// Trả về ngày hôm nay theo format YYYY-MM-DD.
  static String _todayReference() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
