# ShopEase Backend - Tổng quan

> File này là điểm bắt đầu nếu bạn muốn hiểu Backend ShopEase hoạt động thế nào.

---

## 1. Backend là gì?

Backend **ShopEase** là một **REST API** được xây dựng bằng **Node.js + Express + MongoDB**. Nó cung cấp:

- Xác thực người dùng (đăng ký, đăng nhập, JWT).
- CRUD sản phẩm (laptop + phụ kiện).
- Tạo đơn hàng + tính doanh thu (lọc theo ngày/tháng/năm).

Frontend Flutter gọi tới backend qua HTTP, JSON, kèm header `Authorization: Bearer <jwt>`.

---

## 2. Công nghệ sử dụng

| Thư viện | Phiên bản | Vai trò |
|---|---|---|
| `express` | ^4.21.0 | Web framework - định nghĩa routes, middleware |
| `mongoose` | ^8.7.0 | ODM cho MongoDB - định nghĩa Schema, query dễ dàng |
| `jsonwebtoken` | ^9.0.2 | Tạo và verify JWT |
| `bcryptjs` | ^2.4.3 | Hash mật khẩu một chiều |
| `cors` | ^2.8.5 | Cho phép Flutter (khác origin) gọi API |
| `dotenv` | ^16.4.5 | Đọc biến môi trường từ `.env` |
| `nodemon` | ^3.1.7 (dev) | Auto-restart server khi sửa code |

Node.js yêu cầu: **>= 18**.

---

## 3. Sơ đồ tổng thể

```
┌──────────────────────────────────────────────────────┐
│                   Flutter App (Client)                │
│  (gửi HTTP request kèm JWT trong header)             │
└───────────────────────────┬──────────────────────────┘
                            │ HTTP + JSON
                            ▼
┌──────────────────────────────────────────────────────┐
│            Node.js + Express Server (PORT 3000)      │
│                                                      │
│  ┌────────────┐  ┌──────────────┐  ┌─────────────┐   │
│  │   Routes   │→ │ Middleware   │→ │ Controllers │   │
│  │ /api/auth  │  │ protect      │  │ logic       │   │
│  │ /api/prod  │  │ errorHandler │  │             │   │
│  │ /api/order │  │ cors, json   │  │             │   │
│  └────────────┘  └──────────────┘  └──────┬──────┘   │
│                                            │         │
│                                            ▼         │
│                                    ┌───────────────┐ │
│                                    │  Mongoose     │ │
│                                    │  Models       │ │
│                                    │  - User       │ │
│                                    │  - Product    │ │
│                                    │  - Order      │ │
│                                    └───────┬───────┘ │
└────────────────────────────────────────────┼─────────┘
                                             │
                                             ▼
                                   ┌─────────────────────┐
                                   │   MongoDB Atlas     │
                                   │   (cloud database)  │
                                   └─────────────────────┘
```

---

## 4. Cấu trúc thư mục

```
backend/
├── src/
│   ├── server.js              # Entry point
│   ├── config/
│   │   └── database.js        # Kết nối MongoDB
│   ├── models/
│   │   ├── User.js            # Schema User
│   │   ├── Product.js         # Schema Product
│   │   └── Order.js           # Schema Order
│   ├── routes/
│   │   ├── authRoutes.js      # /api/auth/*
│   │   ├── productRoutes.js   # /api/products/*
│   │   └── orderRoutes.js     # /api/orders/*
│   ├── controllers/
│   │   ├── authController.js       # Logic đăng ký/login
│   │   ├── productController.js    # CRUD sản phẩm
│   │   └── orderController.js      # Đơn hàng + doanh thu
│   ├── middleware/
│   │   ├── auth.js            # JWT verification
│   │   └── errorHandler.js    # Catch lỗi tập trung
│   └── utils/
│       └── seedData.js        # Script seed 24 sản phẩm
├── docs/                      # File này nằm ở đây
├── .env.example               # Mẫu biến môi trường
├── .gitignore
├── package.json
└── README.md
```

Xem chi tiết từng file trong [`STRUCTURE.md`](./STRUCTURE.md).

---

## 5. Luồng xử lý một request

```
HTTP Request (POST /api/auth/login)
   ↓
Express nhận và match với route
   ↓
Middleware toàn cục: cors, express.json
   ↓
Middleware route-specific (vd: protect - kiểm tra JWT)
   ↓
Controller xử lý logic
   ├─ Validate input
   ├─ Tương tác DB qua Mongoose Model
   └─ Trả response (success hoặc throw error)
   ↓
Nếu có lỗi → errorHandler bắt và trả JSON đẹp
   ↓
HTTP Response (200/4xx/5xx) gửi về client
```

---

## 6. Các API chính

| Method | Endpoint | Mô tả | Cần JWT? |
|---|---|---|---|
| POST | `/api/auth/register` | Đăng ký | Không |
| POST | `/api/auth/login` | Đăng nhập | Không |
| GET | `/api/auth/me` | Lấy user hiện tại | Có |
| GET | `/api/products` | Lấy tất cả sản phẩm | Không |
| GET | `/api/products/:id` | Lấy 1 sản phẩm | Không |
| POST | `/api/products` | Tạo sản phẩm | Có |
| PUT | `/api/products/:id` | Sửa sản phẩm | Có |
| DELETE | `/api/products/:id` | Xoá sản phẩm | Có |
| POST | `/api/orders` | Tạo đơn hàng | Có |
| GET | `/api/orders` | Lấy đơn hàng user | Có |
| GET | `/api/orders/revenue` | Tính doanh thu | Có |

Xem chi tiết request/response trong [`API.md`](./API.md).

---

## 7. Cài đặt & chạy

```bash
cd backend
npm install                              # Cài dependencies
cp .env.example .env                     # Tạo file env
# Sửa .env: điền MONGODB_URI thật của bạn

npm run seed                             # Đẩy 24 sản phẩm mẫu lên DB
npm start                                # Chạy server port 3000
```

Xem chi tiết trong [`SETUP.md`](./SETUP.md).

---

## 8. Liên kết tài liệu backend

| File | Nội dung |
|---|---|
| [STRUCTURE.md](./STRUCTURE.md) | Cây thư mục + giải thích từng file |
| [API.md](./API.md) | Tất cả endpoint + request/response |
| [AUTH_FLOW.md](./AUTH_FLOW.md) | Luồng đăng ký/đăng nhập chi tiết |
| [PRODUCT_FLOW.md](./PRODUCT_FLOW.md) | Luồng CRUD sản phẩm |
| [ORDER_FLOW.md](./ORDER_FLOW.md) | Luồng đơn hàng + doanh thu |
| [MIDDLEWARE.md](./MIDDLEWARE.md) | Giải thích JWT + errorHandler |
| [DATABASE.md](./DATABASE.md) | Schema + kết nối MongoDB |
| [SETUP.md](./SETUP.md) | Hướng dẫn cài đặt từ A-Z |

---

## 9. Nguyên tắc thiết kế

- **Separation of concerns**: tách Routes → Middleware → Controllers → Models.
- **Stateless**: Server không lưu session, JWT chứa đủ thông tin.
- **RESTful**: API tuân theo chuẩn REST (URL = resource, HTTP method = action).
- **Centralized error**: tất cả lỗi được xử lý tại 1 chỗ (`errorHandler.js`).
- **Validation cả 2 phía**: client-side (UX) + server-side (bảo mật).
