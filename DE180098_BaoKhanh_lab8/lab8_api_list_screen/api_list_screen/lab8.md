Bạn hãy implement Lab 8: **Building an API-powered List Screen (Flutter + REST API)**.

Mục tiêu:
Tạo một ứng dụng Flutter đơn giản lấy dữ liệu từ REST API, chuyển JSON thành Dart Model và hiển thị danh sách bằng FutureBuilder + ListView.

Yêu cầu quan trọng:

* Code phải dễ đọc, dễ giải thích trong lúc demo.
* Không dùng kiến trúc quá phức tạp.
* Tách file rõ ràng theo trách nhiệm.
* Mỗi class chỉ nên có một nhiệm vụ.
* Ưu tiên sự đơn giản và tính minh họa cho sinh viên học Flutter Networking.

---

## 1. Project Structure bắt buộc

Tạo cấu trúc:

lib/

```
lib/
│
├── main.dart
│
├── models/
│   └── post_model.dart
│
├── services/
│   └── api_service.dart
│
├── screens/
│   └── post_list_screen.dart
│
└── widgets/
    └── post_card.dart
```

Giải thích:

* models:

  * Chứa các class đại diện dữ liệu từ API.
  * Không chứa logic gọi API.

* services:

  * Chứa toàn bộ code làm việc với REST API.
  * UI không được gọi http trực tiếp.

* screens:

  * Chứa màn hình.
  * Chỉ xử lý hiển thị dữ liệu.

* widgets:

  * Chứa UI component nhỏ để code dễ đọc.

---

# 2. API sử dụng

Dùng API public:

https://jsonplaceholder.typicode.com/posts

GET:

```
/posts
```

Response:

```json
[
 {
   "userId":1,
   "id":1,
   "title":"example",
   "body":"content"
 }
]
```

---

# 3. Model

Tạo:

models/post_model.dart

Yêu cầu:

Class:

PostModel

Fields:

```
int userId;
int id;
String title;
String body;
```

Có:

* constructor
* factory fromJson()

Ví dụ mục tiêu:

```dart
PostModel.fromJson(json)
```

Không sử dụng dynamic map trực tiếp trong UI.

---

# 4. ApiService

Tạo:

services/api_service.dart

Yêu cầu:

Class:

ApiService

Có function:

```dart
Future<List<PostModel>> fetchPosts()
```

Chức năng:

1. Gọi API bằng:

```dart
http.get()
```

2. Kiểm tra statusCode

3. Decode JSON bằng:

```dart
json.decode()
```

4. Convert:

JSON List

↓

List<PostModel>

Nếu lỗi:

throw Exception()

Không để UI biết chi tiết HTTP.

---

# 5. Screen

Tạo:

screens/post_list_screen.dart

Dùng:

FutureBuilder<List<PostModel>>

Flow:

```
Open Screen

     |

Call ApiService.fetchPosts()

     |

Waiting
     |
CircularProgressIndicator


     |

Success
     |
ListView.builder


     |

Error
     |
Error message + Retry button
```

---

# 6. UI Requirement

Hiển thị bằng:

ListView.builder

Mỗi item:

Card

Hiển thị:

```
ID: 1

Title

Body
```

Không hiển thị raw JSON.

---

# 7. Widget tách riêng

Tạo:

widgets/post_card.dart

Class:

PostCard

Input:

```dart
PostModel post
```

Chỉ chịu trách nhiệm render một item.

---

# 8. main.dart

Chỉ làm nhiệm vụ:

* MaterialApp
* Theme đơn giản
* Home:

PostListScreen()

Không viết logic API trong main.dart.

---

# 9. Loading / Error Handling

Bắt buộc có:

Loading:

```dart
CircularProgressIndicator()
```

Error:

```
Something went wrong
```

Có nút:

```
Retry
```

Khi retry gọi lại API.

---

# 10. Code style

Yêu cầu:

* Null safety
* Không dùng package ngoài ngoài http
* Comment ngắn ở phần quan trọng
* Tên biến rõ nghĩa

Ví dụ:

Không:

```dart
var x;
```

Dùng:

```dart
List<PostModel> posts;
```

---

# 11. Sau khi code xong cần giải thích:

Giải thích luồng chạy:

```
User mở app

↓

post_list_screen.dart

↓

ApiService

↓

REST API

↓

JSON

↓

PostModel.fromJson()

↓

FutureBuilder nhận data

↓

ListView.builder hiển thị
```

Giải thích vai trò từng folder:

models
services
screens
widgets

Mục tiêu cuối:

Một app Flutter hoàn chỉnh:

* gọi REST API thành công
* parse JSON
* dùng Model
* dùng FutureBuilder
* có loading/error state
* code dễ đọc để thuyết trình.
