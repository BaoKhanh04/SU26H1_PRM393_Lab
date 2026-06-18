Bạn hãy xây dựng một ứng dụng Flutter:

# Weather Companion Pro

(Lab 8B – Practical REST API Integration Extended Version)

Mục tiêu:
Tạo một ứng dụng thời tiết thực tế sử dụng REST API, có kiến trúc rõ ràng, dễ giải thích khi demo.

Ứng dụng phải thể hiện đầy đủ:

* REST API Integration
* JSON Parsing
* Dart Model
* Service Layer
* FutureBuilder
* Loading/Error Handling
* Search
* Forecast
* Business Logic Recommendation
* Favorite Cities
* Detail Screen
* Dark Mode
* Notification simulation

Không dùng kiến trúc quá phức tạp.
Ưu tiên:

* dễ đọc
* dễ học
* dễ trình bày

---

# 1. Project Structure

Bắt buộc tổ chức:

lib/

```
lib/

├── main.dart


├── models/
│
├── weather_model.dart
├── forecast_model.dart
└── city_model.dart



├── services/
│
├── weather_service.dart
├── location_service.dart
└── storage_service.dart



├── screens/

├── home_screen.dart
├── weather_detail_screen.dart
└── favorite_screen.dart



├── widgets/

├── weather_card.dart
├── forecast_card.dart
├── recommendation_card.dart
└── city_search_delegate.dart



├── utils/

├── constants.dart
└── weather_helper.dart



└── theme/

└── app_theme.dart

```

---

# 2. API Requirement

Sử dụng REST API thật.

Ưu tiên:

Open-Meteo API

Không hardcode dữ liệu.

Flow:

User nhập thành phố

↓

Location Service

↓

Convert city → latitude longitude

↓

Weather Service

↓

Weather API

↓

JSON

↓

Model

↓

UI

---

# 3. Models

## WeatherModel

File:

models/weather_model.dart

Fields:

```
temperature

feelsLike

humidity

windSpeed

weatherCode

description

```

Có:

* constructor
* factory fromJson()

---

## ForecastModel

File:

models/forecast_model.dart

Chứa:

```
date

temperature

weatherDescription

weatherIcon

```

Dùng cho forecast 7 ngày.

---

## CityModel

File:

models/city_model.dart

Fields:

```
name

latitude

longitude

country

```

---

# 4. Service Layer

## WeatherService

File:

services/weather_service.dart

Chịu trách nhiệm:

* gọi API
* parse JSON
* trả model

Functions:

```
fetchCurrentWeather()

fetchForecast()

```

Return:

WeatherModel

hoặc

List<ForecastModel>

Không để UI gọi http trực tiếp.

---

## LocationService

File:

services/location_service.dart

Nhiệm vụ:

City name

↓

Latitude longitude

---

## StorageService

File:

services/storage_service.dart

Dùng:

shared_preferences

Chức năng:

* save favorite city
* remove favorite
* get favorite cities

---

# 5. Home Screen

File:

screens/home_screen.dart

Chức năng:

## Search City

UI:

```
Search city

[ Da Nang ]

[Search]

```

Sau khi search:

Gọi:

LocationService

↓

WeatherService

---

# 6. Weather Display

Tạo:

widgets/weather_card.dart

Hiển thị:

Ví dụ:

```
Da Nang


☀ Sunny


Temperature

32°C


Feels like

35°C


Humidity

70%


Wind

15 km/h

```

---

# 7. Forecast Feature

Hiển thị 7 ngày:

UI:

```
Forecast


Mon  31°C ☀

Tue  29°C 🌧

Wed  30°C ☁


```

Dùng:

ListView horizontal

Widget:

forecast_card.dart

---

# 8. Recommendation Logic

Tạo:

utils/weather_helper.dart

Không chỉ hiển thị dữ liệu.

Tạo function:

```
getRecommendation(weather)

```

Logic:

Nếu:

temperature > 35

return:

"Too hot, avoid outdoor activities"

Nếu:

weather có rain

return:

"Bring umbrella"

Nếu bình thường:

return:

"Good weather for walking"

---

Widget:

recommendation_card.dart

Hiển thị:

```
Recommendation:

☂ Bring umbrella today

```

---

# 9. Detail Screen

Tạo:

screens/weather_detail_screen.dart

Khi click weather card:

Navigate:

Home

↓

Detail

Detail hiển thị:

```
Weather Details


Temperature

Humidity

Wind

Pressure

Visibility

UV Index

```

---

# 10. Favorite Cities

Tạo:

favorite_screen.dart

User có thể:

Add city

Remove city

Ví dụ:

```
Favorite Cities


⭐ Da Nang

⭐ Tokyo

⭐ Seoul

```

Click city:

Load weather.

---

# 11. Dark Mode

Tạo:

theme/app_theme.dart

Có:

Light Theme

Dark Theme

Thêm button:

Toggle Theme

---

# 12. Notification Simulation

Không cần push notification thật.

Tạo logic:

Khi mở app:

Nếu nhiệt độ > 35:

Hiện:

```
Good morning!

Today is very hot.
Remember to drink water.
```

---

# 13. FutureBuilder

Bắt buộc dùng:

Weather data:

FutureBuilder<WeatherModel>

Forecast:

FutureBuilder<List<ForecastModel>>

States:

Loading:

CircularProgressIndicator

Error:

```
Something went wrong

Retry

```

Success:

Show UI

---

# 14. Error Handling

Xử lý:

* mất mạng
* API lỗi
* city không tồn tại
* response rỗng

Không crash app.

---

# 15. main.dart

Chỉ chứa:

* MaterialApp
* Theme
* Routes
* HomeScreen

Không chứa:

API call

business logic

---

# 16. Code Explanation Requirement

Sau khi tạo code, giải thích:

## Data Flow:

```
User

↓

Screen

↓

Service

↓

REST API

↓

JSON

↓

Model.fromJson()

↓

FutureBuilder

↓

Widgets

```

## Folder Responsibility:

models:

Dữ liệu

services:

API + Storage

screens:

Màn hình

widgets:

UI components

utils:

Business logic

theme:

UI style

---

# 17. Final Result

App phải có:

✓ REST API thật

✓ Search city

✓ Current weather

✓ 7 day forecast

✓ Recommendation system

✓ Favorite cities

✓ Detail screen

✓ Dark mode

✓ Notification simulation

✓ Loading state

✓ Error state

✓ Retry

✓ Clean architecture

Code phải phù hợp để sinh viên giải thích Lab 8B.
