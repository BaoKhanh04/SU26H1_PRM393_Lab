/// recommendation_model.dart — Model lời khuyên AI từ Gemini.
///
/// Chứa 4 trường chính được trả về từ Gemini API khi gọi
/// `GeminiService.getWeatherRecommendations()`:
///
/// - `greeting`: lời chào personalized theo tên user
/// - `today`: nhận xét về thời tiết hôm nay
/// - `recommended`: danh sách hoạt động nên làm (2-3 item)
/// - `avoid`: một điều nên tránh hôm nay
///
/// JSON schema (do Gemini trả về):
/// ```json
/// {
///   "greeting": "Good morning Khanh 👋",
///   "today": "☀️ Warm day, perfect for outdoor tasks.",
///   "recommended": ["Morning run 🏃", "Finish Flutter homework"],
///   "avoid": "Deep work at noon due to heat."
/// }
/// ```
///
/// Được hiển thị trong `AdviceCard` trên Dashboard.
class RecommendationModel {
  final String greeting;         // "Good morning Khanh 👋"
  final String today;            // "☀️ Weather statement"
  final List<String> recommended; // ["Task 1", "Task 2"]
  final String avoid;             // "Avoid statement"

  RecommendationModel({
    required this.greeting,
    required this.today,
    required this.recommended,
    required this.avoid,
  });

  /// Parse từ JSON Gemini trả về.
  ///
  /// Dùng `defaultUsername` làm fallback nếu JSON không có 'greeting'.
  factory RecommendationModel.fromJson(
    Map<String, dynamic> json,
    String defaultUsername,
  ) => RecommendationModel(
    greeting: json['greeting'] as String? ?? 'Hello $defaultUsername 👋',
    today: json['today'] as String? ?? 'Let\'s make today a great day!',
    recommended: (json['recommended'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [],
    avoid: json['avoid'] as String? ?? 'Don\'t forget to take regular breaks.',
  );

  /// Dữ liệu mặc định khi không thể gọi Gemini (offline, lỗi API).
  factory RecommendationModel.fallback(String username) => RecommendationModel(
    greeting: 'Good day, $username 👋',
    today: '☀️ Let\'s make today a highly productive day!',
    recommended: [
      'Focus on your top priority tasks 🎯',
      'Take short breaks between work ⏱️'
    ],
    avoid: 'Deep work during late hours without rest.',
  );
}
