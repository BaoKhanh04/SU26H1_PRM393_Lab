# AI Task Manager — Layer-First Architecture

Tài liệu mô tả chi tiết cấu trúc kiến trúc phân lớp (Layer-First Architecture) của dự án **AI Task Manager**, vai trò từng thư mục, luồng dữ liệu và các mối quan hệ giữa các lớp.

---

## 1. Cấu trúc Thư mục

```
lib/
├── main.dart                    # Entry point — khởi tạo app, request location permission
├── core/
│   ├── constants/               # Hằng số hệ thống (prompts, config)
│   │   └── task_prompts.dart
│   ├── theme/                   # Design tokens, màu sắc, giao diện sáng/tối
│   │   ├── app_design_system.dart
│   │   └── app_theme.dart
│   └── utils/                  # Tiện ích dùng chung
│       └── date_utils.dart
├── database/                   # Lớp lưu trữ SQLite
│   └── database_service.dart
├── models/                     # Data entities
│   ├── recommendation_model.dart
│   ├── task_model.dart
│   ├── user_model.dart
│   └── weather_model.dart
├── screens/                    # Full-page screens
│   ├── auth_wrapper.dart       # Định tuyến auth
│   ├── dashboard_screen.dart   # Dashboard + weather + AI advice
│   ├── home_screen.dart        # Scaffold chính (nav, FAB)
│   ├── kanban_board_screen.dart
│   ├── login_screen.dart
│   ├── profile_screen.dart
│   ├── settings_screen.dart
│   ├── statistics_screen.dart
│   └── task_manager_screen.dart
├── services/                   # Business logic + API integration
│   ├── auth_service.dart
│   ├── backup_cache.dart
│   ├── gemini_service.dart
│   ├── location_service.dart   # GPS + IP geolocation + cache
│   └── weather_service.dart    # Open-Meteo API + cache
└── widgets/                    # Reusable UI components
    ├── advice_card.dart
    ├── ai_task_dialog.dart
    ├── app_button.dart
    ├── app_card.dart
    ├── app_text_field.dart
    ├── create_task_form.dart
    ├── edit_task_dialog.dart
    ├── filter_section.dart
    ├── kanban_board.dart
    ├── location_picker.dart    # City picker bottom sheet
    ├── outdoor_task_card.dart
    ├── pomodoro_timer.dart
    ├── stat_card.dart
    ├── statistics_dialog.dart
    ├── task_card.dart
    ├── task_detail_dialog.dart
    ├── theme_toggle.dart
    └── weather_card.dart
```

---

## 2. Trách nhiệm từng Lớp

### `core/` — Cấu hình dùng chung

| Thư mục | Vai trò |
|---|---|
| `constants/` | Prompt templates gửi tới Gemini API |
| `theme/` | Design tokens (màu HSL, border, radius), `AppTheme` (Material light/dark) |
| `utils/` | Hàm tiện ích ngày giờ |

### `models/` — Data Entities

Các class thuần Dart chuyển đổi Map ↔ Object. Mỗi model có `fromMap` / `toMap` để tương tác với SQLite.

| Model | Mô tả |
|---|---|
| `UserModel` | Tài khoản người dùng (username, email, avatar, focus minutes) |
| `TaskModel` + `SubTaskModel` | Công việc chính và checklist con đi kèm |
| `WeatherModel` | Dữ liệu thời tiết từ Open-Meteo (nhiệt độ, độ ẩm, tốc độ gió, mã thời tiết, tọa độ) |
| `RecommendationModel` | Lời khuyên AI dựa trên thời tiết |

### `database/` — SQLite Layer

`DatabaseService` (Singleton) quản lý toàn bộ tương tác với SQLite:
- Khởi tạo bảng: `users`, `tasks`, `subtasks`
- CRUD operations: `insertTask`, `updateTask`, `deleteTask`, `getTasksForUser`
- Focus time tracking cho Pomodoro

### `services/` — Business Logic

```
UI → Service → Database / API
```

| Service | Trách nhiệm |
|---|---|
| `AuthService` | Đăng ký / đăng nhập / đăng xuất / kiểm tra phiên (SharedPreferences) |
| `LocationService` | GPS (Geolocator) → IP geolocation fallback → Default HCM. Cache location + weather + per-location AI advice vào SharedPreferences. Proactively request permission at app startup. 12 preset cities for manual picker. |
| `WeatherService` | Gọi Open-Meteo API. Check cache trước khi fetch. |
| `GeminiService` | Gửi prompt tới Gemini 2.5 Flash — tạo task từ mục tiêu, phân rã task bằng AI, lời khuyên thời tiết. Hỗ trợ nhận cached advice JSON để tránh gọi API khi đã có. |
| `BackupCache` | Lưu tasks vào SharedPreferences khi SQLite thất bại (emergency fallback) |

**Luồng Location → Weather → AI Advice:**

```
App startup
  └─ LocationService.requestPermissionProactively()  ← quyền GPS
  └─ LocationService.getCurrentLocation()
       ├─ GPS → Nominatim reverse geocoding
       └─ IP fallback → ip-api.com/json → Default Ho Chi Minh City

Dashboard load
  ├─ Display loading spinner
  └─ fetchCurrentWeather(lat, lon)
       ├─ WeatherService cache hit (coords match ±0.5°)? → dùng cached weather
       └─ Fetch Open-Meteo → cache 30h

  └─ GeminiService.getWeatherRecommendations(..., cachedAdviceJson?)
       ├─ Cache hit? → parse & return cached advice ngay
       └─ Cache miss / refresh? → call Gemini API → cache JSON (12h)
            └─ Dashboard hiển thị advice sau khi cache xong

User taps city name
  └─ LocationPickerSheet (bottom sheet)
       ├─ Search preset cities
       ├─ Use Current Location (GPS)
       └─ Select preset city
            └─ _fetchForLocation(selected) → weather + AI advice
                 └─ AI advice được cache với key = rounded coords

User quay lại location cũ
  └─ Advice được khôi phục từ cache → không cần gọi lại Gemini API
```

### `screens/` — Pages

| Screen | Vai trò |
|---|---|
| `AuthWrapper` | Kiểm tra `AuthService.checkLoginStatus()` → định tuyến Login/Home |
| `LoginScreen` | Đăng ký / đăng nhập |
| `HomeScreen` | Scaffold chính: Sidebar (wide), Bottom Nav (mobile), FAB. **Single Source of Truth** lưu `_tasks`, `_currentUser`. Truyền data xuống children qua callbacks. |
| `DashboardScreen` | Weather + AI advice + overdue/upcoming alerts. **Per-location caching**: weather (30h), AI advice (12h, keyed by rounded coordinates). Location picker bottom sheet. |
| `TaskManagerScreen` | CRUD task, filter, bulk operations, deadline view |
| `KanbanBoardScreen` | Drag-drop giữa To Do / Done columns |
| `StatisticsScreen` | Pie chart (category), bar chart (priority), overdue list |
| `ProfileScreen` | Avatar, đổi mật khẩu, performance summary |
| `SettingsScreen` | Theme mode (System / Light / Dark) |

### `widgets/` — Reusable UI

Widget primitive (không phụ thuộc state): `AppButton`, `AppCard`, `AppTextField`, `ThemeToggle`.

Widget phức tạp: `WeatherCard`, `AdviceCard`, `KanbanBoard`, `PomodoroTimer`, `TaskCard`, `TaskDetailDialog`, `AiTaskDialog`, `CreateTaskForm`, `EditTaskDialog`, `StatisticsDialog`, `FilterSection`, `OutdoorTaskCard`, `StatCard`, `LocationPickerSheet`.

---

## 3. Quản lý Trạng thái

Dự án dùng **callback-based state management** — không có thư viện bên thứ ba.

```
User action → Widget gọi callback prop → Screen cha cập nhật state → setState() → UI rebuild
```

- `HomeScreen` là **Single Source of Truth**: chứa `_tasks`, `_currentUser`, `_focusMinutes`
- Các screen/widget nhận data qua constructor props và gọi callback để báo về thay đổi
- `DashboardScreen` dùng instance fields (không static) cho `_currentLocation`, `_currentWeather`, `_currentAdvice`

---

## 4. Lưu trữ & Cache

| Tầng | Công nghệ | TTL | Mục đích |
|---|---|---|---|
| Primary | SQLite (`sqflite`) | Permanent | Tasks, users, subtasks |
| Location | `SharedPreferences` | 1 giờ | Current GPS/IP location |
| Weather | `SharedPreferences` | 30 giờ | Weather JSON (Open-Meteo), keyed by coords ±0.5° |
| AI Advice | `SharedPreferences` | 12 giờ | Per-location advice JSON, keyed by `"{lat_rounded}_{lon_rounded}"` |
| Backup | `SharedPreferences` (JSON) | Permanent | Task backup (SQLite failure fallback) |

---

## 5. API Integrations

| Dịch vụ | API | Mục đích |
|---|---|---|
| Location | Geolocator (device GPS) + Nominatim (reverse geocoding) | Tọa độ + tên thành phố |
| Geolocation fallback | ip-api.com/json | Khi GPS không khả dụng |
| Weather | Open-Meteo API | Nhiệt độ, độ ẩm, tốc độ gió, mã thời tiết |
| AI | Google Gemini 2.5 Flash | Tạo task từ mục tiêu, phân rã task, lời khuyên thời tiết |

---

## 6. Android Configuration

| File | Nội dung |
|---|---|
| `AndroidManifest.xml` | `INTERNET`, `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` permissions |
| `app/build.gradle.kts` | `minSdk=23`, `compileSdk=35`, `isCoreLibraryDesugaringEnabled=true`, `multiDexEnabled=true` |
| `gradle.properties` | AndroidX, `kotlin.incremental=false` (cache fix for cross-drive builds) |
| `settings.gradle.kts` | AGP 9.0.1, Kotlin 2.3.20, Gradle 9.1.0 |
