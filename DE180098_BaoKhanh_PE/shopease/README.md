# ShopEase - Product Management & Shopping Cart App

Ứng dụng mua sắm đơn giản được xây dựng bằng Flutter & Firebase, dành cho bài lab Mobile Programming.

## Tính năng chính

- ✅ Đăng ký / Đăng nhập (Firebase Authentication)
- ✅ Remember Me (SharedPreferences)
- ✅ CRUD sản phẩm (Firestore)
- ✅ Tìm kiếm & sắp xếp sản phẩm realtime
- ✅ Giỏ hàng (thêm, tăng/giảm, xóa)
- ✅ Thanh toán (Checkout)
- ✅ Thống kê doanh thu (theo ngày/tháng/năm)

## Tech stack

| Công nghệ | Mục đích |
|---|---|
| Flutter 3.x | Framework cross-platform |
| Dart 3.x | Ngôn ngữ lập trình |
| Firebase Auth | Xác thực người dùng |
| Cloud Firestore | Cơ sở dữ liệu NoSQL |
| Provider | State management |
| go_router | Điều hướng |
| SharedPreferences | Lưu trữ local |
| intl | Định dạng tiền tệ, ngày tháng |

## Bắt đầu nhanh

```bash
# 1. Cài đặt dependencies
flutter pub get

# 2. Cấu hình Firebase (xem docs/firebaseGuidline.md)
flutterfire configure

# 3. Chạy app trên thiết bị/emulator
flutter run
```

## Cấu trúc thư mục

```
shopease/
├── lib/
│   ├── main.dart
│   ├── firebase_options.dart
│   ├── constants/app_constants.dart
│   ├── models/           # User, Product, CartItem, Order
│   ├── providers/        # Auth, Product, Cart, Order
│   ├── services/         # Auth, Database, Storage
│   ├── routes/           # go_router
│   ├── utils/            # AppFormatters
│   ├── widgets/          # ProductCard, CustomTextField, EmptyState
│   └── screens/
│       ├── home_shell.dart
│       ├── auth/         # Login, Register
│       ├── product/      # List, Detail, Add, Edit
│       ├── cart/         # Cart
│       └── revenue/      # Revenue
├── docs/                 # 13 file tài liệu Markdown
└── android/              # Cấu hình Android + Firebase
```

## Tài liệu

Đọc các file trong thư mục `docs/` để hiểu chi tiết:

- `OVERVIEW.md` - Tổng quan dự án
- `PROJECT_STRUCTURE.md` - Cấu trúc thư mục chi tiết
- `ARCHITECTURE.md` - Kiến trúc tổng thể
- `BEGINNER_GUIDE.md` - Hướng dẫn cho người mới
- `DATA_MODELS.md` - Giải thích các Model
- `USER_FLOW.md` - Luồng đăng ký/đăng nhập
- `PRODUCT_FLOW.md` - Luồng CRUD sản phẩm
- `CART_FLOW.md` - Luồng giỏ hàng
- `REVENUE_FLOW.md` - Luồng doanh thu
- `CODE_EXPLANATION.md` - Giải thích Provider, state, Firebase
- `firebaseGuidline.md` - **Hướng dẫn setup Firebase từ A-Z**
- `PRESENTATION_GUIDE.md` - Hướng dẫn thuyết trình
- `featureMore.md` - Hơn 60 ý tưởng tính năng mở rộng (có AI)

## Thiết lập Firebase

Xem chi tiết trong [`docs/firebaseGuidline.md`](docs/firebaseGuidline.md).

Tóm tắt:

1. Tạo project trên [Firebase Console](https://console.firebase.google.com).
2. Cài FlutterFire CLI: `dart pub global activate flutterfire_cli`.
3. Chạy `flutterfire configure` để tạo `firebase_options.dart` và `google-services.json`.
4. Bật Authentication (Email/Password).
5. Tạo Firestore Database.

## Tác giả

Đồ án cuối kỳ môn Mobile Programming.

## License

MIT License - sử dụng tự do cho mục đích học tập.