/// weather_model.dart — Model dữ liệu thời tiết từ Open-Meteo API.
///
/// Entity object chứa dữ liệu thời tiết hiện tại.
///
/// Nguồn: Open-Meteo API (miễn phí, không cần API key).
/// Endpoint: https://api.open-meteo.com/v1/forecast
///
/// Các trường bao gồm:
/// - Nhiệt độ, độ ẩm, tốc độ gió
/// - Mã thời tiết (weather code) → chuyển thành điều kiện text
/// - Chỉ số UV (tính toán từ nhiệt độ + điều kiện)
/// - Icon và màu biểu diễn thời tiết
///
/// Ví dụ JSON từ API:
/// ```json
/// {
///   "current": {
///     "temperature_2m": 32.5,
///     "relative_humidity_2m": 75,
///     "weather_code": 3,
///     "wind_speed_10m": 12.3
///   }
/// }
/// ```
import 'package:flutter/material.dart';

/// Model dữ liệu thời tiết hiện tại.
///
/// Default values phù hợp cho TP.HCM nếu parse lỗi.
class WeatherModel {
  final double temperature;   // °C
  final String condition;    // "Sunny", "Rainy", "Cloudy", ...
  final int humidity;        // %
  final double windSpeed;     // km/h
  final int weatherCode;     // Mã WMO từ Open-Meteo
  final double latitude;
  final double longitude;

  WeatherModel({
    required this.temperature,
    required this.condition,
    required this.humidity,
    required this.windSpeed,
    required this.weatherCode,
    this.latitude = 10.8231,
    this.longitude = 106.6297,
  });

  /// Parse từ JSON response của Open-Meteo API.
  ///
  /// Mã thời tiết (weather_code) được chuyển thành text.
  /// Nếu thiếu trường nào, dùng default hợp lý.
  factory WeatherModel.fromOpenMeteoJson(Map<String, dynamic> json) {
    final current = json['current'];
    // Mã WMO: 0=Sky clear, 1-3=Mainly clear/Clear, 45/48=Fog, 51-55=Drizzle...
    final code = current['weather_code'] as int? ?? 0;

    return WeatherModel(
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 25.0,
      condition: _mapWeatherCodeToCondition(code),
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 60,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 5.0,
      weatherCode: code,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 10.8231,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 106.6297,
    );
  }

  // ── Icon và màu theo điều kiện thời tiết ─────────────────────────

  /// Icon biểu diễn thời tiết (Material Icons).
  IconData get weatherIcon {
    switch (condition) {
      case 'Sunny':
      case 'Clear':
        return Icons.wb_sunny_outlined;
      case 'Cloudy':
      case 'Foggy':
        return Icons.cloud_outlined;
      case 'Drizzle':
      case 'Rainy':
        return Icons.beach_access_outlined;
      case 'Snowy':
        return Icons.ac_unit_outlined;
      case 'Stormy':
        return Icons.thunderstorm_outlined;
      default:
        return Icons.cloud_queue_outlined;
    }
  }

  /// Màu chủ đạo biểu diễn thời tiết (dùng cho card tint, icon, border).
  Color get weatherColor {
    switch (condition) {
      case 'Sunny':
      case 'Clear':
        return const Color(0xFFFFB300); // Vàng ấm
      case 'Cloudy':
        return const Color(0xFF90A4AE); // Xám xanh
      case 'Rainy':
      case 'Drizzle':
        return const Color(0xFF42A5F5); // Xanh dương
      case 'Stormy':
        return const Color(0xFF7E57C2); // Tím
      case 'Snowy':
        return const Color(0xFF26C6DA); // Cyan
      default:
        return const Color(0xFF0D9488); // Teal mặc định
    }
  }

  // ── Chỉ số UV ───────────────────────────────────────────

  /// Chỉ số UV ước tính (1-11+) dựa trên nhiệt độ và điều kiện.
  ///
  /// Open-Meteo không trả UV trong endpoint `current`, nên tính toán cục bộ.
  /// Đây là ước lượng đơn giản, không phải giá trị thực từ API.
  int get uvIndex {
    if (condition == 'Sunny' || condition == 'Clear') {
      if (temperature > 35) return 10;
      if (temperature > 30) return 8;
      if (temperature > 25) return 6;
      return 4;
    } else if (condition == 'Cloudy' || condition == 'Foggy') {
      if (temperature > 30) return 4;
      return 2;
    } else {
      return 1;
    }
  }

  /// Cấp độ UV dạng text.
  String get uvLevel {
    final uv = uvIndex;
    if (uv <= 2) return 'Low';
    if (uv <= 5) return 'Moderate';
    if (uv <= 7) return 'High';
    if (uv <= 10) return 'Very High';
    return 'Extreme';
  }

  // ── Lời khuyên hoạt động ngoài trời ───────────────────────

  /// Lời khuyên ngắn gọn về hoạt động ngoài trời.
  String get outdoorCondition {
    if (condition == 'Sunny' || condition == 'Clear') {
      if (temperature > 35) return 'Very hot - stay indoors';
      if (temperature > 28) return 'Warm - stay hydrated';
      return 'Great for outdoor activities';
    } else if (condition == 'Cloudy') {
      return 'Mild and overcast';
    } else if (condition == 'Rainy' || condition == 'Drizzle') {
      return 'Rainy - stay indoors';
    } else if (condition == 'Stormy') {
      return 'Storm warning - stay home';
    } else {
      return 'Normal weather';
    }
  }

  // ── Static helpers ─────────────────────────────────────

  /// Chuyển mã thời tiết WMO → text.
  ///
  /// Tham khảo: https://open-meteo.com/en/docs
  /// - 0: Clear sky
  /// - 1-3: Mainly clear / partly cloudy
  /// - 45/48: Fog
  /// - 51-55: Drizzle
  /// - 61-65, 80-82: Rain
  /// - 71-77: Snow
  /// - 95-99: Thunderstorm
  static String _mapWeatherCodeToCondition(int code) {
    if (code == 0) return 'Sunny';
    if (code >= 1 && code <= 3) return 'Cloudy';
    if (code == 45 || code == 48) return 'Foggy';
    if (code >= 51 && code <= 55) return 'Drizzle';
    if ((code >= 61 && code <= 65) || (code >= 80 && code <= 82)) return 'Rainy';
    if (code >= 71 && code <= 77) return 'Snowy';
    if (code >= 95 && code <= 99) return 'Stormy';
    return 'Clear';
  }
}
