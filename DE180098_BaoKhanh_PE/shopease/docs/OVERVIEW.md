# OVERVIEW — ShopEase

## 1. Giới thiệu

**ShopEase** là ứng dụng di động (Flutter) quản lý sản phẩm và giỏ hàng, được xây dựng cho bài **Lab Mobile Programming** của sinh viên.

Ứng dụng cho phép người dùng:

- Đăng ký / Đăng nhập (có Remember Me).
- Quản lý sản phẩm theo mô hình **CRUD** (Create, Read, Update, Delete).
- Tìm kiếm và sắp xếp sản phẩm theo giá.
- Thêm sản phẩm vào giỏ hàng, thanh toán.
- Xem doanh thu tổng hợp hoặc theo Ngày / Tháng / Năm.

## 2. Mục tiêu

| # | Mục tiêu | Đáp ứng |
|---|---|---|
| 1 | Minh họa quy trình phát triển app Flutter hoàn chỉnh | ✓ |
| 2 | Sử dụng Provider làm state management | ✓ |
| 3 | Sử dụng GoRouter để điều hướng và bảo vệ route | ✓ |
| 4 | Kết nối backend REST API (Node.js + MongoDB) | ✓ |
| 5 | Lưu Remember Me bằng SharedPreferences | ✓ |
| 6 | Tách code rõ ràng (models, screens, providers, services, widgets, routes) | ✓ |
| 7 | Code dễ đọc, dễ trình bày trong báo cáo / thuyết trình | ✓ |

## 3. Công nghệ sử dụng

### 3.1 Frontend (Flutter)
- **Ngôn ngữ**: Dart (SDK `^3.12.0`).
- **State management**: `provider ^6.1.2`.
- **Routing**: `go_router ^14.6.2`.
- **HTTP client**: `http ^1.2.2`.
- **Lưu trữ local**: `shared_preferences ^2.3.4` (Remember Me + JWT token).
- **Định dạng**: `intl ^0.20.1` (tiền tệ, ngày tháng).
- **Ảnh**: `cached_network_image ^3.4.1` (cache ảnh sản phẩm).

### 3.2 Backend
- **Runtime**: Node.js + Express (xem `backend/src/`).
- **Database**: MongoDB Atlas (`mongodb+srv://...`).
- **Auth**: JWT token (`jsonwebtoken`).
- **Password hashing**: `bcryptjs`.

## 4. Kiến trúc tổng thể

```
┌───────────────────────────┐                ┌──────────────────────────┐
│        Flutter App        │   HTTP/JSON    │        Backend           │
│                           │  ──────────►   │                          │
│  - Presentation (screens) │                │  - Express routes        │
│  - State (Providers)      │  ◄──────────   │  - Controllers           │
│  - Services (REST calls)  │   JWT + Data   │  - Models (Mongoose)     │
│  - Storage (SharedPrefs)  │                │  - MongoDB Atlas         │
└───────────────────────────┘                └──────────────────────────┘
```

### 4.1 Frontend layers

| Layer | Thư mục | Vai trò |
|---|---|---|
| **Models** | `lib/models/` | Cấu trúc dữ liệu: `ProductModel`, `UserModel`, `CartItemModel`, `OrderModel`. |
| **Providers** | `lib/providers/` | `ChangeNotifier` quản lý state: Auth, Product, Cart, Order. |
| **Services** | `lib/services/` | Gọi REST API, đọc/ghi SharedPreferences, xử lý exception. |
| **Screens** | `lib/screens/` | UI: Login, Register, Product List/Detail/Add/Edit, Cart, Revenue. |
| **Widgets** | `lib/widgets/` | Component tái sử dụng: ProductCard, CustomTextField, EmptyState. |
| **Routes** | `lib/routes/` | Cấu hình GoRouter + redirect theo auth. |
| **Constants / Theme / Utils** | `lib/constants/`, `lib/theme/`, `lib/utils/` | Hằng số, theme, helper (snackbar, formatter). |

### 4.2 Backend layers

| Layer | Thư mục | Vai trò |
|---|---|---|
| **Models** | `backend/src/models/` | Schema Mongoose: `User`, `Product`, `Order`. |
| **Controllers** | `backend/src/controllers/` | Xử lý logic nghiệp vụ từng resource. |
| **Routes** | `backend/src/routes/` | Định nghĩa endpoint REST. |
| **Middleware** | `backend/src/middleware/` | Verify JWT, xử lý lỗi chung. |
| **Utils** | `backend/src/utils/` | Seed data, helper. |

## 5. Luồng hoạt động của app

### 5.1 Khởi động

```
main()
  └─ StorageService.init()                   // Chuẩn bị SharedPreferences
  └─ runApp(MyApp())
       └─ MultiProvider (4 providers)
            └─ AuthProvider.attachToRouter() // Listen router để redirect
            └─ MaterialApp.router
                 └─ GoRouter(AppRoutes.router)
                      └─ redirect() kiểm tra token
                          ├─ Có token  → /
                          └─ Không có  → /login
```

### 5.2 Người dùng chưa đăng nhập
1. Mở app → redirect về `/login`.
2. Nhập email + password (hoặc Remember Me đã lưu → tự điền email).
3. Bấm **Đăng nhập** → `AuthProvider.login()` → REST `POST /api/auth/login`.
4. Lưu token + user vào SharedPreferences.
5. `AppRoutes.router.refresh()` → chuyển về `/` (Home).

### 5.3 Người dùng đã đăng nhập
1. Vào `/` → `HomeShell` (3 tab: Sản phẩm / Giỏ hàng / Doanh thu).
2. **Tab Sản phẩm**:
   - Lần đầu mở → `ProductProvider.loadProducts()` → REST `GET /api/products`.
   - Có thể search realtime (client-side filter theo `name`).
   - Có thể sort theo giá (tăng / giảm dần).
   - Bấm 1 sản phẩm → mở chi tiết.
   - Bấm **Sửa** → mở form edit.
   - Bấm icon **Giỏ** trong card → thêm vào giỏ.
3. **Tab Giỏ hàng**:
   - Tăng / giảm / xoá từng item.
   - Bấm **Thanh toán** → `OrderProvider.createOrder()` → REST `POST /api/orders` → `clearCart()` → `loadOrders()`.
4. **Tab Doanh thu**:
   - Lần đầu mở → `OrderProvider.loadOrders()` → REST `GET /api/orders`.
   - Filter theo **Tất cả / Ngày / Tháng / Năm**.
   - Hiển thị tổng doanh thu + danh sách đơn hàng.

## 6. Điểm nhấn kỹ thuật

- **Single Source of Truth cho Product**: `ProductProvider.products` là nguồn dữ liệu duy nhất. Sau khi `Add / Edit / Delete`, provider gọi `loadProducts()` để refresh.
- **Detail screen luôn lấy dữ liệu mới nhất** từ provider (qua `context.watch`), không dùng `widget.product` đã truyền từ list (tránh hiển thị data cũ).
- **Provider lắng nghe GoRouter**: `AuthProvider.attachToRouter()` đảm bảo login/logout tự động điều hướng, không phải gọi `context.go` thủ công nhiều lần.
- **JWT trong header**: `ApiClient` tự động gắn `Authorization: Bearer <token>` cho mọi request sau khi login.
