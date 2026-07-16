# Backend - Middleware

> File này giải thích chi tiết về các middleware trong backend ShopEase.

---

## 1. Middleware là gì?

Middleware là **hàm chạy GIỮA** request và controller. Nó có thể:

- Sửa đổi `req`, `res`.
- Kết thúc request (`return res.json(...)`).
- Chuyển sang middleware tiếp theo (`next()`).
- Throw lỗi (`next(err)`).

### 1.1. Cú pháp chuẩn của Express middleware

```js
const myMiddleware = (req, res, next) => {
  // 1. Làm gì đó với request
  // 2a. Có thể kết thúc: return res.json(...);
  // 2b. Có thể chuyển tiếp: next();
  // 2c. Có thể throw lỗi: next(err);
};
```

### 1.2. 3 loại middleware trong ShopEase

| Loại | File | Vai trò |
|---|---|---|
| **Toàn cục** | `cors`, `express.json()` (mount trong `server.js`) | Áp dụng cho MỌI request |
| **Route-specific** | `protect` (trong `middleware/auth.js`) | Áp dụng cho route nhất định |
| **Error** | `errorHandler` (cuối pipeline) | Bắt mọi lỗi |

### 1.3. Thứ tự xử lý một request

```
HTTP Request
   ↓
1. cors middleware                ← toàn cục
   ↓ next()
2. express.json()                ← toàn cục, parse body
   ↓ next()
3. router match (vd: /api/auth)  ← Express routing
   ↓
4. protect middleware            ← route-specific (nếu áp dụng)
   ↓ next() hoặc 401
5. controller function           ← business logic
   ↓
6a. res.json(...)                ← kết thúc thành công
6b. throw err → next(err)        ← lỗi
   ↓
7. errorHandler middleware       ← bắt lỗi
   ↓
HTTP Response
```

---

## 2. Middleware toàn cục

### 2.1. CORS (Cross-Origin Resource Sharing)

```js
const corsMiddleware = cors({
  origin: '*',                          // cho phép tất cả origin
  methods: ['GET', 'POST', 'PUT', 'DELETE'],
  credentials: true,
});

// Trong server.js:
app.use(corsMiddleware);
```

**Tại sao cần?**
- Flutter chạy trên Android emulator → domain gốc là `http://10.0.2.2:3000` (khác với frontend).
- Hoặc Flutter web chạy trên `localhost:8080` (khác với backend port 3000).
- Trình duyệt/an toàn cần CORS cho phép gọi giữa các origin khác nhau.

**Lưu ý production**: thay `origin: '*'` thành `'https://yourdomain.com'`.

### 2.2. JSON Parser

```js
app.use(express.json());
```

**Tác dụng**: parse body của request thành `req.body` (nếu Content-Type là application/json).

**Ví dụ:**
- Client gửi `Content-Type: application/json` với body `{"name":"Laptop"}`.
- Sau khi qua middleware này, controller có thể dùng `req.body.name === 'Laptop'`.

---

## 3. Middleware `protect` (JWT verify)

### 3.1. File: `src/middleware/auth.js`

```js
const jwt = require('jsonwebtoken');
const User = require('../models/User');

const protect = async (req, res, next) => {
  try {
    // ============================================================
    // 1. Lấy token từ header Authorization.
    // Format: "Bearer <token>"
    // ============================================================
    let token;
    if (req.headers.authorization &&
        req.headers.authorization.startsWith('Bearer')) {
      token = req.headers.authorization.split(' ')[1];
    }

    if (!token) {
      const err = new Error('Vui lòng đăng nhập để tiếp tục.');
      err.statusCode = 401;
      throw err;
    }

    // ============================================================
    // 2. Verify token.
    // jwt.verify(token, secret) throw error nếu:
    //   - Chữ ký sai → JsonWebTokenError
    //   - Hết hạn → TokenExpiredError
    // ============================================================
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    // decoded = { id: '67abc...', iat: 1728900000, exp: 1729504800 }

    // ============================================================
    // 3. Tìm user trong DB theo id trong payload.
    // ============================================================
    const user = await User.findById(decoded.id);

    if (!user) {
      const err = new Error('Người dùng không tồn tại.');
      err.statusCode = 401;
      throw err;
    }

    // ============================================================
    // 4. Gắn user vào req để controller dùng.
    // ============================================================
    req.user = user;

    // ============================================================
    // 5. next() = chuyển sang middleware/controller tiếp.
    // ============================================================
    next();
  } catch (err) {
    next(err);  // Chuyển lỗi cho errorHandler
  }
};

module.exports = { protect };
```

### 3.2. Áp dụng middleware cho route

Có 2 cách:

**Cách 1: Inline** (áp dụng từng route)
```js
router.post('/orders', protect, createOrder);
router.get('/orders', protect, getAllOrders);
router.get('/orders/revenue', protect, getRevenue);
```

**Cách 2: Apply cho cả router** (gọn hơn nếu TẤT CẢ routes cần JWT)
```js
router.use(protect);  // Tất cả routes phía sau đều phải qua protect
router.post('/orders', createOrder);
router.get('/orders', getAllOrders);
```

ShopEase dùng **Cách 1** vì 1 số route (`/auth/register`, `/auth/login`) KHÔNG cần auth.

### 3.3. JWT Verify xử lý lỗi thế nào?

Khi `jwt.verify()` fail, nó throw 1 trong các loại error:

| Error | Khi nào |
|---|---|
| `JsonWebTokenError` | Token sai chữ ký / format lỗi |
| `TokenExpiredError` | Token hết hạn (vượt quá `exp`) |
| `NotBeforeError` | Token chưa đến thời điểm sử dụng |

Middleware `protect` BẮT tất cả qua `try-catch` và trả qua `next(err)` để errorHandler trả response đẹp:

```js
catch (err) {
  next(err);
}
```

errorHandler sẽ trả:
```json
{
  "success": false,
  "message": "jwt malformed"  // hoặc message của JsonWebTokenError
}
```

statusCode sẽ là 401 (mặc định cho lỗi auth).

### 3.4. Tại sao KHÔNG lưu session?

**Có session (stateful)**:
```
Server lưu session ID → user → trong memory/Redis
```
- Ưu: dễ revoke (xoá session).
- Nhược: phải scale với shared session store (Redis), tốn RAM.

**JWT (stateless)**:
```
Server KHÔNG lưu gì → chỉ verify chữ ký
```
- Ưu: scale dễ (mọi request độc lập).
- Nhược: không thể revoke (phải chờ hết hạn).

ShopEase chọn JWT cho đơn giản. Production lớn có thể kết hợp cả hai: JWT + server-side blacklist để có thể revoke.

---

## 4. Middleware `errorHandler`

### 4.1. File: `src/middleware/errorHandler.js`

```js
const errorHandler = (err, req, res, next) => {
  // Express nhận diện middleware lỗi qua 4 tham số (err, req, res, next)

  const statusCode = err.statusCode || 500;

  res.status(statusCode).json({
    success: false,
    message: err.message || 'Lỗi server nội bộ.',
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
  });
};

module.exports = errorHandler;
```

### 4.2. Phải là 4 tham số!

Express NHẬN DIỆN error-handling middleware qua **CHỮ KÝ 4 THAM SỐ** `(err, req, res, next)`. Nếu chỉ 3 tham số → Express coi như middleware bình thường.

### 4.3. Tại sao đặt CUỐI cùng?

```js
app.use(corsMiddleware);          // 1. CORS
app.use(express.json());          // 2. JSON parser
app.use('/api/auth', authRoutes); // 3. Routes
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use(errorHandler);            // 4. ErrorHandler - CUỐI
```

Vì errorHandler chỉ được gọi khi middleware trước throw error. Nếu đặt trước routes, errorHandler sẽ nhận 0 error.

### 4.4. Cách controller "ném" lỗi

```js
const getProductById = async (req, res, next) => {
  try {
    const product = await Product.findById(req.params.id);
    if (!product) {
      const err = new Error('Không tìm thấy sản phẩm');
      err.statusCode = 404;
      throw err;  // Đẩy lỗi cho errorHandler
    }
    res.json({ success: true, data: { product } });
  } catch (err) {
    next(err);    // Chuyển lỗi (cả lỗi Mongoose lẫn lỗi tự throw)
  }
};
```

### 4.5. Status code mặc định

```js
const statusCode = err.statusCode || 500;
```

Nếu lỗi có `statusCode` (đã set trước đó) → dùng. Ngược lại → 500.

Ví dụ:
```js
const err = new Error('Email đã tồn tại');
err.statusCode = 400;    // ← Client error
throw err;
```

→ Response 400 với message rõ ràng.

### 4.6. Stack trace chỉ trong dev

```js
stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
```

Trong production: ẩn stack để tránh lộ thông tin nội bộ.

### 4.7. Xử lý lỗi cụ thể

Có thể check loại error và set statusCode tương ứng:

```js
const errorHandler = (err, req, res, next) => {
  let statusCode = err.statusCode || 500;
  let message = err.message;

  // Lỗi validation của Mongoose
  if (err.name === 'ValidationError') {
    statusCode = 400;
    message = Object.values(err.errors).map(e => e.message).join(', ');
  }

  // Lỗi duplicate key (email đã tồn tại)
  if (err.code === 11000) {
    statusCode = 400;
    message = 'Dữ liệu bị trùng.';
  }

  // Lỗi JWT
  if (err.name === 'JsonWebTokenError') {
    statusCode = 401;
    message = 'Token không hợp lệ.';
  }
  if (err.name === 'TokenExpiredError') {
    statusCode = 401;
    message = 'Token đã hết hạn.';
  }

  // Lỗi CastError (id không hợp lệ)
  if (err.name === 'CastError') {
    statusCode = 400;
    message = 'ID không hợp lệ.';
  }

  res.status(statusCode).json({
    success: false,
    message,
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
  });
};
```

Đây là phiên bản nâng cao, ShopEase chưa dùng (chỉ dùng error.message chung).

---

## 5. Flow tổng hợp

```
POST /api/orders
   │
   ▼
server.js: cors → express.json
   │
   ▼
orderRoutes: match POST /
   │
   ▼
middleware/auth.js: protect
   ├─ Lấy header Authorization
   ├─ Verify JWT
   ├─ req.user = User
   └─ next()
   │
   ▼
controller: orderController.createOrder
   ├─ Validate
   ├─ Order.create(...)
   └─ res.json({ success: true, ... })
   │
   ▼
HTTP Response 201
```

Nếu bất kỳ bước nào fail:
```
   │
   ▼
next(err)  ← chuyển cho errorHandler
   │
   ▼
errorHandler
   └─ res.status(...).json({ success: false, message })
```

---

## 6. Middleware tuỳ biến nâng cao

Một số middleware hay gặp có thể thêm vào:

### 6.1. Logger

```js
const logger = (req, res, next) => {
  console.log(`${new Date().toISOString()} ${req.method} ${req.url}`);
  next();
};

app.use(logger);
```

### 6.2. Rate Limit (chống spam)

```js
const rateLimit = require('express-rate-limit');

const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,      // 15 phút
  max: 100,                       // tối đa 100 request / IP
});

app.use('/api/', limiter);
```

### 6.3. Admin check

```js
const adminOnly = (req, res, next) => {
  if (req.user.role !== 'admin') {
    const err = new Error('Chỉ admin mới có quyền.');
    err.statusCode = 403;
    throw err;
  }
  next();
};
```

### 6.4. Request ID (debug dễ hơn)

```js
const { v4: uuidv4 } = require('uuid');

const requestId = (req, res, next) => {
  req.id = uuidv4();
  res.setHeader('X-Request-Id', req.id);
  next();
};
```

---

## 7. Best practices

### ✅ DO

- **Luôn bọc `try-catch`** trong async controller.
- **Luôn gọi `next(err)`** để chuyển lỗi.
- **Đặt errorHandler cuối** sau tất cả routes.
- **Set `statusCode`** cho mỗi error.
- **Ẩn stack trace** trong production.

### ❌ DON'T

- **Không gọi `next()` SAU khi `res.json()`** (request đã kết thúc, gọi next() gây lỗi).
- **Không throw error ngoài controller** (không có try-catch).
- **Không đặt errorHandler trước routes**.
