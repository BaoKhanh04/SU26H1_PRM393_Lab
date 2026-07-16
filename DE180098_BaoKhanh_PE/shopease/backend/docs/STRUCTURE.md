# ShopEase Backend - Cấu trúc thư mục & giải thích

> File này vẽ cây thư mục backend và giải thích chi tiết vai trò của từng file.

---

## 1. Cây thư mục tổng quan

```
backend/
│
├── 📁 src/                          ← Source code chính
│   │
│   ├── 📄 server.js                 ← ⭐ ENTRY POINT - Khởi động server
│   │
│   ├── 📁 config/                   ← Cấu hình hệ thống
│   │   └── 📄 database.js           ← Kết nối MongoDB Atlas
│   │
│   ├── 📁 models/                   ← Mongoose Schema (định nghĩa cấu trúc DB)
│   │   ├── 📄 User.js               ← Schema User
│   │   ├── 📄 Product.js            ← Schema Product
│   │   └── 📄 Order.js              ← Schema Order
│   │
│   ├── 📁 routes/                   ← Định nghĩa API endpoints
│   │   ├── 📄 authRoutes.js         ← /api/auth/*
│   │   ├── 📄 productRoutes.js      ← /api/products/*
│   │   └── 📄 orderRoutes.js        ← /api/orders/*
│   │
│   ├── 📁 controllers/              ← Business logic (xử lý request)
│   │   ├── 📄 authController.js     ← Logic đăng ký/login
│   │   ├── 📄 productController.js  ← Logic CRUD sản phẩm
│   │   └── 📄 orderController.js    ← Logic đơn hàng + doanh thu
│   │
│   ├── 📁 middleware/               ← Middleware (xử lý giữa các bước)
│   │   ├── 📄 auth.js               ← Xác thực JWT
│   │   └── 📄 errorHandler.js       ← Xử lý lỗi tập trung
│   │
│   └── 📁 utils/                    ← Hàm tiện ích
│       └── 📄 seedData.js           ← Script seed 24 sản phẩm mẫu
│
├── 📁 docs/                         ← (Bạn đang ở đây) Tài liệu backend
│   ├── 📄 OVERVIEW.md
│   ├── 📄 STRUCTURE.md              ← File này
│   ├── 📄 API.md
│   ├── 📄 AUTH_FLOW.md
│   ├── 📄 PRODUCT_FLOW.md
│   ├── 📄 ORDER_FLOW.md
│   ├── 📄 MIDDLEWARE.md
│   ├── 📄 DATABASE.md
│   └── 📄 SETUP.md
│
├── 📄 .env.example                  ← Mẫu biến môi trường
├── 📄 .gitignore                    ← Git ignore
├── 📄 package.json                  ← Dependencies + scripts
└── 📄 README.md                     ← Hướng dẫn nhanh
```

---

## 2. Giải thích từng file

### 2.1. 📄 `src/server.js` ⭐ ENTRY POINT

**Vai trò**: File đầu tiên được chạy khi `npm start`. Là "trái tim" của server.

**Làm gì:**
1. Load biến môi trường từ `.env`.
2. Tạo Express app.
3. Mount middleware toàn cục (cors, json parser).
4. Mount routes (`/api/auth`, `/api/products`, `/api/orders`).
5. Mount errorHandler (cuối cùng).
6. Kết nối MongoDB.
7. Listen port 3000.

**Code tóm tắt:**
```js
const app = express();
app.use(cors({ origin: '*' }));
app.use(express.json());

app.use('/api/auth', authRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);

app.use(errorHandler);

await connectDB();
app.listen(3000);
```

**Thứ tự quan trọng**: errorHandler phải ở CUỐI cùng, sau tất cả routes.

---

### 2.2. 📁 `src/config/`

#### 📄 `database.js` - Kết nối MongoDB

**Vai trò**: Duy nhất 1 việc - kết nối tới MongoDB Atlas.

**Làm gì:**
```js
async function connectDB() {
  await mongoose.connect(process.env.MONGODB_URI);
  console.log('✅ Đã kết nối MongoDB');
}
```

**Được gọi từ**: `server.js` trước khi `app.listen()`.

---

### 2.3. 📁 `src/models/`

#### 📄 `User.js` - Schema User

**Vai trò**: Định nghĩa cấu trúc document trong collection `users`.

**Schema:**
```js
{
  fullName: String,    // required, min 2 ký tự
  email: String,       // required, unique, validate regex
  password: String,    // required, min 6 ký tự, select: false
  createdAt: Date
}
```

**Đặc điểm:**
- `select: false` → password không được trả về khi query (trừ khi dùng `.select('+password')`).
- `unique: true` → email không được trùng, tự tạo unique index.
- `timestamps: true` → tự thêm `createdAt` + `updatedAt`.

#### 📄 `Product.js` - Schema Product

**Schema:**
```js
{
  name: String,            // required
  description: String,
  price: Number,           // required, min 0
  imageUrl: String,
  brand: String,
  category: String,
  inStock: Boolean,
  rating: Number           // 0-5
}
```

#### 📄 `Order.js` - Schema Order

**Schema:**
```js
{
  userId: ObjectId,        // ref: 'User'
  items: [orderItemSchema], // sub-schema embed
  totalPrice: Number,
  itemCount: Number,
  status: String           // 'completed', 'pending', 'cancelled'
}
```

Có sub-schema `orderItemSchema` cho từng item (productId, name, price, quantity, subtotal).

---

### 2.4. 📁 `src/routes/`

Mỗi file định nghĩa 1 nhóm endpoint, gắn với các controller functions.

#### 📄 `authRoutes.js`

```js
router.post('/register', register);    // POST /api/auth/register
router.post('/login', login);          // POST /api/auth/login
router.get('/me', protect, getMe);     // GET  /api/auth/me
```

**Không có middleware `protect` ở `/register` và `/login`** vì đây là public.

#### 📄 `productRoutes.js`

```js
router.get('/', getAllProducts);                    // GET    /api/products
router.get('/:id', getProductById);                  // GET    /api/products/:id
router.post('/', protect, createProduct);            // POST   /api/products (cần auth)
router.put('/:id', protect, updateProduct);          // PUT    /api/products/:id (cần auth)
router.delete('/:id', protect, deleteProduct);       // DELETE /api/products/:id (cần auth)
```

#### 📄 `orderRoutes.js`

```js
router.post('/', protect, createOrder);                          // POST /api/orders (cần auth)
router.get('/', protect, getAllOrders);                         // GET  /api/orders (cần auth)
router.get('/revenue', protect, getRevenue);                    // GET  /api/orders/revenue (cần auth)
```

Tất cả route orders đều `protect` vì đơn hàng thuộc về user cụ thể.

---

### 2.5. 📁 `src/controllers/`

Chứa business logic. Mỗi hàm tương ứng với 1 route.

#### 📄 `authController.js`

- `register` - Tạo user mới + hash password + trả JWT.
- `login` - So sánh password + tạo JWT.
- `getMe` - Trả user hiện tại.

Xem chi tiết trong [`AUTH_FLOW.md`](./AUTH_FLOW.md).

#### 📄 `productController.js`

- `getAllProducts` - Query `Product.find()` + filter + sort + auto-seed nếu rỗng.
- `getProductById` - Find by ID, 404 nếu không có.
- `createProduct` - Tạo mới (cần auth).
- `updateProduct` - Cập nhật (cần auth).
- `deleteProduct` - Xoá (cần auth).

Xem chi tiết trong [`PRODUCT_FLOW.md`](./PRODUCT_FLOW.md).

#### 📄 `orderController.js`

- `createOrder` - Tạo đơn hàng + tính `itemCount`.
- `getAllOrders` - Lấy đơn của user hiện tại.
- `getRevenue` - Dùng Aggregation Pipeline tính tổng doanh thu.

Xem chi tiết trong [`ORDER_FLOW.md`](./ORDER_FLOW.md).

---

### 2.6. 📁 `src/middleware/`

#### 📄 `auth.js` - Middleware JWT

```js
const protect = async (req, res, next) => {
  // 1. Lấy token từ header
  // 2. Verify token bằng JWT_SECRET
  // 3. Tìm user theo id trong payload
  // 4. Gắn user vào req.user
  // 5. next()
};
```

Xem chi tiết trong [`MIDDLEWARE.md`](./MIDDLEWARE.md).

#### 📄 `errorHandler.js` - Middleware lỗi

```js
const errorHandler = (err, req, res, next) => {
  const statusCode = err.statusCode || 500;
  res.status(statusCode).json({
    success: false,
    message: err.message,
    stack: process.env.NODE_ENV === 'development' ? err.stack : undefined,
  });
};
```

Bắt mọi lỗi `throw` từ controller, trả JSON đẹp về client.

---

### 2.7. 📁 `src/utils/`

#### 📄 `seedData.js` - Script seed

Vai trò: Đẩy dữ liệu mẫu (2 user + 24 sản phẩm) lên MongoDB.

```bash
npm run seed
```

Xem chi tiết trong [`../docs/data.md`](../../docs/data.md).

---

### 2.8. 📁 `docs/` - Tài liệu

8 file `.md` giải thích mọi thứ về backend. Bạn đang đọc file `STRUCTURE.md`.

---

### 2.9. File cấu hình

#### 📄 `.env.example` - Mẫu biến môi trường

```bash
PORT=3000
MONGODB_URI=mongodb+srv://USER:PASS@cluster0.xxxxx.mongodb.net/shopease?...
JWT_SECRET=chuoi-bi-mat-dai-it-nhat-32-ky-tu
JWT_EXPIRES_IN=7d
NODE_ENV=development
```

#### 📄 `.gitignore`

Bỏ qua `node_modules/`, `.env` (chứa secret).

#### 📄 `package.json`

```json
{
  "scripts": {
    "start": "node src/server.js",
    "dev": "nodemon src/server.js",
    "seed": "node src/utils/seedData.js"
  },
  "dependencies": {
    "express": "^4.21.0",
    "mongoose": "^8.7.0",
    ...
  }
}
```

#### 📄 `README.md`

Hướng dẫn nhanh. Chi tiết xem các file trong `docs/`.

---

## 3. Pattern thiết kế

### 3.1. MVC Pattern (đơn giản hoá)

```
Request → Routes (URL → function) → Middleware (validate/auth) → Controller (logic) → Model (DB) → Response
```

- **Routes**: ánh xạ URL + method → controller function.
- **Middleware**: chạy giữa request → controller (xác thực, parse, log, ...).
- **Controller**: chứa logic nghiệp vụ, gọi Model.
- **Model**: tương tác database.

### 3.2. Middleware Pipeline

```
cors → express.json → route → protect → controller → errorHandler
```

Mỗi middleware có thể:
- `next()` → sang middleware tiếp.
- `return res.json()` → kết thúc sớm (vd: 401 Unauthorized).
- `throw error` → nhảy thẳng tới errorHandler.

### 3.3. Error Handling Pattern

Controller có thể `throw new Error('message')` bất cứ lúc nào. ErrorHandler bắt và format JSON.

```js
const getProductById = async (req, res, next) => {
  try {
    const product = await Product.findById(req.params.id);
    if (!product) {
      const err = new Error('Không tìm thấy sản phẩm');
      err.statusCode = 404;
      throw err;
    }
    res.json({ success: true, data: { product } });
  } catch (err) {
    next(err);  // Chuyển cho errorHandler
  }
};
```

**Lưu ý**: PHẢI có `try-catch` trong mỗi async controller, gọi `next(err)` để chuyển lỗi.
