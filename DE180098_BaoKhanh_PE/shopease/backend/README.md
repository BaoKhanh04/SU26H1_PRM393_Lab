# ShopEase Backend

Backend Node.js + Express + MongoDB Atlas cho ứng dụng ShopEase (Flutter Mobile App).

## Cài đặt nhanh

```bash
npm install
cp .env.example .env       # Điền MONGODB_URI thật
npm run seed                # Push 2 user + 24 sản phẩm mẫu
npm start                   # Chạy server ở port 3000
```

Xem hướng dẫn chi tiết trong [`docs/SETUP.md`](./docs/SETUP.md).

## Công nghệ

| Thư viện | Vai trò |
|---|---|
| `express` | Web framework |
| `mongoose` | ODM MongoDB |
| `jsonwebtoken` | JWT authentication |
| `bcryptjs` | Hash mật khẩu |
| `cors` | Cho phép Flutter (cross-origin) gọi API |
| `dotenv` | Biến môi trường |

## Scripts

- `npm start` - Chạy server.
- `npm run dev` - Chạy với nodemon (auto-restart).
- `npm run seed` - Seed data vào MongoDB.

## Tài khoản mẫu (sau khi seed)

```
Admin:    admin@shopease.com / admin123
Customer: customer@shopease.com / 123456
```

## Tài liệu chi tiết (xem trong `docs/`)

| File | Nội dung |
|---|---|
| [`docs/OVERVIEW.md`](./docs/OVERVIEW.md) | Tổng quan + sơ đồ kiến trúc |
| [`docs/STRUCTURE.md`](./docs/STRUCTURE.md) | Cây thư mục + giải thích từng file |
| [`docs/API.md`](./docs/API.md) | API reference đầy đủ |
| [`docs/AUTH_FLOW.md`](./docs/AUTH_FLOW.md) | Luồng đăng ký / đăng nhập |
| [`docs/PRODUCT_FLOW.md`](./docs/PRODUCT_FLOW.md) | Luồng CRUD sản phẩm |
| [`docs/ORDER_FLOW.md`](./docs/ORDER_FLOW.md) | Luồng đơn hàng + doanh thu |
| [`docs/MIDDLEWARE.md`](./docs/MIDDLEWARE.md) | Middleware (auth, error) |
| [`docs/DATABASE.md`](./docs/DATABASE.md) | MongoDB Schema |
| [`docs/SETUP.md`](./docs/SETUP.md) | Hướng dẫn setup chi tiết |

## API Endpoints

```
POST   /api/auth/register
POST   /api/auth/login
GET    /api/auth/me              [JWT]

GET    /api/products             (q, sort)
GET    /api/products/:id
POST   /api/products             [JWT]
PUT    /api/products/:id         [JWT]
DELETE /api/products/:id         [JWT]

POST   /api/orders               [JWT]
GET    /api/orders               [JWT]
GET    /api/orders/revenue       [JWT]
```

Chi tiết: [`docs/API.md`](./docs/API.md).

## Cấu trúc thư mục

```
backend/
├── src/
│   ├── server.js              # Entry point
│   ├── config/database.js
│   ├── models/                # User, Product, Order
│   ├── routes/                # auth, product, order routes
│   ├── controllers/           # Business logic
│   ├── middleware/            # auth, errorHandler
│   └── utils/seedData.js      # Script seed
├── docs/                      # Tài liệu
├── .env.example
├── .gitignore
├── package.json
└── README.md
```

Xem chi tiết trong [`docs/STRUCTURE.md`](./docs/STRUCTURE.md).
