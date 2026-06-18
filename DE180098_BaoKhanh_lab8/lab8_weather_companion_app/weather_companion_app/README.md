# Weather Companion Pro (Lab 8B Advanced - Flutter)

Ứng dụng **Weather Companion Pro** là phiên bản mở rộng nâng cao của ứng dụng thời tiết, được phát triển bằng **Flutter & Dart**. Ứng dụng tích hợp REST API thời tiết thực tế với kiến trúc phân lớp sạch sẽ (Clean Architecture), dễ hiểu và dễ trình bày khi demo.

Dự án đã đáp ứng hoàn hảo **100% các tiêu chí nâng cao** đề ra trong tài liệu hướng dẫn **Lab 8B Advanced** ([lab8b_advanced.md](file:///e:/SU26_H1/PRM393/lab/DE180098_BaoKhanh_lab8/lab8_weather_companion_app/weather_companion_app/lab8b_advanced.md)).

---

## 1. Kết Quả Kiểm Tra Yêu Cầu Nâng Cao (Advanced Compliance Checklist)

| Yêu cầu nâng cao (Lab 8B Advanced) | Trạng thái | Chi tiết triển khai kỹ thuật |
| :--- | :---: | :--- |
| **Kiến trúc Phân lớp Sạch sẽ** | ✅ Đạt | Tách biệt hoàn toàn `models`, `services`, `screens`, `widgets`, `theme`, và `utils`. |
| **REST API thời tiết thật** | ✅ Đạt | Kết hợp Geocoding API và Forecast API của **Open-Meteo** (truy cập thời gian thực). |
| **Tìm kiếm thành phố nâng cao** | ✅ Đạt | Tích hợp lớp `CitySearchDelegate` động kế thừa từ `SearchDelegate` của Flutter. |
| **Dự báo thời tiết 7 ngày** | ✅ Đạt | Sử dụng `FutureBuilder<List<ForecastModel>>` để tải dự báo 7 ngày cuộn ngang. |
| **Thành phố yêu thích (Favorites)** | ✅ Đạt | Dùng `shared_preferences` để lưu/xóa danh sách thành phố yêu thích lâu dài (local). |
| **Màn hình Chi tiết (Detail Screen)** | ✅ Đạt | Thêm `WeatherDetailScreen` hiển thị lưới 6 chỉ số: Nhiệt độ, Độ ẩm, Gió, Áp suất, Tầm nhìn, UV. |
| **Chế độ Tối/Sáng (Dark Mode)** | ✅ Đạt | Tạo `AppTheme` với Dark/Light themes; quản lý lưu trữ trạng thái qua SharedPreferences. |
| **Giả lập thông báo cảnh báo** | ✅ Đạt | Hiển thị Dialog chào mừng và cảnh báo sức khỏe nếu nhiệt độ thành phố vượt quá 35°C lúc mở app. |
| **Không dùng State Management ngoài** | ✅ Đạt | Sử dụng quản lý trạng thái có sẵn của Flutter (StatefulWidget) ở Root app để truyền dữ liệu. |
| **Bao phủ kiểm thử (Widget Test)** | ✅ Đạt | Đã cập nhật và vượt qua kiểm thử widget thành công (`All tests passed!`). |

---

## 2. Cấu Trúc Thư Mục Dự Án (Advanced Project Structure)

Mã nguồn được phân tách theo đúng cấu trúc tiêu chuẩn đề ra:

```text
lib/
├── main.dart                      # Điểm khởi chạy, cấu hình Route, quản lý trạng thái Theme Mode
├── models/
│   ├── weather_model.dart         # Chứa dữ liệu thời tiết hiện tại và các chỉ số chi tiết (áp suất, tầm nhìn, UV)
│   ├── forecast_model.dart        # Chứa dữ liệu dự báo thời tiết theo ngày (ngày, nhiệt độ, mô tả, emoji)
│   └── city_model.dart            # Định nghĩa thực thể thành phố (tên, quốc gia, vĩ độ, kinh độ)
├── services/
│   ├── weather_service.dart       # Gọi API lấy dữ liệu thời tiết hiện tại và dữ liệu dự báo 7 ngày
│   ├── location_service.dart      # Gọi API Geocoding để chuyển đổi tên thành phố thành tọa độ địa lý
│   └── storage_service.dart       # Lưu trữ local (Favorites & Theme Mode) sử dụng SharedPreferences
├── screens/
│   ├── home_screen.dart           # Màn hình chính (Search, Weather Card, 7-Day Forecast, Recommendation)
│   ├── weather_detail_screen.dart # Màn hình hiển thị chi tiết lưới 6 chỉ số thời tiết mở rộng
│   └── favorite_screen.dart       # Màn hình danh sách thành phố yêu thích, hỗ trợ vuốt để xóa (Dismissible)
├── widgets/
│   ├── weather_card.dart          # Thẻ hiển thị thời tiết hiện tại, hỗ trợ nhấn để chuyển sang Detail Screen
│   ├── forecast_card.dart         # Thẻ hiển thị thông tin thời tiết dự báo cuộn ngang
│   ├── recommendation_card.dart   # Thẻ hiển thị khuyến nghị ngoài trời dựa trên thuật toán thời tiết
│   └── city_search_delegate.dart  # Hỗ trợ tìm kiếm và gợi ý trực tiếp danh sách thành phố theo cụm từ gõ
├── utils/
│   ├── constants.dart             # Lưu trữ các URL API và ánh xạ mã thời tiết (WMO codes)
│   └── weather_helper.dart        # Chứa logic nghiệp vụ khuyến nghị thời tiết (Recommendation Logic)
└── theme/
    └── app_theme.dart             # Cấu hình giao diện Light Theme và Premium Dark Slate Theme
```

---

## 3. Luồng Hoạt Động Dữ Liệu (Advanced Data Flow)

Dưới đây là sơ đồ luồng dữ liệu khi người dùng tương tác tìm kiếm thành phố mới hoặc chọn từ danh sách yêu thích:

```mermaid
graph TD
    User([Người dùng tương tác]) -->|1. Chọn/Tìm kiếm Thành Phố| HomeScreen[screens/home_screen.dart]
    HomeScreen -->|2. Kích hoạt tìm kiếm| Search[widgets/city_search_delegate.dart]
    Search -->|3. Gọi Geocoding API| LocationService[services/location_service.dart]
    LocationService -->|4. Kết quả danh sách CityModel| Search
    
    Search -->|5. Trả về CityModel được chọn| HomeScreen
    
    subgraph Parallel API Calls [Gọi API song song qua FutureBuilder]
        HomeScreen -->|6a. Yêu cầu Current Weather| WeatherService[services/weather_service.dart]
        HomeScreen -->|6b. Yêu cầu 7-Day Forecast| WeatherService
    end

    WeatherService -->|7a. Trả về WeatherModel| WeatherFB{FutureBuilder - WeatherModel}
    WeatherService -->|7b. Trả về List - ForecastModel| ForecastFB{FutureBuilder - List ForecastModel}
    
    WeatherFB -->|Dữ liệu thành công| WeatherCard[widgets/weather_card.dart]
    WeatherFB -->|Dữ liệu thành công| RecommendationCard[widgets/recommendation_card.dart]
    WeatherFB -->|Nhiệt độ > 35°C & Mở app| AlertDialog[Giả lập cảnh báo nắng nóng cực đoan]
    
    ForecastFB -->|Dữ liệu thành công| ForecastCard[widgets/forecast_card.dart]
    
    WeatherCard -->|Người dùng click thẻ| DetailScreen[screens/weather_detail_screen.dart]
    
    HomeScreen -->|Thao tác Favorite| Storage[services/storage_service.dart]
    Storage -->|Lưu/Xóa| SharedPrefs[(SharedPreferences)]
```

### Các bước hoạt động chi tiết:
1.  **Tìm kiếm & Phân giải vị trí:** Khi người dùng nhấn vào thanh tìm kiếm trên `HomeScreen`, lớp `CitySearchDelegate` được kích hoạt. Lớp này gọi đến `LocationService` để truy vấn danh sách thành phố phù hợp theo thời gian thực từ API Open-Meteo.
2.  **Chọn thành phố:** Người dùng nhấn chọn một thành phố từ danh sách gợi ý. Đối tượng `CityModel` (chứa tọa độ vĩ độ/kinh độ) được gửi trả về cho `HomeScreen`.
3.  **Tải dữ liệu bất đồng bộ song song:** `HomeScreen` thực hiện cập nhật trạng thái và chạy đồng thời hai luồng `Future`:
    *   `_weatherFuture`: Lấy thời tiết hiện tại bao gồm các thông số chi tiết (nhiệt độ cảm nhận, độ ẩm, tốc độ gió, áp suất khí quyển, tầm nhìn) và chỉ số UV cực đại trong ngày.
    *   `_forecastFuture`: Lấy thông tin dự báo thời tiết cho 7 ngày kế tiếp.
4.  **Cập nhật giao diện:** Hai `FutureBuilder` độc lập tiếp nhận và cập nhật dữ liệu khi sẵn sàng:
    *   **Weather FutureBuilder**: Vẽ thẻ `WeatherCard` hiển thị thời tiết hiện tại và thẻ `RecommendationCard` đưa ra lời khuyên. Nếu đây là lần tải đầu tiên lúc mở ứng dụng và nhiệt độ lớn hơn 35°C, một hộp thoại `AlertDialog` cảnh báo sẽ được kích hoạt để nhắc nhở sức khỏe người dùng.
    *   **Forecast FutureBuilder**: Dựng danh sách cuộn ngang (`ListView.builder`) chứa các thẻ `ForecastCard` cho 7 ngày tới.
5.  **Xem chi tiết**: Khi người dùng nhấn vào `WeatherCard`, điều hướng `Navigator` sẽ đẩy màn hình `WeatherDetailScreen` lên, hiển thị chi tiết lưới 6 chỉ số thời tiết mở rộng một cách trực quan.
6.  **Lưu trữ yêu thích**: Người dùng có thể nhấn nút **Favorite** trên màn hình chính để lưu trữ thành phố hiện tại vào bộ nhớ trong thông qua `StorageService` (lưu trữ dưới dạng danh sách chuỗi JSON). Màn hình `FavoriteScreen` cho phép quản lý danh sách này, hỗ trợ xóa nhanh bằng cách vuốt (Dismissible) và chọn thành phố để tải nhanh dữ liệu thời tiết ở HomeScreen.

---

## 4. Giải Thích Triển Khai Các Tính Năng Nâng Cao

### A. Quản lý Dark Mode (`lib/theme/app_theme.dart` & `lib/main.dart`)
*   Ứng dụng xây dựng bộ Theme màu sắc tinh tế: Light Theme sạch sẽ sử dụng tông Slate/Blue nhạt, Dark Theme cao cấp sử dụng màu nền Slate sẫm (`0xFF0F172A`) giảm mỏi mắt.
*   Trạng thái bật/tắt Dark Mode được quản lý tại Root widget `WeatherCompanionApp` (`lib/main.dart`). Khi người dùng nhấn nút chuyển đổi trên HomeScreen, callback `onThemeToggle` được kích hoạt để thay đổi trạng thái giao diện và tự động đồng bộ hóa xuống bộ nhớ thiết bị qua `StorageService`.

### B. Màn hình Chi tiết lưới 6 chỉ số (`lib/screens/weather_detail_screen.dart`)
Hiển thị giao diện GridView 2 cột đối xứng với các biểu tượng màu sắc sinh động và có chú thích chi tiết cho từng chỉ số:
1.  **Temperature (Nhiệt độ)**: Hiển thị nhiệt độ thực tế và nhiệt độ cảm nhận.
2.  **Humidity (Độ ẩm)**: Hiển thị phần trăm độ ẩm và phân loại mức dễ chịu (Khô, Thoải mái, Ẩm).
3.  **Wind Speed (Tốc độ gió)**: Hiển thị tốc độ kèm theo phân loại gió theo thang đo Beaufort (Lặng gió, Gió nhẹ, Gió vừa, Gió mạnh).
4.  **Pressure (Áp suất khí quyển)**: Hiển thị theo đơn vị hPa và phân loại áp suất cao hay thấp.
5.  **Visibility (Tầm nhìn)**: Chuyển đổi mét thành km và phân loại độ thông thoáng tầm nhìn.
6.  **UV Index (Chỉ số tia cực tím)**: Hiển thị chỉ số UV cực đại trong ngày kèm theo phân loại mức độ rủi ro (Thấp, Trung bình, Cao, Rất cao).

### C. Lưu trữ Thành phố Yêu thích (`lib/services/storage_service.dart`)
*   Do `shared_preferences` không hỗ trợ lưu danh sách đối tượng Dart tùy chỉnh trực tiếp, `StorageService` đã serialize danh sách `CityModel` thành các chuỗi JSON bằng phương thức `json.encode` và lưu dưới dạng `List<String>`.
*   Khi đọc ra, ứng dụng phân tích cú pháp chuỗi JSON đó trở lại thành danh sách đối tượng `CityModel`. 
*   Thao tác xóa tại `FavoriteScreen` sử dụng widget `Dismissible` hỗ trợ tính năng vuốt để xóa, kèm theo tính năng **Undo** (hoàn tác) cực kỳ chuyên nghiệp khi người dùng lỡ tay xóa nhầm thành phố.

---

## 5. Hướng Dẫn Chạy & Kiểm Thử Hệ Thống

### Khôi phục và Cài đặt thư viện:
```bash
flutter pub get
```

### Chạy ứng dụng:
```bash
flutter run
```

### Chạy bộ kiểm thử Widget Test:
```bash
flutter test
```
*(Widget Test đã được cấu hình mock dữ liệu SharedPreferences trước khi chạy để kiểm tra khả năng dựng màn hình HomeScreen, hộp tìm kiếm và vòng xoay tải dữ liệu bất đồng bộ. Kết quả kiểm thử: `All tests passed!`)*
