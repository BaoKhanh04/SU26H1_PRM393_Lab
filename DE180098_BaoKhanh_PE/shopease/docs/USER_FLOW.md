# USER_FLOW — Đăng ký / Đăng nhập / Đăng xuất / Remember Me

Tài liệu này mô tả chi tiết 4 luồng liên quan đến người dùng:

1. **Register** (đăng ký)
2. **Login** (đăng nhập)
3. **Remember Me** (ghi nhớ đăng nhập)
4. **Logout** (đăng xuất)

---

## 1. Register (Đăng ký)

### 1.1 Sơ đồ luồng

```
[RegisterScreen]                        [AuthProvider]                  [Backend]
  └─ _handleRegister()                  ├─ register()                   POST /api/auth/register
       │ (validate form)                 │   ├─ trim fullName/email    ──────────────►  { user, token }
       └───────────────────────────────►│   ├─ AuthService.register()
                                         │   ├─ save token + user ───► StorageService
                                         │   └─ notify + router.refresh()
  ◀── context.go('/') ─────────────────────────────────────────────────────
```

### 1.2 Form nhập

| Field            | Validate                                            |
|------------------|------------------------------------------------------|
| `fullName`       | Không rỗng, tối thiểu 2 ký tự                      |
| `email`          | Regex email (vd `^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$`) |
| `password`       | Không rỗng, tối thiểu 6 ký tự                       |
| `confirmPassword` | Phải giống `password`                               |

### 1.3 Code liên quan

- **UI**: `lib/screens/auth/register_screen.dart`
  - `_handleRegister()`: gọi validate + `AuthProvider.register()`.
- **Provider**: `lib/providers/auth_provider.dart`
  - `register({fullName, email, password})` → trả về `bool`.
- **Service**: `lib/services/auth_service.dart` → `register(...)`.
- **API Client**: `lib/services/api_client.dart` → `post('/api/auth/register', body)`.
- **Backend**: `backend/src/controllers/authController.js` → `registerUser` (hash password bằng bcrypt, trả về `{ user, token }`).

### 1.4 Sau khi đăng ký thành công

1. Lưu `token` vào `SharedPreferences` (`StorageService.saveToken`).
2. Lưu thông tin `user` vào `SharedPreferences` (`StorageService.saveUser`).
3. `notifyListeners()` → UI rebuild.
4. `AppRoutes.router.refresh()` → `redirect()` chạy lại → thấy đã có token → chuyển về `/`.

---

## 2. Login (Đăng nhập)

### 2.1 Sơ đồ luồng

```
[LoginScreen]                          [AuthProvider]                 [Backend]
  └─ _handleLogin()                    ├─ login()                     POST /api/auth/login
       │ (validate)                     │   └─ AuthService.login()    ──────────► { user, token }
       ├─ AuthProvider.login()  ──────►│   ├─ save token + user ──► StorageService
       ├─ nếu Remember Me ───────►     │   ├─ saveRememberedEmail()
       │                               │   ├─ notify + router.refresh()
       └─ context.go('/')
```

### 2.2 Form nhập

| Field      | Validate                              |
|------------|----------------------------------------|
| `email`    | Không rỗng + regex email               |
| `password` | Không rỗng                             |
| `rememberMe` | Bool — checkbox "Ghi nhớ đăng nhập" |

### 2.3 Code liên quan

- **UI**: `lib/screens/auth/login_screen.dart`
  - `_handleLogin()`.
- **Provider**: `lib/providers/auth_provider.dart` → `login({email, password, rememberMe})`.
- **Service**: `lib/services/auth_service.dart` → `login(...)`.
- **Backend**: `backend/src/controllers/authController.js` → `loginUser` (so sánh bcrypt, ký JWT, trả về).

### 2.4 Sau khi login thành công

1. Lưu `token` và `user` vào `StorageService`.
2. Nếu `rememberMe == true` → lưu email vào `remember_me_email`.
3. `AppRoutes.router.refresh()` → chuyển về `/`.

### 2.5 Xử lý lỗi

| Tình huống | UI hiển thị |
|---|---|
| Sai email/password | `AppSnackBar.error("Sai email hoặc mật khẩu")` |
| Mất mạng | `AppSnackBar.error("Lỗi kết nối máy chủ")` |
| Lỗi validate | Form hiển thị lỗi ngay dưới ô input |

---

## 3. Remember Me (Ghi nhớ đăng nhập)

### 3.1 Sơ đồ luồng

```
[LoginScreen]               [StorageService]
  └─ Check "Remember Me"
        └─ login() ──► saveRememberedEmail(email)
                          └─ SharedPreferences.setString('remember_me_email', email)

[Mở app lần sau]
[LoginScreen.initState()] ──► loadRememberedEmail() ──► SharedPreferences.getString(...)
                                       └─ set email field + tích checkbox
```

### 3.2 Code liên quan

- **Service**: `lib/services/storage_service.dart`
  - `saveRememberedEmail(String email)`.
  - `getRememberedEmail()` → trả `String?`.
- **Provider**: `lib/providers/auth_provider.dart`
  - `loadRememberedEmail()` → gọi `StorageService.getRememberedEmail()`.
  - `saveRememberedEmail(...)` → gọi `StorageService.saveRememberedEmail(...)`.
- **UI**: `lib/screens/auth/login_screen.dart`
  - Trong `initState()`, sau frame đầu tiên → gọi `loadRememberedEmail()`.
  - Nếu có → set `_emailController.text` + `_rememberMe = true`.

### 3.3 Lưu ý

- **Remember Me chỉ lưu email**, không lưu password và không tự động login.
- User vẫn phải nhập password mỗi lần mở app. Đây là quyết định UX an toàn (không lưu mật khẩu plaintext).

---

## 4. Logout (Đăng xuất)

### 4.1 Sơ đồ luồng

```
[HomeShell > Profile Dialog]           [AuthProvider]
  └─ "Đăng xuất" ──► _showLogoutDialog()
       └─ Confirm ──► AuthProvider.logout()
                        ├─ StorageService.removeToken()      [xóa token]
                        ├─ StorageService.removeUser()        [xóa user]
                        ├─ _token / _user = null
                        ├─ notifyListeners()
                        └─ authRefreshNotifier.notify()      [GoRouter lắng nghe]
  ◀── router.redirect() ──► /login ──────────────────────────
```

### 4.2 Code liên quan

- **UI**: `lib/screens/home_shell.dart`
  - `_showLogoutDialog()`: AlertDialog xác nhận.
  - Sau confirm → `await AuthProvider.logout()`.
  - `context.go('/login')` để chắc chắn (redirect cũng sẽ tự điều hướng).
- **Provider**: `lib/providers/auth_provider.dart`
  - `logout()`: xóa token + user trong Storage + reset state.
  - Notify qua `authRefreshNotifier` → `GoRouter` tự refresh.

### 4.3 Sau khi logout

- App chuyển về `/login`.
- Token bị xoá → `ApiClient` không gắn `Authorization` nữa → các API bị reject (đảm bảo không truy cập được tài nguyên protected).

---

## 5. Bảo vệ route (Redirect Logic)

Trong `lib/routes/app_routes.dart`:

```dart
redirect: (context, state) async {
  final token = await StorageService.getToken();
  final isLoggedIn = token != null && token.isNotEmpty;
  final isGoingToAuth = state.matchedLocation == login ||
      state.matchedLocation == register;

  if (!isLoggedIn && !isGoingToAuth) return login;   // Chưa login → /login
  if (isLoggedIn && isGoingToAuth) return home;       // Đã login → /
  return null;
}
```

Kết hợp với `refreshListenable: authRefreshNotifier` → mỗi lần `AuthProvider` thay đổi (login/logout), GoRouter tự chạy lại `redirect()` → điều hướng tự động.

---

## 6. Tóm tắt các hàm quan trọng

| Hàm | File | Mô tả |
|---|---|---|
| `AuthProvider.register()` | `lib/providers/auth_provider.dart` | Gọi API, lưu storage, notify. |
| `AuthProvider.login()` | `lib/providers/auth_provider.dart` | Gọi API, lưu storage + Remember Me, notify. |
| `AuthProvider.logout()` | `lib/providers/auth_provider.dart` | Xoá storage, reset state, notify. |
| `AuthProvider.loadRememberedEmail()` | `lib/providers/auth_provider.dart` | Đọc email đã lưu để autofill. |
| `AuthProvider.attachToRouter()` | `lib/providers/auth_provider.dart` | Lắng nghe state để trigger `router.refresh()`. |
| `StorageService.saveToken / getToken / removeToken` | `lib/services/storage_service.dart` | Lưu / đọc / xoá JWT. |
| `StorageService.saveUser / getUser / removeUser` | `lib/services/storage_service.dart` | Lưu / đọc / xoá thông tin user. |
| `StorageService.saveRememberedEmail / getRememberedEmail` | `lib/services/storage_service.dart` | Remember Me. |
