Bạn hãy implement **Lab 8B – Practical REST API Integration: Turning API Data into Useful Apps** bằng Flutter.

Ứng dụng:
**Weather Companion App**

Mục tiêu:
Xây dựng ứng dụng Flutter sử dụng REST API thời tiết để giúp người dùng xem thông tin thời tiết và đưa ra gợi ý đơn giản.

Ví dụ:

* Có nên mang ô không?
* Có phù hợp đi bộ/chạy bộ không?
* Thời tiết hiện tại như thế nào?

---

# 1. Yêu cầu chung

Code phải:

* Dễ đọc
* Dễ giải thích khi demo
* Không over-engineering
* Tách file rõ ràng
* Mỗi file có trách nhiệm riêng
* Không viết toàn bộ code trong main.dart

Kiến trúc:

```text
lib/

├── main.dart

├── models/
│   └── weather_model.dart

├── services/
│   └── weather_service.dart

├── screens/
│   └── weather_screen.dart

├── widgets/
│   ├── weather_card.dart
│   └── recommendation_card.dart

└── utils/
    └── constants.dart
```

---

# 2. API

Sử dụng một public Weather REST API.

Ưu tiên:

Open-Meteo API

Không yêu cầu API key.

Flow:

User nhập thành phố

↓

Lấy latitude / longitude

↓

Gọi Weather API

↓

Nhận JSON

↓

Convert thành WeatherModel

↓

Hiển thị UI

---

# 3. Model Layer

Tạo:

models/weather_model.dart

Class:

WeatherModel

Chứa các field quan trọng:

```dart
double temperature;

double feelsLike;

double windSpeed;

int humidity;

String weatherDescription;
```

Có:

* constructor
* factory fromJson()

Ví dụ:

```dart
WeatherModel.fromJson(json)
```

Không dùng raw JSON trong UI.

---

# 4. Service Layer

Tạo:

services/weather_service.dart

Class:

WeatherService

Nhiệm vụ:

* Gọi API
* Parse JSON
* Trả về WeatherModel

Function:

```dart
Future<WeatherModel> fetchWeather(
 String city
)
```

Bên trong:

* http.get()
* json.decode()
* xử lý status code
* throw Exception khi lỗi

UI không được gọi http trực tiếp.

---

# 5. Screen

Tạo:

screens/weather_screen.dart

Chức năng:

## Search

Có:

TextField

Button:

"Search"

Ví dụ:

```text
Enter city:

[ Da Nang ]

[Search]
```

---

Sau khi gọi API:

Dùng:

FutureBuilder<WeatherModel>

Flow:

```text
User click Search

↓

Future gọi WeatherService

↓

Loading

↓

Success

↓

Show Weather UI


hoặc


Error

↓

Error message + Retry
```

---

# 6. UI Design

Không chỉ hiện Text.

Tạo các Card:

## Weather Card

Hiển thị:

```
Da Nang

☀ Sunny


Temperature:
30°C


Feels like:
34°C


Humidity:
70%


Wind:
10 km/h
```

---

## Recommendation Card

Tạo logic đơn giản:

Ví dụ:

Nếu:

temperature > 35

Hiện:

"Too hot, avoid outdoor activities"

Nếu:

weather có rain

Hiện:

"Bring an umbrella"

Nếu bình thường:

"Good weather for a walk"

---

# 7. Widgets

weather_card.dart

Class:

WeatherCard

Input:

```dart
WeatherModel weather
```

Chỉ render thông tin thời tiết.

---

recommendation_card.dart

Class:

RecommendationCard

Input:

```dart
WeatherModel weather
```

Chỉ hiển thị lời khuyên.

---

# 8. Loading / Error State

Bắt buộc:

Loading:

```dart
CircularProgressIndicator()
```

Error:

Hiển thị:

```
Something went wrong

[Retry]
```

Retry phải gọi lại API.

---

# 9. main.dart

Chỉ chứa:

* MaterialApp
* Theme
* Home Screen

Không chứa:

* API call
* JSON parsing
* Business logic

---

# 10. Code Organization Explanation

Sau khi code xong giải thích:

Luồng dữ liệu:

```
User

↓

WeatherScreen

↓

WeatherService

↓

Weather API

↓

JSON

↓

WeatherModel.fromJson()

↓

FutureBuilder

↓

Widgets hiển thị
```

Giải thích folder:

models:

* định nghĩa dữ liệu

services:

* làm việc với API

screens:

* quản lý màn hình

widgets:

* component UI

---

# 11. Technical Requirements

Bắt buộc dùng:

* Flutter + Dart
* http package
* async/await
* FutureBuilder
* JSON parsing
* Model class
* Service class

Không dùng:

* Provider
* Bloc
* Riverpod
* Architecture phức tạp

---

# 12. Kết quả cuối

App phải có:

✓ Gọi REST API thật

✓ Parse JSON thành Model

✓ Service Layer

✓ FutureBuilder

✓ Loading state

✓ Error state

✓ UI có ý nghĩa

✓ Có recommendation giúp user ra quyết định

Code phải phù hợp cho sinh viên trình bày Lab 8B.
