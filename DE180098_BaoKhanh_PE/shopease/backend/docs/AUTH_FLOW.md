# Backend - Luồng Authentication (Đăng ký / Đăng nhập)

> File này giải thích chi tiết luồng xử lý **đăng ký** và **đăng nhập** trong backend.

---

## 1. Tổng quan

Backend xác thực bằng **JWT (JSON Web Token)**. Quy trình:

```
Đăng ký/Đăng nhập
   ↓
Verify password (bcrypt)
   ↓
Tạo JWT (jwt.sign)
   ↓
Trả về cho client
   ↓
Client lưu JWT trong SharedPreferences
   ↓
Mỗi request protected gửi kèm JWT trong header
   ↓
Middleware auth.js verify → req.user = User
   ↓
Controller xử lý logic
```

---

## 2. Đăng ký (Register)

### 2.1. Sơ đồ luồng

```
Client                  authRoutes          authController         Mongoose          MongoDB
  │                         │                     │                    │               │
  │ POST /api/auth/register │                     │                    │               │
  ├────────────────────────→│                     │                    │               │
  │   {fullName,email,pwd}  │                     │                    │               │
  │                         │ register()          │                    │               │
  │                         ├────────────────────→│                    │               │
  │                         │                     │ validate input     │               │
  │                         │                     │ User.findOne(...)  │               │
  │                         │                     ├───────────────────→│               │
  │                         │                     │                    │ Query email   │
  │                         │                     │←───────────────────┤               │
  │                         │                     │                    │               │
  │                         │                     │ if (exists) → 400 "Email đã tồn tại"│
  │                         │                     │                    │               │
  │                         │                     │ bcrypt.hash(pwd)   │               │
  │                         │                     │ User.create(...)   │               │
  │                         │                     ├───────────────────→│               │
  │                         │                     │                    │ Insert document
  │                         │                     │←───────────────────┤               │
  │                         │                     │                    │               │
  │                         │                     │ jwt.sign({ id })   │               │
  │                         │←────────────────────┤                    │               │
  │ 201 + token + user     │                     │                    │               │
  │←────────────────────────┤                     │                    │               │
```

### 2.2. Code chi tiết

Trong `controllers/authController.js`:

```js
const register = async (req, res, next) => {
  try {
    // 1. Lấy input từ body
    const { fullName, email, password } = req.body;

    // 2. Validate cơ bản
    if (!fullName || !email || !password) {
      const err = new Error('Vui lòng điền đầy đủ thông tin.');
      err.statusCode = 400;
      throw err;
    }

    // 3. Kiểm tra email đã tồn tại chưa
    const existingUser = await User.findOne({ email });
    if (existingUser) {
      const err = new Error('Email này đã được đăng ký.');
      err.statusCode = 400;
      throw err;
    }

    // 4. Hash password bằng bcrypt (10 rounds)
    const hashedPassword = await bcrypt.hash(password, 10);

    // 5. Lưu vào DB
    const newUser = await User.create({
      fullName,
      email,
      password: hashedPassword,
    });

    // 6. Tạo JWT
    const token = generateToken(newUser._id);

    // 7. Trả response
    res.status(201).json({
      success: true,
      message: 'Đăng ký thành công.',
      data: {
        token,
        user: {
          _id: newUser._id,
          fullName: newUser.fullName,
          email: newUser.email,
          createdAt: newUser.createdAt,
        },
      },
    });
  } catch (err) {
    next(err);  // Chuyển cho errorHandler
  }
};
```

### 2.3. Validation Mongoose

Ở `User.js`:
```js
const userSchema = new mongoose.Schema({
  fullName: {
    type: String,
    required: true,
    trim: true,
    minlength: 2,    // ≥ 2 ký tự
  },
  email: {
    type: String,
    required: true,
    unique: true,    // không trùng
    lowercase: true,
    match: [/^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/, 'Email không đúng định dạng'],
  },
  password: {
    type: String,
    required: true,
    minlength: 6,    // ≥ 6 ký tự
    select: false,   // không trả về query thường
  },
}, { timestamps: true });
```

Nếu validation fail, Mongoose ném `ValidationError`. Có thể bắt và trả message rõ ràng.

### 2.4. Tại sao `select: false`?

User Schema có `password: { select: false }` nghĩa là khi `User.findOne(...)` thì password KHÔNG được trả về.

Điều này bảo vệ mật khẩu kẻ cả khi quên không loại bỏ trước khi trả response.

Nhưng trong `login`, ta cần so sánh password → phải query có `+password`:
```js
const user = await User.findOne({ email }).select('+password');
```

---

## 3. Đăng nhập (Login)

### 3.1. Sơ đồ luồng

```
Client                  authRoutes           authController         Mongoose
  │                         │                       │                  │
  │ POST /api/auth/login    │                       │                  │
  ├────────────────────────→│                       │                  │
  │ {email, password}       │                       │                  │
  │                         │ login()               │                  │
  │                         ├──────────────────────→│                  │
  │                         │                       │ User.findOne...  │
  │                         │                       │   .select('+password')
  │                         │                       ├─────────────────→│
  │                         │                       │                  │
  │                         │                       │←─────────────────┤  User object (incl password)
  │                         │                       │                  │
  │                         │                       │ if (!user) → 401 │
  │                         │                       │                  │
  │                         │                       │ bcrypt.compare(input, hash)
  │                         │                       │                  │
  │                         │                       │ if (!match) → 401│
  │                         │                       │                  │
  │                         │                       │ jwt.sign({ id: user._id })
  │                         │←──────────────────────┤                  │
  │ 200 + token + user      │                       │                  │
  │←────────────────────────┤                       │                  │
```

### 3.2. Code chi tiết

```js
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      const err = new Error('Vui lòng nhập email và mật khẩu.');
      err.statusCode = 400;
      throw err;
    }

    // 1. Tìm user theo email, LẤY CẢ password
    const user = await User.findOne({ email }).select('+password');

    if (!user) {
      const err = new Error('Email hoặc mật khẩu không đúng.');
      err.statusCode = 401;
      throw err;
    }

    // 2. So sánh password
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      const err = new Error('Email hoặc mật khẩu không đúng.');
      err.statusCode = 401;
      throw err;
    }

    // 3. Tạo JWT
    const token = generateToken(user._id);

    // 4. Trả response (KHÔNG bao gồm password)
    res.json({
      success: true,
      message: 'Đăng nhập thành công.',
      data: {
        token,
        user: {
          _id: user._id,
          fullName: user.fullName,
          email: user.email,
        },
      },
    });
  } catch (err) {
    next(err);
  }
};
```

### 3.3. Tại sao dùng `bcrypt.compare`?

- bcrypt là thuật toán hash một chiều, KHÔNG THỂ giải mã.
- Mỗi lần hash, nó sinh salt ngẫu nhiên → cùng 1 password có thể cho ra 2 hash khác nhau.
- `bcrypt.compare(plain, hash)` xử lý salt tự động, chỉ trả `true/false`.

Ví dụ:
```js
// Hash 1 lần
const hash1 = await bcrypt.hash('123456', 10);
// → $2a$10$AbC...xyz

const hash2 = await bcrypt.hash('123456', 10);
// → $2a$10$DeF...uvw   (khác hash1 vì salt khác)

// So sánh
await bcrypt.compare('123456', hash1);  // true
await bcrypt.compare('123456', hash2);  // true
await bcrypt.compare('654321', hash1);  // false
```

### 3.4. Vì sao KHÔNG nói rõ "sai email" hay "sai password"?

```js
// CẢ HAI trường hợp đều trả cùng message
"Email hoặc mật khẩu không đúng."
```

**Lý do bảo mật**: Nếu nói rõ "Email không tồn tại" → hacker biết được email nào đã đăng ký trong DB → spam email khác.

---

## 4. JWT (JSON Web Token)

### 4.1. Cấu trúc JWT

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjY3YWJjLi4uIiwiaWF0IjoxNzI4OTAwMDB9.4f5G...sig
```

Gồm 3 phần ngăn cách bởi dấu `.`:

1. **Header**: `{ "alg": "HS256", "typ": "JWT" }` → base64.
2. **Payload**: `{ "id": "67abc...", "iat": 1728900000, "exp": 1729504800 }` → base64.
3. **Signature**: HMACSHA256(base64(header) + "." + base64(payload), JWT_SECRET).

### 4.2. Generate token

```js
const generateToken = (userId) => {
  return jwt.sign(
    { id: userId },                              // payload
    process.env.JWT_SECRET,                       // chữ ký bí mật
    { expiresIn: process.env.JWT_EXPIRES_IN || '7d' }
  );
};
```

### 4.3. Verify token (trong middleware/auth.js)

```js
const decoded = jwt.verify(token, process.env.JWT_SECRET);
// decoded = { id: '67abc...', iat: 1728900000, exp: 1729504800 }
```

Nếu:
- Token sai signature → throw `JsonWebTokenError`.
- Token hết hạn → throw `TokenExpiredError`.
- Token không hợp lệ format → throw error.

Middleware bắt các lỗi này và trả 401.

### 4.4. Lưu token ở đâu?

**Backend**: KHÔNG lưu gì cả - Stateless. Chỉ verify chữ ký.

**Client (Flutter)**: SharedPreferences với key `auth_token`.

```dart
await StorageService.saveToken(token);
```

Mỗi lần gọi API protected, ApiClient tự động thêm:
```dart
'Authorization': 'Bearer $token'
```

---

## 5. Middleware protect (auth.js)

Xem chi tiết trong [`MIDDLEWARE.md`](./MIDDLEWARE.md). Tóm tắt:

```js
const protect = async (req, res, next) => {
  // 1. Lấy token từ header
  const authHeader = req.headers.authorization;
  const token = authHeader?.startsWith('Bearer ')
    ? authHeader.slice(7)
    : null;

  if (!token) {
    return res.status(401).json({ message: 'Vui lòng đăng nhập.' });
  }

  try {
    // 2. Verify token
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // 3. Tìm user
    const user = await User.findById(decoded.id);
    if (!user) {
      return res.status(401).json({ message: 'Token không hợp lệ.' });
    }

    // 4. Gắn user vào req
    req.user = user;

    // 5. Cho qua
    next();
  } catch (err) {
    return res.status(401).json({ message: 'Token không hợp lệ hoặc đã hết hạn.' });
  }
};
```

Sau khi pass middleware, controller có thể dùng `req.user.id` để biết user nào đang gọi.

---

## 6. Token hết hạn thì sao?

Cấu hình `JWT_EXPIRES_IN=7d` → sau 7 ngày token hết hạn.

Khi client gọi API với token hết hạn:
- Middleware `protect` verify → throw TokenExpiredError.
- Trả 401.

**Phía Flutter**: bắt được 401 → gọi `AuthProvider.logout()` → clear token → redirect về `/login`.

---

## 7. Bảo mật

| Biện pháp | Cách thực hiện |
|---|---|
| Hash password | bcrypt với 10 rounds |
| Token có expiration | 7 ngày (cấu hình qua `.env`) |
| Token stateless | Server KHÔNG lưu session |
| Không trả password | `select: false` + chỉ trả fields cần thiết |
| Validate input | Cả client (UX) + server (bảo mật) |
| Error message chung | Không phân biệt "sai email" / "sai password" |

### Lưu ý production

- Đổi `JWT_SECRET` thành chuỗi random dài ≥ 32 ký tự.
- Không commit `.env` lên git (đã có `.gitignore`).
- Dùng HTTPS thay vì HTTP.
- Implement refresh token để user không phải login lại khi hết hạn.
