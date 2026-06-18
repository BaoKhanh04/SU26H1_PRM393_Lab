import 'package:flutter/material.dart';
import '../models/weather_model.dart';

class RecommendationInfo {
  final String message;
  final IconData icon;
  final List<Color> colors;

  RecommendationInfo({
    required this.message,
    required this.icon,
    required this.colors,
  });
}

class WeatherHelper {
  static RecommendationInfo getRecommendation(WeatherModel weather) {
    // 1. Extreme Heat
    if (weather.temperature > 35.0) {
      return RecommendationInfo(
        message: 'Too hot! Avoid outdoor activities and stay hydrated.',
        icon: Icons.warning_amber_rounded,
        colors: [const Color(0xFFD84315), const Color(0xFFFF8F00)],
      );
    }

    // 2. Rain/Drizzle (WMO codes: 51-67, 80-82, 95-99)
    final code = weather.weatherCode;
    final isRainy = (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || (code >= 95 && code <= 99);
    if (isRainy) {
      return RecommendationInfo(
        message: 'Bring an umbrella, it is rainy outside!',
        icon: Icons.umbrella_rounded,
        colors: [const Color(0xFF1D4ED8), const Color(0xFF3B82F6)],
      );
    }

    // 3. Snow (WMO codes: 71-77, 85-86)
    final isSnowy = (code >= 71 && code <= 77) || (code >= 85 && code <= 86);
    if (isSnowy) {
      return RecommendationInfo(
        message: "Wear warm clothes, it's snowy and cold!",
        icon: Icons.ac_unit_rounded,
        colors: [const Color(0xFF37474F), const Color(0xFF546E7A)],
      );
    }

    // 4. Fog (WMO codes: 45, 48)
    final isFoggy = (code == 45 || code == 48);
    if (isFoggy) {
      return RecommendationInfo(
        message: 'Be careful! Visibility is low due to foggy conditions.',
        icon: Icons.visibility_off_rounded,
        colors: [const Color(0xFF4B5563), const Color(0xFF9CA3AF)],
      );
    }

    // 5. Normal/Pleasant weather
    return RecommendationInfo(
      message: 'Good weather for a walk or outdoor activities!',
      icon: Icons.directions_walk_rounded,
      colors: [const Color(0xFF15803D), const Color(0xFF22C55E)],
    );
  }
}
