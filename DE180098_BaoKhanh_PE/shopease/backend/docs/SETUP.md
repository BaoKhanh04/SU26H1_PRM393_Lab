# Backend - Hướng dẫn Setup từ A-Z

> File này hướng dẫn chi tiết cách cài đặt và chạy backend từ đầu.

---

## 1. Yêu cầu môi trường

| Phần mềm | Phiên bản | Kiểm tra |
|---|---|---|
| Node.js | >= 18.x | `node -v` |
| npm | >= 9.x | `npm -v` |
| MongoDB Atlas | Tài khoản free | https://www.mongodb.com/cloud/atlas |
| Git (optional) | Mới nhất | `git -v` |

Lưu ý: Không cần cài MongoDB server local vì dùng Atlas cloud.

---

## 2. Cài đặt lần đầu

### 2.1. Bước 1: Tạo MongoDB Atlas

Chi tiết xem: [`../docs/mongodbGuidline.md`](../../docs/mongodbGuidline.md)

Tóm tắt:

1. Đăng ký/đăng nhập https://www.mongodb.com/cloud/atlas
2. Tạo cluster M0 FREE (region: Singapore).
3. Tạo database user (lưu username + password).
4. Whitelist IP `0.0.0.0/0` (cho phép kết nối từ mọi nơi, dùng khi dev).
5. Lấy connection string.

Connection string mẫu:
```
mongodb+srv://<username>:<password>@<cluster>.xxxxx.mongodb.net/shopease?retryWrites=true&w=majority
```

### 2.2. Bước 2: Tạo file `.env`

```bash
cd backend
cp .env.example .env
```

Sửa file `.env`:

```bash
PORT=3000

# Thay YOUR_USER, YOUR_PASSWORD, YOUR_CLUSTER bằng giá trị thật
MONGODB_URI=mongodb+srv://YOUR_USER:YOUR_PASSWORD@YOUR_CLUSTER.xxxxx.mongodb.net/shopease?retryWrites=true&w=majority

# Chuỗi bí mật dùng để ký JWT - nên random và ≥ 32 ký tự
JWT_SECRET=chuoi-bi-mat-cua-toi-it-nhat-32-ky-tu-abc123
JWT_EXPIRES_IN=7d

NODE_ENV=development
```

### 2.3. Bước 3: Cài dependencies

```bash
npm install
```

Lệnh này đọc `package.json` và cài:
- express
- mongoose
- jsonwebtoken
- bcryptjs
- cors
- dotenv
- nodemon (dev)

### 2.4. Bước 4: Seed dữ liệu

```bash
npm run seed
```

Lệnh này sẽ:
- Kết nối MongoDB.
- Xoá sạch dữ liệu cũ (3 collection).
- Tạo 2 user mẫu (admin + customer).
- Tạo 24 sản phẩm (laptop + phụ kiện).

Output mẫu:
```
🔌 Đang kết nối MongoDB...
✅ Đã kết nối MongoDB.
🗑️  Đang xoá dữ liệu cũ...
✅ Đã xoá xong.
👤 Đang tạo user mẫu...
✅ Đã tạo 2 user.
📦 Đang tạo sản phẩm mẫu...
✅ Đã tạo 24 sản phẩm.

========================================
🎉 SEED HOÀN TẤT!
========================================
👤 Users:    2
📦 Products: 24
📋 Orders:   0 (tạo khi user checkout)
========================================

📋 Tài khoản mẫu:
   Admin:    admin@shopease.com / admin123
   Customer: customer@shopease.com / 123456
========================================

🔌 Đã đóng kết nối MongoDB.
```

### 2.5. Bước 5: Khởi động server

```bash
npm start
```

Output mẫu:
```
✅ MongoDB đã kết nối: shopease-cluster-shard-00-02.xxxxx.mongodb.net
🚀 Server đang chạy ở port 3000
📱 Android emulator dùng: http://10.0.2.2:3000
```

Thử gọi API:
```bash
curl http://localhost:3000/api/products
```

→ Trả về JSON danh sách 24 sản phẩm.

---

## 3. Scripts có sẵn

```bash
npm start          # Chạy server (production mode)
npm run dev        # Chạy với nodemon (auto-restart khi sửa code)
npm run seed       # Seed dữ liệu mẫu vào DB
```

---

## 4. Cài đặt cho development

Nếu muốn sửa code và server tự restart:

```bash
npm install -g nodemon     # (đã có trong devDependencies)
npm run dev
```

Mỗi lần sửa file `.js`, server tự restart.

---

## 5. Kết nối Flutter với Backend

### 5.1. Android Emulator

Trong Flutter, mở `lib/constants/api_constants.dart`:

```dart
class ApiConstants {
  static const String baseUrl = 'http://10.0.2.2:3000/api';
  // ...
}
```

`10.0.2.2` là IP đặc biệt mà Android emulator dùng để trỏ về `localhost` của máy host.

### 5.2. iOS Simulator

```dart
static const String baseUrl = 'http://localhost:3000/api';
```

### 5.3. Thiết bị thật

Đảm bảo thiết bị cùng mạng WiFi với máy tính, sau đó dùng IP LAN:

```bash
# Windows
ipconfig    # tìm IPv4 Address, vd: 192.168.1.100
```

```dart
static const String baseUrl = 'http://192.168.1.100:3000/api';
```

### 5.4. Backend cho phép truy cập từ mọi IP

Backend đã enable CORS với `origin: '*'` → Flutter từ bất kỳ nơi nào đều gọi được.

---

## 6. Test với Postman / cURL

### 6.1. POST /api/auth/register

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"fullName":"Test User","email":"test@test.com","password":"123456"}'
```

Response:
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIs...",
    "user": { "_id": "...", "fullName": "Test User", "email": "test@test.com" }
  }
}
```

### 6.2. POST /api/auth/login

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'
```

### 6.3. GET /api/products

```bash
curl http://localhost:3000/api/products
```

### 6.4. POST /api/products (cần JWT)

```bash
TOKEN="eyJhbGciOi..."  # lấy từ login

curl -X POST http://localhost:3000/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Laptop Test","price":1000000,"description":"Test"}'
```

### 6.5. POST /api/orders (cần JWT)

```bash
curl -X POST http://localhost:3000/api/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "items": [
      {
        "name": "Laptop Test",
        "price": 1000000,
        "quantity": 1,
        "subtotal": 1000000
      }
    ],
    "totalPrice": 1000000
  }'
```

### 6.6. GET /api/orders/revenue?type=month

```bash
curl "http://localhost:3000/api/orders/revenue?type=month&month=2026-07" \
  -H "Authorization: Bearer $TOKEN"
```

---

## 7. Troubleshooting

### Lỗi: `MongooseServerSelectionError: connection timed out`

**Nguyên nhân**: Không kết nối được MongoDB.

**Cách sửa**:
1. Kiểm tra MONGODB_URI đúng format.
2. Whitelist IP trên Atlas (như hướng dẫn bước 1.4).
3. Kiểm tra Internet.
4. Restart server.

### Lỗi: `bad auth: Authentication failed`

**Nguyên nhân**: Username/password sai.

**Cách sửa**:
- Vào Database Access → Reset password user.
- Update MONGODB_URI.

### Lỗi: `connect ECONNREFUSED 127.0.0.1:27017`

**Nguyên nhân**: MongoDB connection string dùng localhost thay vì Atlas.

**Cách sửa**: Đổi sang `mongodb+srv://...` (đúng format Atlas).

### Lỗi: `Port 3000 is already in use`

**Cách sửa**:
- Đổi PORT trong `.env`.
- Hoặc tắt process chiếm port 3000.

### Lỗi: `EADDRINUSE`

**Cách sửa**: tương tự trên, đổi PORT.

### Frontend không gọi được API

**Checklist**:
- Backend đang chạy (`npm start`)?
- Đúng IP (`10.0.2.2` cho Android emulator)?
- CORS có khớp?
- Token có trong header?

### Lỗi JWT: `invalid signature`

**Cách sửa**:
- Kiểm tra JWT_SECRET giống nhau cả khi tạo và verify token.
- Đăng nhập lại để có token mới (vì secret cũ đã đổi).

---

## 8. Deploy lên server thật (production)

### 8.1. Tùy chọn hosting

- **Render** (miễn phí cho web service): https://render.com
- **Railway**: https://railway.app
- **Heroku**: https://heroku.com
- **AWS EC2**: yêu cầu biết Linux.

### 8.2. Bước chuẩn bị

1. Đổi `NODE_ENV=production` trong `.env`.
2. Đặt `JWT_SECRET` mới (random ≥ 32 ký tự).
3. Whitelist IP của server trên MongoDB Atlas.
4. Đặt connection string production.

### 8.3. Deploy lên Render (miễn phí)

1. Push code lên GitHub.
2. Vào render.com → New + → Web Service.
3. Connect GitHub repo → chọn repo `shopease/backend`.
4. Render tự động detect Node.js.
5. Build command: `npm install`
6. Start command: `npm start`
7. Thêm env vars: PORT, MONGODB_URI, JWT_SECRET, JWT_EXPIRES_IN, NODE_ENV=production.
8. Nhấn Create.

Sau vài phút, Render cung cấp URL: `https://shopease-api.onrender.com`.

Cập nhật Flutter:
```dart
static const String baseUrl = 'https://shopease-api.onrender.com/api';
```

---

## 9. Cấu trúc folder mới nhất

```
backend/
├── src/
│   ├── server.js
│   ├── config/
│   │   └── database.js
│   ├── models/
│   │   ├── User.js
│   │   ├── Product.js
│   │   └── Order.js
│   ├── routes/
│   │   ├── authRoutes.js
│   │   ├── productRoutes.js
│   │   └── orderRoutes.js
│   ├── controllers/
│   │   ├── authController.js
│   │   ├── productController.js
│   │   └── orderController.js
│   ├── middleware/
│   │   ├── auth.js
│   │   └── errorHandler.js
│   └── utils/
│       └── seedData.js
├── docs/
│   ├── OVERVIEW.md
│   ├── STRUCTURE.md
│   ├── API.md
│   ├── AUTH_FLOW.md
│   ├── PRODUCT_FLOW.md
│   ├── ORDER_FLOW.md
│   ├── MIDDLEWARE.md
│   ├── DATABASE.md
│   └── SETUP.md (file này)
├── .env
├── .env.example
├── .gitignore
├── package.json
└── README.md
```

---

## 10. Checklist triển khai

- [ ] Node.js >= 18 đã cài.
- [ ] MongoDB Atlas cluster đã tạo.
- [ ] Database user đã tạo.
- [ ] IP đã whitelist (0.0.0.0/0 hoặc cụ thể).
- [ ] `.env` đã tạo và điền MONGODB_URI.
- [ ] `npm install` chạy thành công.
- [ ] `npm run seed` chạy thành công (2 user + 24 SP).
- [ ] `npm start` chạy thành công.
- [ ] `curl http://localhost:3000/api/products` trả về 24 SP.
- [ ] Flutter app đã setup đúng baseUrl.
- [ ] Login thành công từ Flutter.
- [ ] Checkout tạo đơn thành công.
- [ ] Tab Doanh thu hiển thị đúng số liệu.

Nếu tất cả OK → Backend đã sẵn sàng!
