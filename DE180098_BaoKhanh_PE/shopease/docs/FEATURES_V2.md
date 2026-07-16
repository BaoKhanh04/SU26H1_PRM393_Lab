# Tổng quan các tính năng mới (v2)

Tài liệu này bổ sung cho các file docs/OVERVIEW.md, PRODUCT_FLOW.md, USER_FLOW.md, REVENUE_FLOW.md — mô tả **9 tính năng mới** thêm vào ShopEase:

## 1. Voucher / Discount

**Mục đích:** Cho phép user nhập mã giảm giá khi thanh toán.

**Backend:**
- `backend/src/models/Voucher.js` — Schema voucher (code, type, value, minOrderValue, maxDiscount, expiryDate, ...).
- `backend/src/controllers/voucherController.js` — getAllVouchers, applyVoucher, markVoucherUsed, createVoucher.
- `backend/src/routes/voucherRoutes.js` — Mount tại `/api/vouchers`.
- Backend tự động seed 3 voucher mẫu khi `npm run seed`: `WELCOME10` (10%), `SAVE200K` (200k cố định), `SALE20` (20% tối đa 1tr).

**Frontend:**
- `lib/models/voucher_model.dart` — Model voucher có `calculateDiscount()`, `calculateFinal()`, `isAvailable`.
- `lib/providers/voucher_provider.dart` — Quản lý voucher + voucher đang áp dụng.
- `lib/services/database_service.dart` — 3 method: `getVouchers()`, `applyVoucher(code, total)`, `markVoucherUsed(code)`.
- `lib/screens/cart/cart_screen.dart` — Widget `_VoucherInput` cho user nhập mã + hiển thị discount/finalTotal.

**Luồng:**
1. User mở Cart → nhập mã `WELCOME10` → bấm "Áp dụng".
2. `VoucherProvider.applyVoucher()` → `POST /api/vouchers/apply`.
3. Backend validate mã + tính discount → trả `{voucher, discount, finalTotal}`.
4. UI cập nhật: hiển thị dòng "Giảm (WELCOME10)" và số tiền giảm.
5. Checkout → `OrderProvider.createOrder(... voucherCode, discount, finalTotal)`.
6. Backend lưu 3 field mới vào Order: `discount`, `finalTotal`, `voucherCode`.

## 2. User Profile

**Mục đích:** Xem + chỉnh sửa thông tin cá nhân.

**Backend:**
- `models/User.js` — Thêm `avatar`, `phone`, `address`.
- `controllers/authController.js` — Hàm `updateProfile()` xử lý `PUT /api/auth/profile`.
- `routes/authRoutes.js` — Route `PUT /auth/profile` (yêu cầu auth).

**Frontend:**
- `lib/models/user_model.dart` — Model có avatar, phone, address, copyWith.
- `lib/services/auth_service.dart` — Method `updateProfile()`.
- `lib/providers/auth_provider.dart` — Method `updateProfile()`, `refreshUser()`.
- `lib/screens/profile/user_profile_screen.dart` — Xem thông tin + đăng xuất.
- `lib/screens/profile/edit_profile_screen.dart` — Form sửa họ tên, SĐT, địa chỉ.

## 3. Order History

**Mục đích:** User xem lại các đơn đã đặt.

**Frontend:**
- `lib/screens/order/order_history_screen.dart` — Danh sách đơn hàng (chip trạng thái, danh sách ảnh sản phẩm, số tiền).
- `lib/screens/order/order_detail_screen.dart` — Chi tiết 1 đơn.
- `lib/providers/order_provider.dart` — Method `orderById()`.

**Backend:** API `GET /api/orders` đã có sẵn — trả về orders của user đăng nhập.

## 4. Revenue Chart

**Mục đích:** Biểu đồ doanh thu theo ngày trong tab "Doanh thu".

**Backend:**
- `controllers/orderController.js` — Hàm `getRevenueChart()` aggregate theo ngày (timezone VN), fill 0 cho ngày không có đơn.
- `routes/orderRoutes.js` — Route `GET /orders/revenue-chart?days=30`.

**Frontend:**
- `lib/models/revenue_chart_point.dart` — 1 điểm trên biểu đồ (date, revenue, orderCount).
- `lib/providers/order_provider.dart` — Method `loadRevenueChart(days)` + cache.
- `lib/services/database_service.dart` — `getRevenueChart(days: 30)`.
- `lib/screens/revenue/revenue_screen.dart` — Widget `_ChartSection` dùng `fl_chart` BarChart + `_ChartRangeSelector` (7/14/30 ngày).

**Luồng:** Mở tab Doanh thu → `POST /orders/revenue-chart?days=14` → vẽ bar chart. Tooltip khi chạm bar hiển thị ngày + doanh thu.

## 5. Product Reviews

**Mục đích:** User đánh giá sản phẩm (1-5 sao + bình luận). Rating trung bình + reviewCount của Product tự cập nhật.

**Backend:**
- `models/Review.js` — Schema review (productId, userId, rating, comment).
- `controllers/reviewController.js` — `createReview()`, `getProductReviews()`, `deleteReview()`. Tự cập nhật `product.rating` và `product.reviewCount` bằng cách tính lại trung bình cộng dồn.
- `routes/reviewRoutes.js`.

**Frontend:**
- `lib/models/review_model.dart`.
- `lib/providers/review_provider.dart` — Cache theo productId; tối ưu optimistic UI.
- `lib/services/database_service.dart` — 3 method.
- `lib/widgets/review_section.dart` — Hiển thị list review + dialog viết review với 5-sao picker.

## 6. Wishlist (Yêu thích)

**Mục đích:** User thích/bỏ thích sản phẩm — đồng bộ qua server.

**Backend:**
- `models/Favorite.js` — Compound unique index `{userId, productId}`.
- `controllers/favoriteController.js` — CRUD + `checkFavorite(productId)`.
- `routes/favoriteRoutes.js`.

**Frontend:**
- `lib/providers/favorite_provider.dart` — Set<String> để check nhanh + optimistic UI.
- `lib/screens/favorite/favorite_screen.dart` — Grid sản phẩm yêu thích.
- `lib/widgets/product_card.dart` — Heart icon toggle ở góc ảnh.
- `lib/screens/product/product_detail_screen.dart` — Icon yêu thích trong AppBar.

## 7. Product Comparison

**Mục đích:** So sánh 2 sản phẩm side-by-side (giá, brand, rating, ...).

**Frontend (pure local, không cần backend):**
- `lib/providers/compare_provider.dart` — `List<ProductModel>` tối đa 2.
- `lib/screens/compare/compare_screen.dart` — Bảng so sánh.
- `lib/screens/product/product_detail_screen.dart` — Icon compare trong AppBar.

## 8. Product Filtering (Filter nâng cao)

**Mục đích:** Lọc sản phẩm theo category, brand, khoảng giá, còn hàng.

**Backend:**
- `controllers/productController.js` — `getAllProducts` hỗ trợ query: `q`, `category`, `brand`, `minPrice`, `maxPrice`, `inStock`, `sort`.

**Frontend:**
- `lib/providers/product_provider.dart` — `setFilters()`, `clearFilters()`, `allCategories`, `allBrands`.
- `lib/widgets/filter_sheet.dart` — Bottom sheet filter (chip, text range, switch).
- `lib/screens/product/product_list_screen.dart` — Icon Filter + badge số filter đang active.

## 9. User-uploaded Product Images

**Mục đích:** User chọn ảnh từ thiết bị (gallery), upload lên server.

**Cách làm:** Ảnh → base64 (data URL) → lưu vào `imageUrl` (string). Đơn giản cho bài lab, không cần file storage (S3/Cloudinary).

**Frontend:**
- `pubspec.yaml` — Thêm `image_picker: ^1.1.2`.
- `lib/widgets/image_picker_field.dart` — Widget chọn ảnh (gallery), nén xuống 1024x1024, chất lượng 75%.
- `lib/screens/product/add_product_screen.dart` — Tích hợp ImagePickerField.
- `lib/screens/product/edit_product_screen.dart` — Tích hợp ImagePickerField.
- `lib/widgets/product_card.dart` — Hỗ trợ hiển thị ảnh base64 (`Image.memory(base64Decode(...))`).

**Cần làm thêm:** Cấu hình permission Android (`<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>` trong `android/app/src/main/AndroidManifest.xml` và `NSPhotoLibraryUsageDescription` cho iOS).

---

## Tổng kết

| Feature | Backend | Frontend |
|---|---|---|
| 1. Voucher | ✅ + 3 voucher seed | ✅ |
| 2. User Profile | ✅ | ✅ |
| 3. Order History | ✅ (sẵn) | ✅ + detail |
| 4. Revenue Chart | ✅ | ✅ fl_chart |
| 5. Reviews | ✅ + auto-update rating | ✅ |
| 6. Wishlist | ✅ | ✅ + optimistic UI |
| 7. Compare | ❌ (local only) | ✅ |
| 8. Filter | ✅ (nâng cấp) | ✅ |
| 9. Image Upload | ✅ (base64) | ✅ image_picker |

## Files mới / files sửa

### Backend (mới)
- `models/Review.js`, `models/Voucher.js`, `models/Favorite.js`
- `controllers/reviewController.js`, `controllers/voucherController.js`, `controllers/favoriteController.js`
- `routes/reviewRoutes.js`, `routes/voucherRoutes.js`, `routes/favoriteRoutes.js`

### Backend (sửa)
- `models/User.js` (+avatar, phone, address)
- `models/Order.js` (+discount, finalTotal, voucherCode)
- `models/Product.js` (+reviewCount, salePrice, soldCount)
- `controllers/authController.js` (+updateProfile)
- `controllers/orderController.js` (+getRevenueChart, +voucherCode)
- `controllers/productController.js` (+filter nâng cao)
- `routes/*` (+ route mới)
- `server.js` (+ mount 3 routes mới)
- `utils/seedData.js` (+seed voucher mẫu)

### Frontend (mới)
- `models/review_model.dart`, `models/voucher_model.dart`, `models/revenue_chart_point.dart`
- `providers/review_provider.dart`, `providers/voucher_provider.dart`, `providers/favorite_provider.dart`, `providers/compare_provider.dart`
- `screens/profile/user_profile_screen.dart`, `screens/profile/edit_profile_screen.dart`
- `screens/order/order_history_screen.dart`, `screens/order/order_detail_screen.dart`
- `screens/favorite/favorite_screen.dart`, `screens/compare/compare_screen.dart`
- `widgets/review_section.dart`, `widgets/filter_sheet.dart`, `widgets/image_picker_field.dart`

### Frontend (sửa)
- `main.dart` (+4 MultiProvider)
- `routes/app_routes.dart` (+6 route mới)
- `screens/home_shell.dart` (popup menu + favorite/compare badge)
- `screens/cart/cart_screen.dart` (+voucher input)
- `screens/revenue/revenue_screen.dart` (+chart section)
- `screens/product/*` (+ImagePicker, + heart/compare icons, +review section)
- `services/database_service.dart` (+nhiều method mới)
- `services/auth_service.dart` (+updateProfile)
- `constants/api_constants.dart` (+endpoint mới)
- `theme/app_text_styles.dart` (+bodyMedium)
- `utils/app_snackbar.dart` (+info)
- `widgets/product_card.dart` (+heart, +discount badge)
- `widgets/empty_state.dart` (+subtitle alias)
