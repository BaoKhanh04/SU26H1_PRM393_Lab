# LUỒNG VỊ TRÍ — THỜI TIẾT — AI ASSISTANT

> Tài liệu mô tả chi tiết luồng: lấy vị trí → gọi API thời tiết → gọi AI assistant → lưu trữ và gọi lại (cache).

---

## 1. TỔNG QUAN KIẾN TRÚC

### 1.1 Các file tham gia

| File | Vai trò |
|---|---|
| `lib/services/location_service.dart` | Singleton — quản lý vị trí + TẤT CẢ cache |
| `lib/services/weather_service.dart` | Singleton — gọi Open-Meteo API |
| `lib/services/gemini_service.dart` | Singleton — gọi Gemini AI API |
| `lib/models/weather_model.dart` | Data model cho thời tiết |
| `lib/models/recommendation_model.dart` | Data model cho AI advice |
| `lib/screens/home_screen.dart` | Điều phối: gọi location → weather → AI |
| `lib/widgets/advice_card.dart` | Hiển thị AI recommendations |
| `lib/widgets/location_picker.dart` | Bottom sheet chọn thành phố |
| `lib/core/constants/task_prompts.dart` | Prompt template cho AI |

### 1.2 Mô hình cache tập trung

```
LocationService.instance (Singleton)
  │
  ├─ Location Cache         → SharedPreferences 'cached_location'     TTL: 1h
  ├─ User Location          → SharedPreferences 'user_selected_location'  PERMANENT
  ├─ Weather Cache          → SharedPreferences 'cached_weather'        TTL: 2h
  └─ AI Advice Cache        → SharedPreferences 'cached_advice_{lat}_{lon}' TTL: 2h

WeatherService.instance (Singleton)
  └─ Ủy quyền cache cho LocationService
```

### 1.3 Điểm cuối API

| API | URL | Key | Dùng cho |
|---|---|---|---|
| **Open-Meteo** (thời tiết) | `api.open-meteo.com/v1/forecast` | Không cần | Thời tiết hiện tại |
| **Nominatim OSM** (geocoding) | `nominatim.openstreetmap.org/reverse` | Không cần | Tọa độ → tên thành phố |
| **ip-api.com** (IP geolocation) | `ip-api.com/json` | Không cần | Fallback lấy thành phố qua IP |
| **Gemini API** (AI) | `generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent` | Cần API key env | AI recommendations |

---

## 2. SƠ ĐỒ LUỒNG TỔNG THỂ

```
HomeScreen.initState()
  │
  └─ _loadData()                                      [Load tasks]
        │
        └─ _generateSessionAdvice()
              │
              ├─ LocationService.getUserLocation()      [SharedPrefs: user_selected_location]
              │     ├─ Nếu có → dùng tọa độ đã lưu
              │     └─ Nếu null → Default: Da Nang (16.0544, 108.2022)
              │
              ├─ WeatherService.fetchCurrentWeather(lat, lon)
              │     ├─ LocationService.getCachedWeatherJson()  [TTL: 2h]
              │     │     └─ SharedPreferences: 'cached_weather'
              │     │           └─ Kiểm tra: tọa độ khớp ±0.5°
              │     ├─ [MISS] Open-Meteo API
              │     │     └─ LocationService.cacheWeatherJson(json)
              │     └─ Trả về WeatherModel
              │
              ├─ LocationService.getCachedAdviceJson(locationKey)  [TTL: 2h]
              │     └─ SharedPreferences: 'cached_advice_{lat_rounded}_{lon_rounded}'
              │
              ├─ [MISS] GeminiService.getWeatherRecommendations()
              │     ├─ TaskPrompts.generateWeatherRecommendationPrompt(...)
              │     ├─ POST: Gemini API (temperature: 0.7, maxTokens: 1024)
              │     └─ Trả về RecommendationModel
              │
              └─ LocationService.cacheAdviceJson(locationKey, json)  [TTL: 2h]
                    │
                    └─ Props truyền xuống:
                          DashboardScreen
                            ├─ sessionLocation
                            ├─ sessionWeather  → advice_card.dart
                            └─ sessionAdvice   → advice_card.dart
```

---

## 3. CHI TIẾT TỪNG LỚP

---

## 3.1 LỚP VỊ TRÍ — `LocationService`

### Cấu trúc Singleton
```dart
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();
}
```

### Lớp `CachedLocation`
```dart
class CachedLocation {
  final double latitude;
  final double longitude;
  final String city;
  final DateTime fetchedAt;

  /// Key cho cache — tọa độ làm tròn 1 decimal ≈ vùng 10km
  /// VD: lat=16.05, lon=108.20 → key="16.0_108.2"
  String get locationKey => '${latitude.toStringAsFixed(1)}_${longitude.toStringAsFixed(1)}';
}
```

### 12 Thành phố preset (Việt Nam)
```dart
static const List<CachedLocation> presetCities = [
  CachedLocation(latitude: 16.0544, longitude: 108.2022, city: 'Da Nang'),
  CachedLocation(latitude: 15.8801, longitude: 108.3383, city: 'Hoi An'),
  CachedLocation(latitude: 10.8231, longitude: 106.6297, city: 'Ho Chi Minh'),
  CachedLocation(latitude: 21.0285, longitude: 105.8542, city: 'Hanoi'),
  CachedLocation(latitude: 16.4637, longitude: 107.5909, city: 'Hue'),
  CachedLocation(latitude: 12.2388, longitude: 109.1967, city: 'Nha Trang'),
  CachedLocation(latitude: 13.7804, longitude: 109.2187, city: 'Quy Nhon'),
  CachedLocation(latitude: 11.9394, longitude: 108.4419, city: 'Dalat'),
  CachedLocation(latitude: 15.1200, longitude: 108.8000, city: 'Quang Nam'),
  CachedLocation(latitude: 16.0500, longitude: 108.2400, city: 'Tam Ky'),
  CachedLocation(latitude: 17.4800, longitude: 106.5000, city: 'Vinh'),
  CachedLocation(latitude: 20.8449, longitude: 106.6881, city: 'Hai Phong'),
];
```

### Luồng `getUserLocation()`

```
getUserLocation()
  ├─ SharedPreferences: 'user_selected_location'
  │     └─ Nếu có → return CachedLocation
  │
  └─ [Không có user location] → return Default Da Nang
        (16.0544, 108.2022)
```

### Luồng `getCurrentLocation()` — tự động chọn nguồn

```
getCurrentLocation()
  │
  ├─ _loadCachedLocation()              [SharedPrefs: cached_location, TTL: 1h]
  │     └─ Nếu còn valid → return ngay
  │
  ├─ _tryGPSLocation()                  [GPS device]
  │     ├─ Geolocator.getCurrentPosition()
  │     ├─ Nominatim OSM reverse geocoding
  │     │     GET nominatim.openstreetmap.org/reverse
  │     │       ?lat={lat}&lon={lon}&format=json
  │     │     → Trả về: { city: "Da Nang" }
  │     ├─ _saveCachedLocation()
  │     └─ return CachedLocation(lat, lon, city)
  │
  └─ _tryIPLocation()                   [IP Fallback]
        GET ip-api.com/json
        → Trả về: { lat, lon, city }
```

### Cache System — 4 loại cache trong LocationService

```dart
// 1. Location cache — 1 giờ
SharedPreferences 'cached_location'      // JSON, TTL 1h

// 2. User-selected location — permanent
SharedPreferences 'user_selected_location'  // JSON

// 3. Weather cache — 2 giờ
SharedPreferences 'cached_weather'          // JSON, TTL 2h
// Key check: coordinates within ±0.5°

// 4. AI Advice cache — 2 giờ, per-location
SharedPreferences 'cached_advice_{lat}_{lon}' // JSON, TTL 2h
// Key = rounded to 1 decimal ≈ 10km zone
```

---

## 3.2 LỚP THỜI TIẾT — `WeatherService`

### Cấu trúc Singleton
```dart
class WeatherService {
  WeatherService._();
  static final WeatherService instance = WeatherService._();
  final LocationService _locationService = LocationService.instance;
}
```

### API Open-Meteo (không cần API key)
```
GET https://api.open-meteo.com/v1/forecast
  ?latitude=16.0544
  &longitude=108.2022
  &current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m
  &timezone=Asia/Ho_Chi_Minh
```

### Luồng `fetchCurrentWeather(latitude, longitude, {forceRefresh})`

```
fetchCurrentWeather(lat, lon)
  │
  ├─ forceRefresh = false → kiểm tra cache
  │     ├─ LocationService.getCachedWeatherJson()
  │     ├─ Parse JSON → check: coordinates match ±0.5°
  │     ├─ Check TTL: fetchedAt < now - 2h ?
  │     └─ [HIT] return WeatherModel.fromOpenMeteoJson(cached)
  │
  └─ [MISS] Gọi Open-Meteo API
        ├─ GET api.open-meteo.com/v1/forecast?...
        ├─ Parse response JSON
        ├─ Cache: LocationService.cacheWeatherJson(json)
        └─ return WeatherModel.fromOpenMeteoJson(fresh)
```

### Data model `WeatherModel`

```dart
class WeatherModel {
  final double latitude;
  final double longitude;
  final double temperature;        // °C
  final double humidity;           // %
  final int weatherCode;           // WMO code (0-99)
  final double windSpeed;          // km/h

  // Computed getters:
  String condition    // "Sunny", "Cloudy", "Rainy", ...
  IconData weatherIcon
  Color weatherColor
  int uvIndex         // 1-11
  String uvLevel      // "Low", "Moderate", "High", "Very High"
  String outdoorCondition
}
```

### WMO Weather Code Mapping

| Code | Condition | Icon | Color |
|---|---|---|---|
| 0 | Sunny | `wb_sunny` | Amber |
| 1-3 | Cloudy | `cloud` | Gray |
| 45/48 | Foggy | `foggy` | Blue Grey |
| 51-55 | Drizzle | `grain` | Light Blue |
| 61-65/80-82 | Rainy | `thunderstorm` | Blue |
| 71-77 | Snowy | `ac_unit` | Light Blue |
| 95-99 | Stormy | `flash_on` | Purple |

---

## 3.3 LỚP AI — `GeminiService`

### Cấu trúc Singleton
```dart
class GeminiService {
  GeminiService._();
  static final GeminiService instance = GeminiService._();
}
```

### API Endpoint
```
POST https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent
  ?key={GEMINI_API_KEY}

Headers:
  Content-Type: application/json

Body:
{
  "contents": [{ "parts": [{ "text": "<prompt>" }] }],
  "generationConfig": {
    "temperature": 0.7,
    "maxOutputTokens": 1024
  }
}
```

### Luồng `getWeatherRecommendations()` — **cache-first**

```dart
Future<RecommendationModel> getWeatherRecommendations({
  required String username,
  required WeatherModel weather,
  required String city,
  required List<TaskModel> tasks,
  String? cachedAdviceJson,
}) async {
  // 1. Cache-first: nếu có cachedAdviceJson → parse trả về ngay
  if (cachedAdviceJson != null) {
    try {
      final map = jsonDecode(cachedAdviceJson);
      return RecommendationModel.fromJson(map, username);
    } catch (_) {
      // Parse lỗi → gọi API bình thường
    }
  }

  // 2. [MISS] Gọi Gemini API
  final prompt = TaskPrompts.generateWeatherRecommendationPrompt(
    username: username,
    weather: weather,
    city: city,
    tasks: tasks,
  );

  final response = await _callGemini(prompt, maxTokens: 1024);

  // 3. Parse JSON response → RecommendationModel
  final parsed = jsonDecode(response);
  return RecommendationModel.fromJson(parsed, username);
}
```

### Cấu trúc `RecommendationModel`

```dart
class RecommendationModel {
  final String greeting;     // Lời chào cá nhân hóa
  final String today;       // Mô tả thời tiết hôm nay
  final List<String> recommended;  // Gợi ý task nên làm
  final List<String> avoid;       // Nên tránh làm gì

  // Fallback khi API lỗi hoàn toàn
  factory RecommendationModel.fallback(String username) => ...
}
```

### Retry Logic (3 lần thử)

```dart
Future<String> _callGemini(String prompt, {int maxTokens = 1024}) async {
  int retryCount = 0;

  while (retryCount < 3) {
    try {
      final response = await _postToGemini(prompt, maxTokens);
      return _stripCodeFence(response);
    } on GeminiException catch (e) {
      if (e.isRateLimit || e.isAuthError) {
        rethrow;  // Không retry rate limit / auth error
      }
      // Server error / network error → retry
    }

    retryCount++;
    if (retryCount < 3) {
      await Future.delayed(Duration(seconds: [3, 8][retryCount - 1]));
    }
  }

  // Fallback khi thất bại hoàn toàn
  return _generateFallbackRecommendation();
}
```

| Error | Retry? | Delay |
|---|---|---|
| 429 Rate Limit | ❌ | — |
| 403 Auth Error | ❌ | — |
| 500/503 Server Error | ✅ | 3s, 8s |
| Network Error | ✅ | 3s, 8s |
| Parse Error | ✅ | 3s, 8s |

---

## 3.4 ĐIỀU PHỐI TRONG `HomeScreen`

### State variables
```dart
CachedLocation? _sessionLocation;     // Lưu qua navigation
WeatherModel? _sessionWeather;        // Lưu qua navigation
RecommendationModel? _sessionAdvice; // Lưu qua navigation
bool _sessionAdviceLoading = false;   // Loading state
```

### `_generateSessionAdvice()`
```dart
Future<void> _generateSessionAdvice() async {
  setState(() => _sessionAdviceLoading = true);

  try {
    // 1. Lấy vị trí
    final locationService = LocationService.instance;
    CachedLocation? location = await locationService.getUserLocation();
    location ??= CachedLocation(  // Default fallback
      latitude: 16.0544,
      longitude: 108.2022,
      city: 'Da Nang',
      fetchedAt: DateTime.now(),
    );

    // 2. Lấy thời tiết
    final weatherService = WeatherService.instance;
    final weather = await weatherService.fetchCurrentWeather(
      location.latitude,
      location.longitude,
    );

    // 3. Kiểm tra advice cache
    final locationKey = location.locationKey;
    final cachedAdvice = await locationService.getCachedAdviceJson(locationKey);

    // 4. Gọi AI
    final advice = await _callGemini(locationKey, location, weather);

    setState(() {
      _sessionLocation = location;
      _sessionWeather = weather;
      _sessionAdvice = advice;
      _sessionAdviceLoading = false;
    });
  } catch (e) {
    setState(() => _sessionAdviceLoading = false);
  }
}
```

### `_callGemini()`
```dart
Future<RecommendationModel> _callGemini(
  String locationKey,
  CachedLocation location,
  WeatherModel weather,
) async {
  final locationService = LocationService.instance;
  final geminiService = GeminiService.instance;

  final advice = await geminiService.getWeatherRecommendations(
    username: _currentUser?.username ?? 'User',
    weather: weather,
    city: location.city,
    tasks: _tasks,
  );

  // Cache lại cho 2 giờ
  final adviceJson = jsonEncode({
    'greeting': advice.greeting,
    'today': advice.today,
    'recommended': advice.recommended,
    'avoid': advice.avoid,
  });
  await locationService.cacheAdviceJson(locationKey, adviceJson);

  return advice;
}
```

### `_refreshSessionAdvice()` — buộc refresh
```dart
Future<void> _refreshSessionAdvice() async {
  final locationService = LocationService.instance;
  await locationService.clearWeatherCache();
  await locationService.clearAdviceCache();
  await _generateSessionAdvice();
}
```

---

## 4. LUỒNG ĐỔI VỊ TRÍ (USER CHỌN THÀNH PHỐ MỚI)

```
User nhấn đổi vị trí trên Dashboard
  └─ _openLocationPicker()
        └─ LocationPickerSheet (bottom sheet)
              │
              ├─ [Chọn thành phố preset]
              │     └─ _selectLocation(CachedLocation)
              │           └─ Navigator.pop(location)
              │
              └─ [Chọn GPS]
                    └─ LocationService.refreshLocation()
                          └─ Navigator.pop(location)

Quay lại HomeScreen._changeLocation(newLocation)
  ├─ setState(() { _sessionLocation = newLocation })
  ├─ LocationService.clearWeatherCache()
  ├─ LocationService.clearAdviceCache()
  ├─ LocationService.saveUserLocation(newLocation)     [PERMANENT]
  ├─ WeatherService.fetchCurrentWeather(newLat, newLon)
  │     └─ [MISS] → Open-Meteo API → cache
  └─ _callGemini(newLocationKey, newLocation, weather)
        └─ GeminiService.getWeatherRecommendations()
              └─ LocationService.cacheAdviceJson(newKey, json)
```

---

## 5. BẢNG TÓM TẮT CÁC HÀM

| Hàm | File | Mô tả |
|---|---|---|
| `getUserLocation()` | `location_service.dart` | Lấy vị trí user (ưu tiên: user đã chọn → GPS → IP → default) |
| `getCurrentLocation()` | `location_service.dart` | Tự động chọn: cache → GPS → IP → default |
| `refreshLocation()` | `location_service.dart` | Bỏ qua cache, lấy GPS mới nhất |
| `saveUserLocation()` | `location_service.dart` | Lưu vị trí user đã chọn (permanent) |
| `getCachedWeatherJson()` | `location_service.dart` | Đọc cache thời tiết |
| `cacheWeatherJson()` | `location_service.dart` | Lưu cache thời tiết (TTL: 2h) |
| `clearWeatherCache()` | `location_service.dart` | Xóa cache thời tiết |
| `getCachedAdviceJson()` | `location_service.dart` | Đọc cache AI advice |
| `cacheAdviceJson()` | `location_service.dart` | Lưu cache AI advice (TTL: 2h) |
| `clearAdviceCache()` | `location_service.dart` | Xóa cache AI advice |
| `fetchCurrentWeather()` | `weather_service.dart` | Lấy thời tiết (cache → API → cache) |
| `getWeatherRecommendations()` | `gemini_service.dart` | Lấy AI advice (cache → API) |
| `_generateSessionAdvice()` | `home_screen.dart` | Điều phối: vị trí → thời tiết → AI |
| `_callGemini()` | `home_screen.dart` | Gọi Gemini + cache kết quả |
| `_refreshSessionAdvice()` | `home_screen.dart` | Xóa cache + gọi lại AI |
| `_changeLocation()` | `home_screen.dart` | Đổi vị trí + refresh weather/AI |

---

## 6. BẢNG CACHE TỔNG HỢP

| Data | SharedPreferences Key | TTL | Trigger Clear |
|---|---|---|---|
| Location (auto) | `cached_location` | 1 giờ | `_loadCachedLocation()` tự động |
| Location (user) | `user_selected_location` | Vĩnh viễn | — |
| Weather | `cached_weather` | 2 giờ | `_changeLocation()`, `_refreshSessionAdvice()` |
| AI Advice | `cached_advice_{lat}_{lon}` | 2 giờ | `_changeLocation()`, `_refreshSessionAdvice()` |
