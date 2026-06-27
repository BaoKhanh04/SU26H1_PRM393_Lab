# LUỒNG XÁC THỰC (AUTHENTICATION FLOW)

> Tài liệu mô tả chi tiết toàn bộ luồng xác thực: đăng ký, đăng nhập, quản lý session, đăng xuất.

---

## 1. TỔNG QUAN KIẾN TRÚC

### 1.1 Các file tham gia

| File | Vai trò |
|---|---|
| `lib/main.dart` | Entry point — khởi tạo app |
| `lib/services/auth_service.dart` | Singleton — quản lý toàn bộ auth logic |
| `lib/database/database_service.dart` | Singleton — lưu trữ user vào SQLite |
| `lib/screens/auth_wrapper.dart` | StatefulWidget — router theo auth state |
| `lib/screens/login_screen.dart` | Giao diện đăng nhập / đăng ký |
| `lib/models/user_model.dart` | Data model cho user |

### 1.2 Lớp lưu trữ dữ liệu

| Tầng | Công nghệ | Mục đích |
|---|---|---|
| **Session** | `SharedPreferences` | Lưu `isLoggedIn` (bool), `userId` (String) |
| **Database** | `SQLite` (bảng `users`) | Lưu thông tin tài khoản |
| **In-memory** | `AuthService._currentUser` | Cache user hiện tại (không persist) |

### 1.3 Mô hình Singleton

```dart
class AuthService {
  AuthService._();              // Private constructor
  static final AuthService instance = AuthService._();  // Singleton
  UserModel? _currentUser;       // In-memory cache
  // ...
}
```

---

## 2. SƠ ĐỒ LUỒNG TỔNG THỂ

```
App Launch (main.dart)
│
├─ _requestLocationPermission()       [non-blocking]
│     └─ LocationService.instance.requestPermissionProactively()
│
└─ runApp(MyApp())
      │
      └─ MyApp.build() → AuthWrapper
            │
            ├─ initState()
            │     └─ _checkStatus()
            │           └─ AuthService.checkLoginStatus()
            │                 ├─ SharedPreferences: isLoggedIn, userId
            │                 └─ [nếu true] DatabaseService.getUserById(userId)
            │
            ├─ _loading = true, _isLoggedIn = ?
            │     └─ Gradient loading screen + CircularProgressIndicator
            │
            ├─ _isLoggedIn = false
            │     └─ LoginScreen(onLoginSuccess: _onLoginSuccess)
            │
            └─ _isLoggedIn = true
                  └─ HomeScreen(onLogout: _onLogout)
```

---

## 3. CHI TIẾT TỪNG HÀM

---

### 3.1 `main.dart`

#### `main()`
```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Yêu cầu quyền vị trí sớm (non-blocking)
  _requestLocationPermission();
  runApp(const MyApp());
}
```

**Luồng:**
1. Khởi tạo Flutter binding
2. Gọi `_requestLocationPermission()` để xin quyền GPS trước khi cần
3. Chạy app với `MyApp`

#### `_requestLocationPermission()`
```dart
Future<void> _requestLocationPermission() async {
  try {
    await LocationService.instance.requestPermissionProactively();
  } catch (_) {
    // Best-effort — không chặn app nếu lỗi
  }
}
```

> **Mục đích:** Xin quyền vị trí ngay khi app khởi động, trước khi màn hình Home hiển thị. Dùng `try-catch` để không ảnh hưởng nếu user từ chối.

---

### 3.2 `lib/screens/auth_wrapper.dart`

`AuthWrapper` là **navigation router** — quyết định hiển thị `LoginScreen` hay `HomeScreen` dựa trên auth state.

#### State
```dart
bool _loading = true;      // Đang kiểm tra login status
bool _isLoggedIn = false;  // Kết quả kiểm tra
```

#### `_checkStatus()`
```dart
Future<void> _checkStatus() async {
  final isLoggedIn = await AuthService.instance.checkLoginStatus();
  if (mounted) {
    setState(() {
      _loading = false;
      _isLoggedIn = isLoggedIn;
    });
  }
}
```

**Luồng:**
1. Gọi `AuthService.checkLoginStatus()` — đọc `SharedPreferences`
2. Nếu `isLoggedIn == true` → gọi thêm `DatabaseService.getUserById()` để validate user vẫn tồn tại trong DB
3. Cập nhật state → rebuild UI

#### Navigation logic
```
_loading = true           → Gradient loading screen
_loading = false, chưa login → LoginScreen
_loading = false, đã login   → HomeScreen
```

---

### 3.3 `lib/services/auth_service.dart`

#### `checkLoginStatus()`
```dart
Future<bool> checkLoginStatus() async {
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
  if (!isLoggedIn) return false;

  final userId = prefs.getString('userId');
  if (userId == null) return false;

  // Validate user vẫn tồn tại trong SQLite
  final user = await DatabaseService.instance.getUserById(userId);
  return user != null;
}
```

**Luồng:**
1. Đọc `SharedPreferences.isLoggedIn` → nếu `false` → return `false`
2. Đọc `SharedPreferences.userId`
3. Query SQLite: `getUserById(userId)` → nếu user bị xóa khỏi DB → return `false`
4. Set `AuthService._currentUser = user` (in-memory cache)
5. Return `true`

---

#### `login(usernameOrEmail, password)`
```dart
Future<bool> login(String usernameOrEmail, String password) async {
  // 1. Tìm user trong DB theo username hoặc email
  final result = await DatabaseService.instance
      .getUserByUsernameOrEmail(usernameOrEmail);

  if (result == null) return false;

  // 2. So sánh password dạng plain text (demo app)
  if (result['password'] != password) return false;

  // 3. Lưu session vào SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isLoggedIn', true);
  await prefs.setString('userId', result['id']);

  // 4. Cache user vào in-memory
  _currentUser = UserModel.fromMap(result);

  return true;
}
```

**SharedPreferences keys:**
```dart
'isLoggedIn'  → bool
'userId'      → String (VD: "user_1712345678900")
```

> ⚠️ **Bảo mật:** Password được lưu dạng **plain text** trong SQLite — chỉ phù hợp cho demo app.

---

#### `register(username, email, password, [avatar])`
```dart
Future<AuthResult> register(
  String username,
  String email,
  String password, {
  String? avatar,
}) async {
  // 1. Kiểm tra username đã tồn tại chưa
  final existingUsername = await DatabaseService.instance.getUserByUsername(username);
  if (existingUsername != null) {
    return AuthResult(success: false, message: 'Username đã tồn tại');
  }

  // 2. Kiểm tra email đã tồn tại chưa
  final existingEmail = await DatabaseService.instance.getUserByEmail(email);
  if (existingEmail != null) {
    return AuthResult(success: false, message: 'Email đã tồn tại');
  }

  // 3. Tạo user mới
  final userId = 'user_${DateTime.now().millisecondsSinceEpoch}';
  final user = UserModel(
    id: userId,
    username: username,
    email: email,
    avatar: avatar ?? 'default',
    createdAt: DateTime.now(),
  );

  // 4. Insert vào SQLite
  await DatabaseService.instance.insertUser(user, password);

  // 5. Lưu session
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isLoggedIn', true);
  await prefs.setString('userId', userId);

  // 6. Cache
  _currentUser = user;

  return AuthResult(success: true, message: 'Đăng ký thành công');
}
```

**Luồng đăng ký:**
```
User nhập thông tin
  ├─ getUserByUsername(username) → kiểm tra trùng
  ├─ getUserByEmail(email)      → kiểm tra trùng
  ├─ Tạo userId: "user_{timestamp}"
  ├─ insertUser(user, password)  → SQLite INSERT
  ├─ SharedPreferences: setBool(isLoggedIn=true) + setString(userId)
  └─ _currentUser = user
```

---

#### `logout()`
```dart
Future<void> logout() async {
  // 1. Xóa cache in-memory
  _currentUser = null;

  // 2. Xóa session SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isLoggedIn', false);
  await prefs.remove('userId');
}
```

**Tác dụng:** Xóa session nhưng **KHÔNG xóa** dữ liệu user trong SQLite. User vẫn có thể đăng nhập lại bằng cùng tài khoản.

---

### 3.4 `lib/database/database_service.dart`

#### Bảng `users` (SQLite Schema)
```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password TEXT NOT NULL,
  avatar TEXT NOT NULL,
  createdAt TEXT NOT NULL,
  focusTime INTEGER NOT NULL DEFAULT 0
)
```

#### Các hàm tương tác

| Hàm | Tham số | Mô tả |
|---|---|---|
| `insertUser(user, password)` | `UserModel`, `String` | Tạo user mới |
| `getUserById(id)` | `String` | Lấy user theo ID (KHÔNG trả password) |
| `getUserByUsername(username)` | `String` | Tìm theo username (trả cả password) |
| `getUserByEmail(email)` | `String` | Tìm theo email (trả cả password) |
| `getUserByUsernameOrEmail(input)` | `String` | Tìm theo username HOẶC email (trả cả password) |
| `updateUserAvatar(userId, avatar)` | `String`, `String` | Cập nhật avatar |
| `updateUserPassword(userId, newPassword)` | `String`, `String` | Đổi password |
| `verifyPassword(userId, password)` | `String`, `String` | Kiểm tra password |

#### `getUserById(id)` — không trả password về UI
```dart
Future<UserModel?> getUserById(String id) async {
  final db = await database;
  final maps = await db.query(
    'users',
    columns: ['id', 'username', 'email', 'avatar', 'createdAt', 'focusTime'],
    where: 'id = ?',
    whereArgs: [id],
  );
  if (maps.isEmpty) return null;
  return UserModel.fromMap(maps.first);
}
```

> **Lưu ý:** Khi trả về cho UI, KHÔNG include `password` trong kết quả query.

#### `insertUser(user, password)` — web fallback
```dart
Future<int> insertUser(UserModel user, String password) async {
  // Web: kiểm tra duplicate trong in-memory trước
  // Mobile: INSERT trực tiếp vào SQLite
}
```

---

## 4. LUỒNG ĐĂNG NHẬP CHI TIẾT

```
┌─────────────────────────────────────────────────────────┐
│ Bước 1: User nhấn nút ĐĂNG NHẬP                        │
│   LoginScreen._login()                                   │
│   ├─ Gọi: AuthService.login(username, password)        │
│   └─ Chờ kết quả Future<bool>                          │
│                                                          │
│ Bước 2: AuthService.login()                            │
│   ├─ DatabaseService.getUserByUsernameOrEmail(input)     │
│   │     └─ SELECT * FROM users                          │
│   │           WHERE LOWER(username) = LOWER(?)          │
│   │           OR LOWER(email) = LOWER(?)                │
│   │     └─ Trả về: Map<String, dynamic> (có password)   │
│   │                                                       │
│   ├─ So sánh: result['password'] == password             │
│   │     ├─ Sai → return false                          │
│   │     └─ Đúng → tiếp tục                            │
│   │                                                       │
│   ├─ SharedPreferences:                                │
│   │     setBool('isLoggedIn', true)                    │
│   │     setString('userId', userId)                    │
│   │                                                       │
│   └─ _currentUser = UserModel.fromMap(result)          │
│                                                          │
│ Bước 3: Quay lại LoginScreen                           │
│   ├─ login() trả về true                              │
│   ├─ Navigator.pop()                                   │
│   └─ Gọi onLoginSuccess()                             │
│                                                          │
│ Bước 4: AuthWrapper nhận callback                      │
│   ├─ _onLoginSuccess()                                │
│   │     └─ setState(() { _isLoggedIn = true })        │
│   └─ AuthWrapper rebuild → HomeScreen                  │
└─────────────────────────────────────────────────────────┘
```

---

## 5. LUỒNG ĐĂNG KÝ CHI TIẾT

```
┌─────────────────────────────────────────────────────────┐
│ Bước 1: User nhấn nút ĐĂNG KÝ                          │
│   LoginScreen._register()                               │
│   ├─ Validate: các trường không rỗng                  │
│   └─ AuthService.register(username, email, password)   │
│                                                          │
│ Bước 2: AuthService.register()                         │
│   ├─ DatabaseService.getUserByUsername(username)        │
│   │     └─ Kiểm tra username đã tồn tại?              │
│   │                                                       │
│   ├─ DatabaseService.getUserByEmail(email)             │
│   │     └─ Kiểm tra email đã tồn tại?                  │
│   │                                                       │
│   ├─ Tạo userId: "user_{DateTime.now().milliseconds}" │
│   ├─ UserModel(                                        │
│   │     id: userId,                                    │
│   │     username, email,                               │
│   │     avatar: 'default',                             │
│   │     createdAt: DateTime.now()                     │
│   │   )                                                 │
│   │                                                       │
│   ├─ DatabaseService.insertUser(user, password)        │
│   │     └─ SQLite INSERT INTO users (...)              │
│   │                                                       │
│   ├─ SharedPreferences: setBool(isLoggedIn=true)       │
│   └─ SharedPreferences: setString(userId, userId)      │
│                                                          │
│ Bước 3: AuthWrapper                                    │
│   ├─ AuthResult.success = true                         │
│   ├─ setState(() { _isLoggedIn = true })              │
│   └─ Navigate → HomeScreen                            │
└─────────────────────────────────────────────────────────┘
```

---

## 6. LUỒNG ĐĂNG XUẤT CHI TIẾT

```
┌─────────────────────────────────────────────────────────┐
│ Bước 1: User nhấn nút ĐĂNG XUẤT                        │
│   HomeScreen → Drawer → Nút Logout                      │
│   └─ Gọi: widget.onLogout()                           │
│                                                          │
│ Bước 2: AuthWrapper._onLogout()                        │
│   ├─ AuthService.logout()                              │
│   │     ├─ _currentUser = null                        │
│   │     └─ SharedPreferences:                         │
│   │           setBool('isLoggedIn', false)             │
│   │           remove('userId')                        │
│   │                                                       │
│   └─ setState(() { _isLoggedIn = false })             │
│                                                          │
│ Bước 3: HomeScreen._onLogout()                          │
│   └─ Xóa session data:                                │
│         _sessionLocation = null                        │
│         _sessionWeather = null                         │
│         _sessionAdvice = null                          │
│         _tasks = []                                    │
│                                                          │
│ Bước 4: AuthWrapper rebuild                            │
│   └─ _isLoggedIn = false → LoginScreen                │
└─────────────────────────────────────────────────────────┘
```

---

## 7. MÔ HÌNH DỮ LIỆU USER

### `lib/models/user_model.dart`

```dart
class UserModel {
  final String id;       // VD: "user_1712345678900"
  final String username;  // VD: "baokhanh"
  final String email;    // VD: "baokhanh@gmail.com"
  final String avatar;   // VD: "default", "avatar_1", "avatar_2"
  final DateTime createdAt;  // Ngày tạo tài khoản
  // focusTime KHÔNG lưu trong UserModel — đọc từ SQLite riêng
}
```

### `fromMap()` — parse từ SQLite row
```dart
factory UserModel.fromMap(Map<String, dynamic> map) {
  return UserModel(
    id: map['id'],
    username: map['username'],
    email: map['email'],
    avatar: map['avatar'],
    createdAt: DateTime.parse(map['createdAt']),
  );
}
```

### `toMap()` — serialize để insert/update
```dart
Map<String, dynamic> toMap() {
  return {
    'id': id,
    'username': username,
    'email': email,
    'avatar': avatar,
    'createdAt': createdAt.toIso8601String(),
  };
}
```

---

## 8. BẢNG TÓM TẮT CÁC HÀM

| Hàm | File | Kiểu | Mô tả |
|---|---|---|---|
| `main()` | `main.dart` | `Future<void>` | Entry point |
| `_requestLocationPermission()` | `main.dart` | `Future<void>` | Xin quyền GPS sớm |
| `checkLoginStatus()` | `auth_service.dart` | `Future<bool>` | Kiểm tra session + validate DB |
| `login()` | `auth_service.dart` | `Future<bool>` | Đăng nhập |
| `register()` | `auth_service.dart` | `Future<AuthResult>` | Đăng ký |
| `logout()` | `auth_service.dart` | `Future<void>` | Đăng xuất |
| `insertUser()` | `database_service.dart` | `Future<int>` | Tạo user mới |
| `getUserById()` | `database_service.dart` | `Future<UserModel?>` | Lấy user (không password) |
| `getUserByUsernameOrEmail()` | `database_service.dart` | `Future<Map?>` | Tìm user (có password) |
| `getUserByUsername()` | `database_service.dart` | `Future<Map?>` | Kiểm tra username trùng |
| `getUserByEmail()` | `database_service.dart` | `Future<Map?>` | Kiểm tra email trùng |
| `_checkStatus()` | `auth_wrapper.dart` | `Future<void>` | Kiểm tra auth state |
| `_onLoginSuccess()` | `auth_wrapper.dart` | `void` | Callback sau login |
| `_onLogout()` | `auth_wrapper.dart` | `void` | Callback sau logout |
