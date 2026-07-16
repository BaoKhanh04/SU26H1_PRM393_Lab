# PROJECT_STRUCTURE — ShopEase

Tài liệu này giải thích **cấu trúc thư mục** của dự án, **vai trò từng folder**, và **nhiệm vụ từng file Dart** trong `lib/`.

Mục tiêu: giúp sinh viên đọc code không bị "lạc" — biết cần vào file nào khi muốn sửa logic.

---

## 1. Sơ đồ tổng

```
shopease/
├── pubspec.yaml                       # Khai báo package
├── lib/                               # Toàn bộ code Flutter (xem bên dưới)
├── backend/                           # Node.js + Express + MongoDB
└── docs/                              # Tài liệu (file này, OVERVIEW, ...)
```

---

## 2. Thư mục `lib/` — Frontend Flutter

```
lib/
├── main.dart                          # Điểm vào: init storage + MultiProvider
│
├── models/                            # Cấu trúc dữ liệu thuần (POJO)
│   ├── product_model.dart
│   ├── user_model.dart
│   ├── cart_item_model.dart
│   └── order_model.dart
│
├── providers/                         # State management (ChangeNotifier)
│   ├── auth_provider.dart
│   ├── product_provider.dart
│   ├── cart_provider.dart
│   └── order_provider.dart
│
├── services/                          # Giao tiếp ngoài app (API, storage)
│   ├── api_client.dart                # Wrapper http với JWT tự động
│   ├── api_exception.dart             # Lớp exception thống nhất
│   ├── auth_service.dart              # Login / register REST
│   ├── database_service.dart          # CRUD products + orders REST
│   └── storage_service.dart           # SharedPreferences (token, user, remember me)
│
├── screens/                           # UI toàn bộ app
│   ├── home_shell.dart                # 3 tab: Product / Cart / Revenue
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── product/
│   │   ├── product_list_screen.dart   # Tab Sản phẩm
│   │   ├── product_detail_screen.dart
│   │   ├── add_product_screen.dart
│   │   └── edit_product_screen.dart
│   ├── cart/
│   │   └── cart_screen.dart           # Tab Giỏ hàng
│   └── revenue/
│       └── revenue_screen.dart        # Tab Doanh thu
│
├── widgets/                           # Component UI tái sử dụng
│   ├── product_card.dart              # Card hiển thị 1 sản phẩm (list)
│   ├── custom_text_field.dart         # TextField có label + icon + validator
│   └── empty_state.dart               # UI khi danh sách rỗng
│
├── routes/                            # Cấu hình điều hướng
│   ├── app_routes.dart                # GoRouter + redirect rule
│   └── auth_bridge.dart               # Cầu nối AuthProvider ↔ GoRouter
│
├── theme/                             # Theme + color + style
│   ├── app_theme.dart
│   ├── app_colors.dart
│   └── app_text_styles.dart
│
├── constants/
│   ├── app_constants.dart             # Hằng số + sampleImages
│   └── api_constants.dart             # Base URL API
│
└── utils/                             # Helper nhỏ
    ├── app_snackbar.dart              # success() / error() / show()
    └── app_formatters.dart            # formatPrice, formatDate, formatDateTime
```

---

## 3. Giải thích từng folder

### 3.1 `lib/models/`

Chứa các class đại diện cho **dữ liệu thuần** (không có logic UI hay gọi API). Mỗi model có 3 phần chính:

- **Constructor có tham số bắt buộc** + giá trị mặc định.
- **`fromMap(map)`** — factory tạo object từ JSON trả về từ API.
- **`toMap()`** — chuyển object thành JSON để gửi lên API.
- **`copyWith(...)`** — tạo bản sao có vài trường thay đổi.

| File | Nhiệm vụ |
|---|---|
| `product_model.dart` | Sản phẩm: `id`, `name`, `description`, `price`, `imageUrl`, `category`. |
| `user_model.dart` | User: `id`, `fullName`, `email`, `password` (chỉ dùng khi đăng ký). |
| `cart_item_model.dart` | 1 dòng trong giỏ: `product` + `quantity` + `subtotal` (computed). |
| `order_model.dart` | Đơn hàng đã checkout: `id`, `items`, `totalPrice`, `createdAt`. |

### 3.2 `lib/providers/`

`ChangeNotifier` — khi state đổi, gọi `notifyListeners()` để mọi `Consumer` / `context.watch` rebuild UI.

| File | State chính | Hàm quan trọng |
|---|---|---|
| `auth_provider.dart` | `isLoggedIn`, `user`, `token`, `fullName`, `email` | `login()`, `register()`, `logout()`, `loadRememberedEmail()`, `saveRememberedEmail()`, `attachToRouter()` |
| `product_provider.dart` | `_products`, `_searchQuery`, `_sortType`, `_isLoading` | `loadProducts()`, `addProduct()`, `updateProduct()`, `deleteProduct()`, `setSearchQuery()`, `setSortType()` |
| `cart_provider.dart` | `_items` (List\<CartItemModel\>) | `addToCart()`, `removeFromCart()`, `increaseQuantity()`, `decreaseQuantity()`, `clearCart()` |
| `order_provider.dart` | `_orders`, `_isLoading` | `createOrder()`, `loadOrders()`, `calculateTotalRevenue()`, `calculateRevenueByDay/Month/Year()`, `fetchRevenue()` |

### 3.3 `lib/services/`

Lớp **giao tiếp** với thế giới bên ngoài: REST API và SharedPreferences.

| File | Nhiệm vụ |
|---|---|
| `api_client.dart` | Wrapper `http.post/get/put/delete`. Tự gắn `Authorization: Bearer <token>` nếu đã login. Trả về `Map`/`List`. |
| `api_exception.dart` | Class `ApiException` mang theo `statusCode` + `message` để UI dễ hiển thị lỗi. |
| `auth_service.dart` | Gọi `POST /api/auth/register` và `POST /api/auth/login`. |
| `database_service.dart` | Gọi `GET/POST/PUT/DELETE /api/products`, `POST/GET /api/orders`, `GET /api/orders/revenue`. |
| `storage_service.dart` | Lưu/đọc `auth_token`, `current_user`, `remember_me_email` qua `SharedPreferences`. |

### 3.4 `lib/screens/`

UI của từng màn hình. Mỗi màn hình là 1 `Widget` (thường là `StatefulWidget` nếu có state riêng).

| File | Nhiệm vụ |
|---|---|
| `home_shell.dart` | Scaffold gốc sau khi login. Bottom nav 3 tab + FAB "Thêm" ở tab Sản phẩm. |
| `auth/login_screen.dart` | Form email + password + Remember Me + link Register. |
| `auth/register_screen.dart` | Form fullName + email + password + confirm password + validate. |
| `product/product_list_screen.dart` | Search bar + sort dropdown + `ListView.builder` các `ProductCard`. |
| `product/product_detail_screen.dart` | Ảnh hero + tên + giá + quantity selector + 2 nút (Add cart / Mua ngay). |
| `product/add_product_screen.dart` | Form tạo sản phẩm mới (ảnh + tên + danh mục + mô tả + giá). |
| `product/edit_product_screen.dart` | Form tương tự Add nhưng pre-fill từ `widget.product`. |
| `cart/cart_screen.dart` | Danh sách item (qty +/-/remove) + footer Tổng tiền + nút Thanh toán. |
| `revenue/revenue_screen.dart` | Hero card tổng doanh thu + filter chips All/Day/Month/Year + lịch sử đơn. |

### 3.5 `lib/widgets/`

Component UI **tái sử dụng** nhiều nơi:

| File | Nhiệm vụ |
|---|---|
| `product_card.dart` | Card 1 sản phẩm trong list (ảnh + tên + giá + nút Add to cart). |
| `custom_text_field.dart` | `TextField` có `labelText` + `prefixIcon` + `validator`. |
| `empty_state.dart` | UI thống nhất khi danh sách rỗng (icon + title + message + optional action). |

### 3.6 `lib/routes/`

| File | Nhiệm vụ |
|---|---|
| `app_routes.dart` | Cấu hình `GoRouter`: list routes + `redirect()` chuyển hướng login/home theo token. |
| `auth_bridge.dart` | Cầu nối: `authRefreshNotifier` (ChangeNotifier rỗng) được `AuthProvider` phát signal khi login/logout, GoRouter lắng nghe để `refresh()`. |

### 3.7 `lib/theme/`, `lib/constants/`, `lib/utils/`

| File | Nhiệm vụ |
|---|---|
| `theme/app_theme.dart` | `ThemeData` cho MaterialApp. |
| `theme/app_colors.dart` | Bảng màu + gradient (heroGradient, primaryGradient). |
| `theme/app_text_styles.dart` | Hằng `TextStyle` (h1, h2, body, price, ...). |
| `constants/app_constants.dart` | `sampleImages`, các chuỗi UI cố định. |
| `constants/api_constants.dart` | `baseUrl = 'http://10.0.2.2:3000'` (Android emulator → host). |
| `utils/app_snackbar.dart` | `success()` / `error()` / `show()` SnackBar thống nhất. |
| `utils/app_formatters.dart` | `formatPrice()` (1.000đ), `formatDate()` (dd/MM/yyyy), `formatDateTime()`. |

---

## 4. Thư mục `backend/` — REST API

```
backend/
├── package.json                     # Express, mongoose, jsonwebtoken, bcryptjs, ...
├── .env / .env.example              # MONGODB_URI, JWT_SECRET, PORT
├── src/
│   ├── server.js                    # Khởi động Express + listen PORT
│   ├── config/
│   │   └── database.js              # Kết nối MongoDB Atlas
│   ├── models/                      # Schema Mongoose
│   │   ├── User.js
│   │   ├── Product.js
│   │   └── Order.js
│   ├── controllers/                 # Logic nghiệp vụ
│   │   ├── authController.js        # register, login
│   │   ├── productController.js     # CRUD + filter
│   │   └── orderController.js       # create + get + revenue (aggregation)
│   ├── routes/
│   │   ├── authRoutes.js            # /api/auth/...
│   │   ├── productRoutes.js         # /api/products/...
│   │   └── orderRoutes.js           # /api/orders/...
│   ├── middleware/
│   │   ├── auth.js                  # verify JWT
│   │   └── errorHandler.js          # catch-all 500
│   └── utils/
│       └── seedData.js              # Seed 12 sản phẩm mẫu
└── docs/                            # Tài liệu backend (xem backend/docs/)
```

---

## 5. Quy ước đặt tên

| Quy ước | Áp dụng |
|---|---|
| **Tiếng Anh** cho class, hàm, biến, file. | `ProductModel`, `loadProducts()`, `_searchQuery`. |
| **Tiếng Việt** cho **comment** giải thích logic. | `/// Thêm sản phẩm vào giỏ hàng.`. |
| File Dart đặt tên theo class chính (lowercase_with_underscores). | `product_list_screen.dart` ↔ `ProductListScreen`. |
| Private field bắt đầu bằng `_`. | `List<ProductModel> _products = []`. |
