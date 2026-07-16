# CODE_EXPLANATION — Các khái niệm Flutter / Provider / GoRouter / REST trong ShopEase

Tài liệu này giải thích các khái niệm **lập trình** được sử dụng trong đồ án, hướng tới sinh viên đã học Dart cơ bản nhưng chưa quen với Provider, GoRouter, và luồng state.

---

## 1. Provider hoạt động như thế nào?

### 1.1 Vấn đề

Trong Flutter, mỗi widget có lifecycle riêng. Nếu 2 widget cách xa nhau trong cây (vd: CartScreen và Badge trên HomeShell) muốn chia sẻ dữ liệu, truyền qua constructor rất cồng kềnh và phải rebuild cả cây.

### 1.2 Provider giải quyết thế nào?

Provider cho phép:
- Tạo **1 instance** của class (`ChangeNotifier`) ở gốc cây widget.
- Mọi widget **con/cháu** truy cập instance đó qua `BuildContext`.
- Khi dữ liệu thay đổi → gọi `notifyListeners()` → các widget đang lắng nghe tự rebuild.

### 1.3 Lifecycle trong ShopEase

```
main()
  └─ runApp(MyApp())
       └─ MultiProvider(
            providers: [
              ChangeNotifierProvider(create: (_) => AuthProvider()),
              ChangeNotifierProvider(create: (_) => ProductProvider()),
              ChangeNotifierProvider(create: (_) => CartProvider()),
              ChangeNotifierProvider(create: (_) => OrderProvider()),
            ],
            child: MaterialApp.router(...),
          )
```

→ Tất cả Provider được **tạo 1 lần** khi app khởi động, và tồn tại suốt vòng đời app.

### 1.4 Ba cách truy cập Provider

#### (a) `context.read<T>()` — lấy 1 lần (không rebuild)

Dùng khi gọi **hàm** (không cần rebuild khi state đổi):

```dart
context.read<CartProvider>().addToCart(product);
```

#### (b) `context.watch<T>()` — lắng nghe và rebuild

Dùng trong `build()` của widget khi UI **phụ thuộc vào state**:

```dart
@override
Widget build(BuildContext context) {
  final product = context.watch<ProductProvider>().products[index];
  return Text(product.name);
}
```

→ Mỗi lần `ProductProvider` gọi `notifyListeners()`, widget này sẽ rebuild.

#### (c) `Consumer<T>(builder: ...)` — chỉ 1 phần widget rebuild

```dart
Consumer<ProductProvider>(
  builder: (context, provider, child) {
    return DropdownButton<SortType>(
      value: provider.sortType,
      onChanged: (v) => provider.setSortType(v!),
      // ...
    );
  },
)
```

→ Khi `ProductProvider` notify, chỉ phần `builder` rebuild. Ưu điểm: **khoanh vùng** rebuild (hiệu năng tốt hơn).

### 1.5 Tóm lại

| Cách | Khi nào dùng |
|---|---|
| `context.read<T>()` | Gọi hàm (không cần rebuild). |
| `context.watch<T>()` | UI phụ thuộc state, muốn cả widget rebuild. |
| `Consumer<T>` | UI phụ thuộc state, muốn chỉ 1 phần rebuild. |

### 1.6 Ví dụ thực tế trong ShopEase

| Vị trí | Cách dùng | Lý do |
|---|---|---|
| `ProductListScreen` rendering list | `Consumer<ProductProvider>` | Chỉ phần list rebuild, search bar không cần. |
| `ProductDetailScreen` lấy data | `context.watch<ProductProvider>()` trong `build` | Toàn bộ screen cần data mới nhất sau edit. |
| `ProductListScreen` gọi `loadProducts()` | `context.read<ProductProvider>()` | Chỉ gọi hàm, không cần rebuild. |
| `HomeShell` bottom nav badge | `Consumer<CartProvider>` | Chỉ badge cần rebuild khi item count đổi. |

---

## 2. State update ra sao?

### 2.1 Quy trình chuẩn

```
1. UI nhận user action (tap, onChanged, ...)
   └─ Gọi hàm trên Provider (qua context.read<T>()).

2. Provider thay đổi state (vd: _items.add(...))
   └─ Gọi notifyListeners().

3. Flutter framework quét các widget đang watch/Consumer.
   └─ Với mỗi widget phụ thuộc T: đánh dấu "dirty".

4. Scheduler chạy build() lại cho các widget dirty.
   └─ UI hiển thị data mới.
```

### 2.2 Ví dụ: thêm vào giỏ

```dart
// 1. UI onPressed
onTap: () {
  context.read<CartProvider>().addToCart(product);   // ← bước 2
  AppSnackBar.success(context, 'Đã thêm vào giỏ');
},

// 2. Provider
void addToCart(ProductModel product) {
  // ... thêm vào _items ...
  notifyListeners();    // ← bước 2
}

// 3. Consumer ở HomeShell lắng nghe
Consumer<CartProvider>(builder: (context, cart, _) {
  return Badge(label: Text('${cart.itemCount}'));    // ← bước 3 (rebuild)
})
```

### 2.3 Vì sao `notifyListeners()` quan trọng?

Nếu quên gọi, state đã đổi nhưng UI **không biết** → app hiển thị data cũ. Provider trong Flutter bắt buộc phải gọi `notifyListeners()` sau khi mutate state (trong code của đồ án, các Provider đều gọi đúng).

---

## 3. Widget liên kết Provider như thế nào?

### 3.1 3 cách (đã nói ở §1.4)

Nhắc lại:

| Cách | Vai trò |
|---|---|
| `context.read` | Gọi hàm (one-shot). |
| `context.watch` | UI rebuild khi state đổi. |
| `Consumer<T>` | Khoanh vùng rebuild (performance). |

### 3.2 Best practice trong ShopEase

- **Trong `build()`**: dùng `context.watch` hoặc `Consumer`.
- **Trong callback** (`onTap`, `onPressed`, `onChanged`): dùng `context.read`.
- **Trong `initState()` và `dispose()`**: dùng `context.read` (không watch được vì widget chưa hoàn tất build).
- **Trong `WidgetsBinding.instance.addPostFrameCallback`**: dùng `context.read` (gọi sau khi build xong).

### 3.3 Vì sao không watch trong `initState()`?

`initState()` là lần build đầu tiên. State chưa ổn định; watch sẽ khiến Flutter cảnh báo. Đây là lý do tốt nhất: chia **chức năng** rõ ràng:

- `initState()` → cài đặt controller, gọi load lần đầu.
- `build()` → render UI phụ thuộc state.

---

## 4. Firebase / MongoDB lưu dữ liệu thế nào?

> **Lưu ý quan trọng**: Đề bài gốc yêu cầu dùng **Firebase Firestore**. Tuy nhiên, đồ án này triển khai **MongoDB Atlas** làm backend (qua Node.js + Express). Lý do:
>
> - Lab hướng đến việc học **REST API**, giúp sinh viên hiểu rõ luồng HTTP, JWT, server thật — không bị "ma thuật hoá" bởi SDK của Firebase.
> - Có thể chuyển sang Firestore sau nếu yêu cầu — chỉ cần thay `services/api_client.dart` + `services/database_service.dart` mà không ảnh hưởng UI.

### 4.1 Backend Node.js + MongoDB Atlas

```
[Flutter app]                                          [MongoDB Atlas]
       │ HTTP request (JSON + Authorization header)         │
       ▼                                                    │
[Express.js server]                                         │
  ├─ routes/authRoutes.js  → POST /api/auth/register        │
  │                         POST /api/auth/login             │
  ├─ routes/productRoutes.js → CRUD /api/products          │
  ├─ routes/orderRoutes.js   → /api/orders                   │
  │                         GET /api/orders/revenue          │
  └─ middleware/auth.js     → verify JWT                    │
       │ mongoose model (User, Product, Order)               │
       ▼                                                    │
[MongoDB collection users / products / orders]    ─────────►
```

### 4.2 Schema cơ bản

#### users
```js
{
  _id: ObjectId,
  fullName: String,
  email: String (unique),
  password: String (bcrypt hashed)
}
```

#### products
```js
{
  _id: ObjectId,
  name: String,
  description: String,
  price: Number,
  imageUrl: String,
  category: String
}
```

#### orders
```js
{
  _id: ObjectId,
  userId: ObjectId (ref User),
  items: [
    { productId, name, price, quantity }
  ],
  totalPrice: Number,
  createdAt: Date (default: now)
}
```

### 4.3 REST endpoint

| Method | Endpoint | Auth |
|---|---|---|
| POST | `/api/auth/register` | ❌ |
| POST | `/api/auth/login` | ❌ |
| GET | `/api/products?sortType=...` | ✅ JWT |
| POST | `/api/products` | ✅ |
| GET | `/api/products/:id` | ✅ |
| PUT | `/api/products/:id` | ✅ |
| DELETE | `/api/products/:id` | ✅ |
| POST | `/api/orders` | ✅ |
| GET | `/api/orders` | ✅ |
| GET | `/api/orders/revenue` | ✅ |

> ✅ = cần `Authorization: Bearer <token>` trong header.

### 4.4 Request/Response mẫu

**Request (Login):**
```
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "secret123"
}
```

**Response:**
```json
{
  "user": { "id": "...", "fullName": "...", "email": "..." },
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

**Request (Create Product):**
```
POST /api/products
Authorization: Bearer <token>
Content-Type: application/json

{
  "name": "Laptop Gaming",
  "description": "...",
  "price": 20000000,
  "imageUrl": "https://...",
  "category": "Laptop"
}
```

Xem chi tiết từng endpoint tại `backend/docs/API.md`.

---

## 5. GoRouter — quản lý navigation

### 5.1 Vì sao dùng GoRouter thay vì Navigator mặc định?

- **URL-based routing**: mỗi màn hình có 1 path (/login, /, /product/edit).
- **Redirect tự động**: chuyển hướng dựa trên state (auth).
- **Deep linking** (chưa dùng nhưng có sẵn).
- **Dễ refactor**: routes tập trung 1 file.

### 5.2 Cấu hình trong ShopEase

```dart
final GoRouter router = GoRouter(
  initialLocation: '/',
  refreshListenable: authRefreshNotifier,
  redirect: (context, state) async {
    final token = await StorageService.getToken();
    final isLoggedIn = token != null && token.isNotEmpty;
    final isGoingToAuth = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';
    if (!isLoggedIn && !isGoingToAuth) return '/login';
    if (isLoggedIn && isGoingToAuth) return '/';
    return null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, __) => LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => RegisterScreen()),
    GoRoute(path: '/', builder: (_, __) => HomeShell()),
    GoRoute(path: '/product/detail', builder: (_, s) =>
      ProductDetailScreen(product: s.extra)),
    GoRoute(path: '/product/add', builder: (_, __) => AddProductScreen()),
    GoRoute(path: '/product/edit', builder: (_, s) =>
      EditProductScreen(product: s.extra as dynamic)),
  ],
);
```

### 5.3 `refreshListenable` và `auth_bridge.dart`

`lib/routes/auth_bridge.dart`:

```dart
final ValueNotifier<int> authRefreshNotifier = ValueNotifier<int>(0);
```

Đây là **ValueNotifier số nguyên** — không cần state thật, chỉ cần "phát tín hiệu".

Trong `AuthProvider`:

```dart
void login() async {
  // ... saveToken, saveUser, ...
  notifyListeners();
  authRefreshNotifier.value++; // ← phát tín hiệu cho GoRouter
}
```

→ GoRouter thấy `authRefreshNotifier` đổi → gọi lại `redirect()` → tự điều hướng.

### 5.4 `state.extra` — truyền dữ liệu qua route

```dart
context.push('/product/detail', extra: product);
// ...
GoRoute(path: '/product/detail', builder: (_, s) =>
  ProductDetailScreen(product: s.extra));
```

→ Truyền `ProductModel` (hoặc bất kỳ object nào) qua route mà không cần lưu DB / global.

---

## 6. JWT — xác thực người dùng

### 6.1 JWT là gì?

JSON Web Token — chuỗi có 3 phần (`header.payload.signature`), ký bằng secret. Server verify được mà không cần lưu session.

### 6.2 Trong ShopEase

```
[Login] → Server trả { user, token }
              │
              ▼ StorageService.saveToken(token)
[SharedPreferences: 'auth_token' = "eyJh..."]

[Mỗi API call sau]
  ApiClient → header: Authorization: Bearer eyJh...

[Server] middleware/auth.js → verify token → req.user = decoded user
```

### 6.3 Tự động gắn token trong ApiClient

```dart
// lib/services/api_client.dart
final token = await StorageService.getToken();
if (token != null) {
  headers['Authorization'] = 'Bearer $token';
}
```

→ Mọi request sau khi login đều mang token; chỉ login / register là public.

---

## 7. SharedPreferences — lưu local

`lib/services/storage_service.dart` cung cấp các hàm `get / set / remove` cho 3 keys:

| Key | Mục đích |
|---|---|
| `auth_token` | JWT token |
| `current_user` | Thông tin user (JSON encoded) |
| `remember_me_email` | Email Remember Me |

### 7.1 Tại sao dùng `SharedPreferences`?

- Đơn giản, không cần DB.
- Đồng bộ giữa các lần mở app.
- Phù hợp cho data nhỏ (token, cờ Remember Me).

### 7.2 Khi nào KHÔNG nên dùng?

- Lưu cart (nên lưu DB để đồng bộ nhiều thiết bị).
- Lưu danh sách dài (nên dùng SQLite / Hive).

---

## 8. Mapping luồng UI ↔ Provider ↔ Service ↔ API

Một user action "Add to cart" đi qua 5 lớp:

| Lớp | File | Vai trò |
|---|---|---|
| UI onTap | `widgets/product_card.dart` | Nhận tap. |
| Screen onAddToCart callback | `screens/product/product_list_screen.dart` | Điều phối. |
| Provider | `providers/cart_provider.dart` | `addToCart` + `notifyListeners`. |
| (Không qua service vì cart là local) | — | — |
| UI rebuild | HomeShell Badge, CartScreen items | Hiển thị data mới. |

Một user action "Add product" đi qua 5 lớp:

| Lớp | File | Vai trò |
|---|---|---|
| UI form submit | `screens/product/add_product_screen.dart` | Validate + gọi provider. |
| Provider | `providers/product_provider.dart` | `addProduct` (gọi service + load lại). |
| Service | `services/database_service.dart` | Build payload, gọi ApiClient. |
| API Client | `services/api_client.dart` | Gắn token, gửi HTTP. |
| Backend | `backend/src/controllers/productController.js` | Validate, lưu MongoDB. |

---

## 9. Khi nào dùng `context.read`, `watch`, `Consumer`?

Tóm tắt nhanh:

```
┌──────────────────────────────────────────────────────────────┐
│   Trong build()?  → watch hoặc Consumer                      │
│   Cả widget rebuild OK?  → context.watch                     │
│   Chỉ 1 phần cần rebuild?  → Consumer                        │
│                                                              │
│   Trong callback (onTap, ...)?  → context.read                │
│   Trong initState/dispose/addPostFrameCallback?  → context.read │
└──────────────────────────────────────────────────────────────┘
```

---

## 10. Mở rộng có thể học thêm

1. **BLoC** thay cho Provider (pattern nâng cao hơn).
2. **Riverpod** — phiên bản "tốt hơn" của Provider (compile-safe, ít boilerplate).
3. **Hive / Isar** — local DB thay SharedPreferences.
4. **WebSocket / Firebase Realtime** — cập nhật realtime không cần pull.
5. **Clean Architecture** — tách Domain / Data / Presentation rõ ràng hơn nữa.

---

## 11. Checklist trước khi nộp bài

- [ ] `flutter analyze` không có lỗi.
- [ ] Backend chạy được ở `PORT 3000` và kết nối MongoDB Atlas.
- [ ] Đăng ký / Đăng nhập / Remember Me hoạt động.
- [ ] CRUD sản phẩm (Add / Edit / Delete).
- [ ] Search realtime + sort theo giá.
- [ ] Giỏ hàng: add / tăng / giảm / xoá / checkout.
- [ ] Doanh thu: hiển thị + filter All/Day/Month/Year.
- [ ] Comment trong code **bằng tiếng Việt**, giải thích logic.
- [ ] Tên biến / hàm / class **bằng tiếng Anh**.
- [ ] Tài liệu `docs/` đầy đủ 7 file.
