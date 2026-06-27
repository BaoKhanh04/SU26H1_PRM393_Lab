/// location_service.dart — Dịch vụ lấy vị trí và cache vị trí/thời tiết/AI advice.
///
/// Chứa 3 nhóm chức năng chính:
///
/// 1. **Location** — Lấy vị trí hiện tại
///    - Ưu tiên GPS device → IP geolocation → stale cache → fallback cứng (TP.HCM)
///    - Cache vào SharedPreferences với TTL 1 giờ
///
/// 2. **Weather Cache** — Cache weather JSON
///    - TTL: 2 giờ
///    - Key: `cached_weather`
///
/// 3. **AI Advice Cache** — Cache lời khuyên AI theo vị trí
///    - TTL: 2 giờ
///    - Key: `cached_advice_{lat_rounded}_{lon_rounded}`
///    - Rounded to 1 decimal ≈ vùng 10km, tránh cache miss không cần thiết
///
/// Preset cities:
/// TP.HCM, Đà Nẵng, Hà Nội, Hội An, Huế, Nha Trang, Quy Nhơn, ...
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── CachedLocation ─────────────────────────────────────────

/// Data class cho vị trí đã cache / vị trí preset.
///
/// Thuộc tính:
/// - `latitude`, `longitude`: tọa độ
/// - `city`: tên thành phố
/// - `fetchedAt`: thời điểm lấy (dùng cho TTL check)
/// - `locationKey`: key ổn định cho per-location caching (làm tròn 1 chữ số ≈ 10km)
class CachedLocation {
  final double latitude;
  final double longitude;
  final String city;
  final DateTime fetchedAt;

  /// Key cho per-location caching.
  /// Làm tròn tọa độ đến 1 chữ số thập phân (≈ 10km).
  /// Ví dụ: 16.0544, 108.2022 → "16.1_108.2"
  String get locationKey =>
      '${latitude.toStringAsFixed(1)}_${longitude.toStringAsFixed(1)}';

  CachedLocation({
    required this.latitude,
    required this.longitude,
    required this.city,
    required this.fetchedAt,
  });

  /// Chuyển thành Map để lưu vào SharedPreferences (JSON).
  Map<String, dynamic> toMap() => {
    'latitude': latitude,
    'longitude': longitude,
    'city': city,
    'fetchedAt': fetchedAt.toIso8601String(),
  };

  /// Tạo từ Map (đọc từ SharedPreferences).
  factory CachedLocation.fromMap(Map<String, dynamic> map) => CachedLocation(
    latitude: (map['latitude'] as num).toDouble(),
    longitude: (map['longitude'] as num).toDouble(),
    city: map['city'] as String,
    fetchedAt: DateTime.parse(map['fetchedAt'] as String),
  );
}

// ── LocationService ────────────────────────────────────────

/// Dịch vụ lấy vị trí — singleton.
class LocationService {
  LocationService._();

  /// Singleton instance — truy cập qua `LocationService.instance`.
  static final LocationService instance = LocationService._();

  // ── SharedPreferences keys ────────────────────────────────

  static const String _locationKey = 'cached_location';      // Vị trí chung
  static const String _weatherCacheKey = 'cached_weather';  // Weather JSON
  static const String _userLocationKey = 'user_selected_location'; // User chọn tay

  /// TTL cho location cache: 1 giờ.
  static const Duration _cacheMaxAge = Duration(hours: 1);

  // ── 1. Request permission ────────────────────────────────

  /// Yêu cầu quyền vị trí một cách chủ động (trước khi user thấy màn hình).
  ///
  /// Được gọi trong `main()` ngay khi app khởi động.
  ///
  /// Trả về `true` nếu có quyền truy cập vị trí (whileInUse hoặc always).
  Future<bool> requestPermissionProactively() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  // ── 2. Lấy vị trí hiện tại (main entry) ─────────────────

  /// Lấy vị trí hiện tại — luôn ưu tiên GPS trước.
  ///
  /// Thứ tự ưu tiên:
  /// 1. **GPS** (`_tryGPSLocation`): lấy vị trí chính xác từ thiết bị
  /// 2. **IP Geolocation** (`_tryIPLocation`): fallback khi GPS không khả dụng
  /// 3. **Stale cache**: cache cũ (hết hạn) — dùng như last resort
  /// 4. **Hard-coded TP.HCM**: fallback cuối cùng
  ///
  /// Luôn cố gắng lấy GPS trước để đảm bảo vị trí chính xác.
  Future<CachedLocation> getCurrentLocation() async {
    // Bước 1: thử GPS
    try {
      final gpsResult = await _tryGPSLocation();
      if (gpsResult != null) {
        await _saveCachedLocation(gpsResult);
        return gpsResult;
      }
    } catch (e) {
      debugPrint('[LocationService] GPS failed: $e');
    }

    // Bước 2: thử IP geolocation
    try {
      final ipResult = await _tryIPLocation();
      if (ipResult != null) {
        await _saveCachedLocation(ipResult);
        return ipResult;
      }
    } catch (e) {
      debugPrint('[LocationService] IP geolocation failed: $e');
    }

    // Bước 3: thử stale cache (dù đã hết hạn)
    try {
      final stale = await _loadCachedLocation();
      if (stale != null) {
        debugPrint('[LocationService] Using stale cache as last resort: ${stale.city}');
        return stale;
      }
    } catch (_) {}

    // Bước 4: fallback cứng TP.HCM
    return CachedLocation(
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      fetchedAt: DateTime.now(),
    );
  }

  /// Refresh vị trí (bỏ qua cache, luôn fetch mới).
  ///
  /// Dùng khi user chủ động bấm nút refresh location.
  Future<CachedLocation> refreshLocation() async {
    try {
      final gpsResult = await _tryGPSLocation();
      if (gpsResult != null) {
        await _saveCachedLocation(gpsResult);
        return gpsResult;
      }
    } catch (e) {
      debugPrint('[LocationService] Refresh GPS failed: $e');
    }

    try {
      final ipResult = await _tryIPLocation();
      if (ipResult != null) {
        await _saveCachedLocation(ipResult);
        return ipResult;
      }
    } catch (e) {
      debugPrint('[LocationService] Refresh IP failed: $e');
    }

    return CachedLocation(
      latitude: 10.8231,
      longitude: 106.6297,
      city: 'Ho Chi Minh City',
      fetchedAt: DateTime.now(),
    );
  }

  // ── 3. Cache helpers (location) ───────────────────────────

  /// Đọc location cache từ SharedPreferences.
  /// Trả về null nếu không có HOẶC đã hết hạn.
  Future<CachedLocation?> _loadCachedLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_locationKey);
      if (raw == null) return null;

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final cached = CachedLocation.fromMap(map);

      // Check TTL
      if (DateTime.now().difference(cached.fetchedAt) > _cacheMaxAge) {
        await prefs.remove(_locationKey);
        return null;
      }
      return cached;
    } catch (_) {
      return null;
    }
  }

  /// Lưu location vào SharedPreferences.
  Future<void> _saveCachedLocation(CachedLocation location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_locationKey, jsonEncode(location.toMap()));
    } catch (_) {}
  }

  /// Xóa location cache.
  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_locationKey);
    } catch (_) {}
  }

  // ── 4. User selected location ────────────────────────────

  /// Đọc vị trí user đã chọn thủ công (từ LocationPickerSheet).
  Future<CachedLocation?> getUserLocation() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_userLocationKey);
      if (raw == null) return null;
      return CachedLocation.fromMap(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Lưu vị trí user đã chọn thủ công.
  Future<void> saveUserLocation(CachedLocation location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_userLocationKey, jsonEncode(location.toMap()));
    } catch (_) {}
  }

  // ── 5. Preset cities ────────────────────────────────────

  /// Danh sách thành phố preset cho LocationPickerSheet.
  ///
  /// Bao gồm: TP.HCM, Đà Nẵng, Hà Nội, Hội An, Huế,
  /// Nha Trang, Quy Nhơn, Phan Thiết, Pleiku, Vinh, Thanh Hóa.
  static List<CachedLocation> get presetCities => [
    CachedLocation(latitude: 16.0544,  longitude: 108.2022,  city: 'Da Nang',        fetchedAt: DateTime.now()),
    CachedLocation(latitude: 16.0600,  longitude: 108.2100,  city: 'Hoi An',         fetchedAt: DateTime.now()),
    CachedLocation(latitude: 15.8800,  longitude: 108.3300,  city: 'My Son',          fetchedAt: DateTime.now()),
    CachedLocation(latitude: 10.8231,  longitude: 106.6297, city: 'Ho Chi Minh',     fetchedAt: DateTime.now()),
    CachedLocation(latitude: 21.0278,  longitude: 105.8342, city: 'Hanoi',          fetchedAt: DateTime.now()),
    CachedLocation(latitude: 16.4677,  longitude: 107.5833, city: 'Hue',            fetchedAt: DateTime.now()),
    CachedLocation(latitude: 11.9384,  longitude: 108.4417, city: 'Nha Trang',      fetchedAt: DateTime.now()),
    CachedLocation(latitude: 13.7650,  longitude: 109.2197, city: 'Quy Nhon',       fetchedAt: DateTime.now()),
    CachedLocation(latitude: 12.2388,  longitude: 109.1967, city: 'Phan Thiet',    fetchedAt: DateTime.now()),
    CachedLocation(latitude: 15.1200,  longitude: 108.8000, city: 'Pleiku',         fetchedAt: DateTime.now()),
    CachedLocation(latitude: 18.7378,  longitude: 105.7850, city: 'Vinh',           fetchedAt: DateTime.now()),
    CachedLocation(latitude: 19.3000,  longitude: 105.1000, city: 'Thanh Hoa',     fetchedAt: DateTime.now()),
  ];

  // ── 6. Per-location AI advice cache ────────────────────

  /// Prefix key cho AI advice cache (per-location).
  static const String _adviceCacheKeyPrefix = 'cached_advice_';
  /// TTL cho AI advice: 2 giờ.
  static const Duration _adviceCacheMaxAge = Duration(hours: 2);

  /// Đọc AI advice đã cache cho một location key.
  ///
  /// `locationKey`: key dạng "16.1_108.2" (rounded coordinates).
  ///
  /// Trả về null nếu:
  /// - Chưa có cache cho location này
  /// - Cache đã hết hạn (> 2 giờ)
  Future<String?> getCachedAdviceJson(String locationKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('$_adviceCacheKeyPrefix$locationKey');
      if (raw == null) return null;

      final map = jsonDecode(raw) as Map<String, dynamic>;
      final fetchedAt = DateTime.parse(map['fetchedAt'] as String);
      if (DateTime.now().difference(fetchedAt) > _adviceCacheMaxAge) {
        await prefs.remove('$_adviceCacheKeyPrefix$locationKey');
        return null;
      }
      return map['json'] as String;
    } catch (_) {
      return null;
    }
  }

  /// Lưu AI advice JSON cho một location key.
  Future<void> cacheAdviceJson(String locationKey, String json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        '$_adviceCacheKeyPrefix$locationKey',
        jsonEncode({
          'json': json,
          'fetchedAt': DateTime.now().toIso8601String(),
        }),
      );
    } catch (_) {}
  }

  /// Xóa toàn bộ AI advice cache.
  Future<void> clearAdviceCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys().where((k) => k.startsWith(_adviceCacheKeyPrefix));
      for (final key in keys) {
        await prefs.remove(key);
      }
    } catch (_) {}
  }

  // ── 7. GPS helper ───────────────────────────────────────

  /// Thử lấy vị trí từ GPS device.
  ///
  /// Sử dụng Nominatim OpenStreetMap reverse geocoding để lấy tên thành phố
  /// từ tọa độ GPS.
  ///
  /// Trả về null nếu:
  /// - GPS service bị tắt
  /// - Không có quyền truy cập vị trí
  /// - Lỗi khi get position hoặc geocoding
  Future<CachedLocation?> _tryGPSLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    // Lấy tọa độ GPS (accuracy: low, timeout: 5s)
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    ).timeout(const Duration(seconds: 5));

    // Reverse geocoding → lấy tên thành phố
    String city = 'Current Location';
    try {
      final url = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse'
        '?format=json&lat=${position.latitude}&lon=${position.longitude}',
      );
      final response = await http.get(url, headers: {
        'User-Agent': 'todo_app_productivity_assistant',
      }).timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        city = data['address']?['city'] ??
            data['address']?['town'] ??
            data['address']?['village'] ??
            data['address']?['state'] ??
            'Current Location';
      }
    } catch (_) {}

    return CachedLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      city: city,
      fetchedAt: DateTime.now(),
    );
  }

  // ── 8. IP Geolocation helper ───────────────────────────

  /// Fallback: lấy vị trí qua IP address (ip-api.com).
  ///
  /// Dùng khi GPS không khả dụng (device tắt GPS, không có quyền).
  Future<CachedLocation?> _tryIPLocation() async {
    final response = await http.get(
      Uri.parse('http://ip-api.com/json'),
    ).timeout(const Duration(seconds: 4));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        return CachedLocation(
          latitude: (data['lat'] as num).toDouble(),
          longitude: (data['lon'] as num).toDouble(),
          city: data['city'] as String,
          fetchedAt: DateTime.now(),
        );
      }
    }
    return null;
  }

  // ── 9. Weather cache helpers ───────────────────────────

  /// TTL cho weather cache: 2 giờ.
  static const Duration _weatherCacheMaxAge = Duration(hours: 2);

  /// Đọc weather JSON đã cache.
  Future<String?> getCachedWeatherJson() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_weatherCacheKey);
      if (raw == null) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final fetchedAt = DateTime.parse(map['fetchedAt'] as String);
      if (DateTime.now().difference(fetchedAt) > _weatherCacheMaxAge) {
        await prefs.remove(_weatherCacheKey);
        return null;
      }
      return map['json'] as String;
    } catch (_) {
      return null;
    }
  }

  /// Lưu weather JSON vào cache.
  Future<void> cacheWeatherJson(String json) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_weatherCacheKey, jsonEncode({
        'json': json,
        'fetchedAt': DateTime.now().toIso8601String(),
      }));
    } catch (_) {}
  }

  /// Xóa weather cache.
  Future<void> clearWeatherCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_weatherCacheKey);
    } catch (_) {}
  }
}
