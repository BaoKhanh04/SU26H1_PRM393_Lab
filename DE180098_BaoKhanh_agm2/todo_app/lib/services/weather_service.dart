/// weather_service.dart — Dịch vụ lấy thời tiết hiện tại từ Open-Meteo API.
///
/// Nguồn dữ liệu: Open-Meteo (miễn phí, không cần API key).
/// Endpoint: https://api.open-meteo.com/v1/forecast
///
/// Dữ liệu lấy về:
/// - `temperature_2m`: nhiệt độ (°C)
/// - `relative_humidity_2m`: độ ẩm (%)
/// - `weather_code`: mã WMO → chuyển thành text trong WeatherModel
/// - `wind_speed_10m`: tốc độ gió (km/h)
///
/// Caching:
/// - Dùng LocationService để cache weather JSON vào SharedPreferences
/// - TTL: 2 giờ
/// - Kiểm tra tọa độ cache (rounded ±0.5°) trước khi fetch mới
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:todo_app/models/weather_model.dart';
import 'package:todo_app/services/location_service.dart';

/// Dịch vụ thời tiết — singleton.
class WeatherService {
  WeatherService._();

  /// Singleton instance — truy cập qua `WeatherService.instance`.
  static final WeatherService instance = WeatherService._();

  final LocationService _locationService = LocationService.instance;

  // ── Lấy thời tiết hiện tại ───────────────────────────────

  /// Lấy thời tiết cho tọa độ `latitude, longitude`.
  ///
  /// Caching logic:
  /// 1. Nếu `forceRefresh = false`: kiểm tra cache trước
  ///    - So sánh tọa độ cache với tọa độ request (rounded ±0.5° ≈ 50km)
  ///    - Nếu khớp → trả về cache, bỏ qua API call
  /// 2. Fetch từ Open-Meteo API
  /// 3. Lưu vào cache
  ///
  /// `forceRefresh`: bỏ qua cache, luôn fetch mới từ API.
  Future<WeatherModel> fetchCurrentWeather(
    double latitude,
    double longitude, {
    bool forceRefresh = false,
  }) async {
    // Bước 1: kiểm tra cache (nếu không force refresh)
    if (!forceRefresh) {
      final cached = await _locationService.getCachedWeatherJson();
      if (cached != null) {
        try {
          final json = jsonDecode(cached) as Map<String, dynamic>;
          final cachedLat = (json['latitude'] as num?)?.toDouble() ?? 0;
          final cachedLon = (json['longitude'] as num?)?.toDouble() ?? 0;
          // So sánh tọa độ, ±0.5° ≈ 50km
          if ((cachedLat - latitude).abs() < 0.5 &&
              (cachedLon - longitude).abs() < 0.5) {
            return WeatherModel.fromOpenMeteoJson(json);
          }
        } catch (_) {}
      }
    }

    // Bước 2: fetch từ Open-Meteo
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude&longitude=$longitude'
      '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m',
    );
    final response = await http.get(url).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      // Bước 3: lưu vào cache
      await _locationService.cacheWeatherJson(response.body);
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherModel.fromOpenMeteoJson(json);
    }

    throw Exception('Failed to fetch weather: ${response.statusCode}');
  }

  /// Đọc weather đã cache (nếu có), không fetch mới.
  ///
  /// Dùng khi chỉ cần hiển thị nhanh mà không cần dữ liệu mới.
  Future<WeatherModel?> getCachedWeather() async {
    try {
      final cached = await _locationService.getCachedWeatherJson();
      if (cached != null) {
        return WeatherModel.fromOpenMeteoJson(jsonDecode(cached));
      }
    } catch (_) {}
    return null;
  }
}
