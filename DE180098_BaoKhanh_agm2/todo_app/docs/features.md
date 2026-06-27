# AI Task Manager — Features

This document describes all features implemented and currently active in **AI Task Manager**.

---

## 1. Authentication & Session

### Sign In / Sign Up
- Register with a unique username, email, and password.
- Credentials stored in SQLite on the device.
- Duplicate username/email validation before creation.

### Session Persistence
- After successful login, user ID is stored in `SharedPreferences`.
- App restart → `AuthWrapper` checks session → redirects directly to `HomeScreen`.
- Returns to `LoginScreen` only on manual logout.

### Security
- Username and email are locked after registration and cannot be changed.
- Password change: requires old password validation before saving the new one.

---

## 2. Task Management (CRUD)

### Task Structure
Each task includes:

| Field | Description |
|---|---|
| `title` | Task name |
| `description` | Detailed notes |
| `category` | Study, Work, Personal, Health (distinct color + icon) |
| `priority` | High (red), Medium (orange), Low (green) |
| `deadline` | Optional due date and time |
| `status` | `todo` / `done` |
| `subtasks` | Checklist items inside each task |

### Features
- **Manual task creation**: fill in all fields via `CreateTaskForm`.
- **AI task generation**: enter a large goal → Gemini analyzes → returns detailed task list. User reviews and edits each task/subtask before saving.
- **Task editing**: `EditTaskDialog` updates any field.
- **Task deletion**: single or bulk delete.
- **AI Breakdown**: from `TaskDetailDialog`, press **AI Breakdown** — Gemini splits the current task into appropriate subtasks.
- **Overdue alerts**: overdue tasks display a red border and count in the Overdue badge.
- **Subtasks**: checklist items inside each task for granular progress tracking.

### Bulk Operations
- Multi-select mode in `TaskManagerScreen`.
- Bulk update status (To Do / Done).
- Bulk delete.

---

## 3. Kanban Board

- 2-column layout: **To Do** and **Done**.
- Drag-and-drop tasks between columns.
- Dropping into Done automatically marks the task complete.
- Column counts displayed.

---

## 4. AI Integration (Google Gemini 2.5 Flash)

### Automatic Task Generation
1. User enters a goal (e.g., *"Prepare for the Flutter exam next week"*).
2. `GeminiService` sends a prompt containing the goal + context (weather, current tasks).
3. Gemini returns task list: title, category, priority, estimated duration, subtasks.
4. User reviews and edits each task in `AiTaskDialog` before saving.

### AI Breakdown
- In `TaskDetailDialog`, press **AI Breakdown**.
- Gemini splits the current task into appropriate subtasks.

### Weather-Based AI Recommendations
- Dashboard calls `GeminiService.getWeatherRecommendations()` with:
  - Real-time weather (temperature, humidity, wind speed, condition).
  - City name (from `LocationService`).
  - Today's tasks.
- Gemini returns personalized advice: which tasks to prioritize, outdoor activity recommendations, and things to avoid.

---

## 5. Location & Weather

### Location Detection Flow
```
App startup
  └─ LocationService.requestPermissionProactively()
       └─ Geolocator.requestPermission()  ← GPS permission requested early

First load
  └─ getCurrentLocation()
       ├─ GPS (Geolocator) → Nominatim reverse geocoding
       └─ IP fallback (ip-api.com) → Default Ho Chi Minh City
            └─ Cache to SharedPreferences

Dashboard display
  └─ fetchCurrentWeather(lat, lon)
       ├─ WeatherService cache hit (coords match ±0.5°)? → use cached
       └─ Fetch Open-Meteo → cache 30h

  └─ GeminiService.getWeatherRecommendations(..., cachedAdviceJson?)
       ├─ Per-location advice cache hit (12h, key = rounded coords)? → restore from cache
       └─ Cache miss / refresh? → call Gemini API → cache JSON (12h) → display
```

### Per-Location AI Advice Caching
Each location (rounded to 1 decimal place ≈ 10km cells) stores its own AI advice in `SharedPreferences`:

- **Location A** → AI generates Advice A → cached with key `"16.1_108.2"` → displayed immediately
- User switches to **Location B** → AI generates Advice B → cached with key `"10.8_106.6"` → displayed
- User switches back to **Location A** → Advice A restored from cache → no Gemini API call needed

### Location Picker
- Tap the city name on the weather card → opens `LocationPickerSheet` (bottom sheet).
- **Search**: filter 12 preset Vietnamese cities by name.
- **Use Current Location (GPS)**: triggers fresh GPS fetch via `refreshLocation()`.
- **Select preset city**: switches to that location, fetches weather + AI advice for that city.
- Changing location triggers `fetchForLocation()` → fresh weather + AI advice, then caches both.

### Weather API
- **Source**: Open-Meteo API (free, no API key).
- **Data**: temperature, humidity, wind speed, weather code.
- **Display**: `WeatherCard` with icon, color tint, UV index, outdoor recommendation.
- **Weather cache TTL**: 30 hours, coordinate tolerance ±0.5 degrees.
- **AI advice cache TTL**: 12 hours per location.

### Preset Cities
Da Nang, Hoi An, My Son, Ho Chi Minh, Hanoi, Hue, Nha Trang, Quy Nhon, Phan Thiet, Pleiku, Vinh, Thanh Hoa.

---

## 6. Pomodoro Timer

- **Standard cycle**: 25-minute focus → 5-minute short break → 15-minute long break (after 4 cycles).
- **Sound + vibration**: notification when focus or break ends. (Does not use OS local notifications.)
- **Sync**: completed Pomodoro cycles saved to SQLite under the current user account, used for statistics.

---

## 7. Dashboard & Productivity Statistics

### Dashboard
- **Weather card**: city, temperature, humidity, wind speed, UV index, outdoor recommendation.
- **AI advice card**: personalized recommendations from Gemini based on weather + today's tasks.
- **Alert badges**:
  - **Overdue**: count of overdue tasks → tap → navigate to Deadlines tab in Task Manager.
  - **Upcoming**: count of tasks due within 3 days → tap → navigate to the corresponding tab.
- **Today's Progress**: progress bar showing completed/total tasks for today.
- **Location picker**: tap the city name to change location and refresh weather + AI advice.

### Task Manager
- **Tasks tab**: full list, filter by category/priority, search, bulk operations.
- **Deadlines tab**: categorized into Overdue / Upcoming / Future.

### Statistics
- Total tasks, completion rate, outstanding tasks, overdue tasks.
- Pie chart: distribution by category.
- Bar chart: distribution by priority.
- Detailed overdue task list (tap → edit).
- Cumulative Pomodoro focus minutes.

---

## 8. Profile & Settings

### Profile
- Performance summary: registration date, cumulative Pomodoro focus time.
- Avatar library: 6 built-in avatar options.
- Password change (old password required).

### Settings
- **Theme mode**: System / Light / Dark — synced with OS or manually set.
- Design: HSL colors, Mint/Teal accents, modern look.

---

## 9. Data Storage Model

| Layer | Technology | TTL | Data |
|---|---|---|---|
| Primary storage | SQLite (`sqflite`) | Permanent | Users, tasks, subtasks, focus time |
| Session cache | `SharedPreferences` | 1 hour | Login session, GPS location |
| Weather cache | `SharedPreferences` | 30 hours | Weather JSON (Open-Meteo), ±0.5° coord match |
| AI advice cache | `SharedPreferences` | 12 hours | Per-location advice JSON, key = rounded coords |
| Emergency backup | `SharedPreferences` (JSON) | Permanent | Task backup (SQLite failure fallback) |

---

## 10. Removed Features

- ~~Streak counter (consecutive daily completion tracking)~~ — removed for data clarity.
- ~~Local notification service (`flutter_local_notifications`)~~ — not used in the current version.
