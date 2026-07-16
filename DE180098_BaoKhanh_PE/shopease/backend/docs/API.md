# ShopEase Backend - API Reference

> Tài liệu đầy đủ về tất cả REST endpoints.

**Base URL**: `http://localhost:3000/api` (Android emulator: `http://10.0.2.2:3000/api`)

**Format**: JSON. Tất cả response:
```json
{
  "success": true | false,
  "message": "...",
  "data": { ... }
}
```

---

## 1. Authentication

### 1.1. POST /api/auth/register

Đăng ký tài khoản. Không cần token.

**Request:**
```json
{
  "fullName": "Nguyễn Văn A",
  "email": "a@example.com",
  "password": "123456"
}
```

**Response 201:**
```json
{
  "success": true,
  "message": "Đăng ký thành công.",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "_id": "67abc...",
      "fullName": "Nguyễn Văn A",
      "email": "a@example.com",
      "createdAt": "2026-07-01T..."
    }
  }
}
```

**Validation server:**
- fullName: required, ≥ 2 ký tự.
- email: required, format hợp lệ, unique trong DB.
- password: required, ≥ 6 ký tự.

**Errors:**
- 400: thiếu thông tin / email không hợp lệ / password < 6.
- 400: email đã tồn tại.
- 500: lỗi server.

---

### 1.2. POST /api/auth/login

Đăng nhập, nhận JWT.

**Request:**
```json
{
  "email": "a@example.com",
  "password": "123456"
}
```

**Response 200:**
```json
{
  "success": true,
  "message": "Đăng nhập thành công.",
  "data": {
    "token": "...",
    "user": {
      "_id": "67abc...",
      "fullName": "Nguyễn Văn A",
      "email": "a@example.com"
    }
  }
}
```

**Errors:**
- 400: thiếu email/password.
- 401: email/password sai.

---

### 1.3. GET /api/auth/me

Lấy user hiện tại. **Cần JWT.**

**Header:**
```
Authorization: Bearer <token>
```

**Response 200:**
```json
{
  "success": true,
  "data": {
    "user": {
      "_id": "67abc...",
      "fullName": "Nguyễn Văn A",
      "email": "a@example.com"
    }
  }
}
```

**Errors:**
- 401: token không hợp lệ / hết hạn / bị sửa.

---

## 2. Products

### 2.1. GET /api/products

Lấy tất cả sản phẩm. Không cần token. **Hỗ trợ tự seed nếu DB rỗng.**

**Query params (optional):**
- `q=asus` - tìm kiếm theo tên (regex, không phân biệt hoa thường).
- `sort=price_asc` - sắp xếp giá tăng dần.
- `sort=price_desc` - giá giảm dần.
- (không truyền) - mặc định theo tên A→Z.

**Response 200:**
```json
{
  "success": true,
  "count": 24,
  "data": {
    "products": [
      {
        "_id": "67def...",
        "name": "Laptop Asus Vivobook 15",
        "description": "...",
        "price": 15990000,
        "imageUrl": "https://picsum.photos/seed/laptop-asus-vivobook/600/400",
        "brand": "Asus",
        "category": "Laptop",
        "inStock": true,
        "rating": 4.5,
        "createdAt": "2026-07-01T...",
        "updatedAt": "2026-07-01T..."
      }
    ]
  }
}
```

### 2.2. GET /api/products/:id

Lấy 1 sản phẩm.

**Response 200:**
```json
{
  "success": true,
  "data": { "product": { ... } }
}
```

**Errors:**
- 404: không tìm thấy.

### 2.3. POST /api/products

Tạo sản phẩm mới. **Cần JWT.**

**Request:**
```json
{
  "name": "Laptop Dell XPS 13",
  "description": "Laptop cao cấp 13 inch...",
  "price": 29990000,
  "imageUrl": "https://...",
  "brand": "Dell",
  "category": "Laptop",
  "inStock": true,
  "rating": 4.8
}
```

**Response 201:**
```json
{
  "success": true,
  "message": "Tạo sản phẩm thành công.",
  "data": { "product": { ... } }
}
```

**Validation:**
- name: required.
- price: required, number ≥ 0.
- (các field khác optional).

### 2.4. PUT /api/products/:id

Cập nhật. **Cần JWT.** Chỉ gửi các field muốn sửa.

**Request:**
```json
{
  "price": 25990000,
  "description": "Đã cập nhật"
}
```

**Response 200:**
```json
{
  "success": true,
  "message": "Cập nhật sản phẩm thành công.",
  "data": { "product": { ... } }
}
```

### 2.5. DELETE /api/products/:id

Xoá. **Cần JWT.**

**Response 200:**
```json
{
  "success": true,
  "message": "Xóa sản phẩm thành công."
}
```

---

## 3. Orders

### 3.1. POST /api/orders

Tạo đơn hàng (checkout). **Cần JWT.**

**Request:**
```json
{
  "items": [
    {
      "productId": "67def...",
      "name": "Laptop Asus Vivobook 15",
      "description": "...",
      "price": 15990000,
      "imageUrl": "https://...",
      "quantity": 1,
      "subtotal": 15990000
    },
    {
      "productId": "67def999...",
      "name": "Bàn phím cơ Logitech G Pro",
      "price": 2990000,
      "quantity": 1,
      "subtotal": 2990000
    }
  ],
  "totalPrice": 18980000
}
```

**Response 201:**
```json
{
  "success": true,
  "message": "Đặt hàng thành công.",
  "data": {
    "order": {
      "_id": "67ghi...",
      "userId": "67abc...",
      "items": [...],
      "totalPrice": 18980000,
      "itemCount": 2,
      "status": "completed",
      "createdAt": "2026-07-01T..."
    }
  }
}
```

**Validation:**
- items: array, length ≥ 1.
- Mỗi item: name, price, quantity required.
- totalPrice: number ≥ 0.

**Server xử lý:**
- Tự động tính `itemCount = sum(quantity)`.
- Gắn `userId` từ `req.user.id` (từ JWT).
- Trạng thái mặc định: `completed`.

### 3.2. GET /api/orders

Lấy đơn hàng của user hiện tại. **Cần JWT.** Sắp xếp theo `createdAt` DESC (mới nhất trước).

**Response 200:**
```json
{
  "success": true,
  "count": 3,
  "data": { "orders": [ ... ] }
}
```

### 3.3. GET /api/orders/revenue

Tính doanh thu. **Cần JWT.**

**Query params (optional):**
- Không truyền: tổng tất cả các đơn `completed`.
- `type=day&date=2026-07-01`: doanh thu ngày 01/07/2026.
- `type=month&month=2026-07`: doanh thu tháng 7/2026.
- `type=year&year=2026`: doanh thu năm 2026.

**Ví dụ:**
```
GET /api/orders/revenue?type=month&month=2026-07
```

**Response 200:**
```json
{
  "success": true,
  "data": {
    "totalRevenue": 50000000,
    "orderCount": 3,
    "totalItems": 7,
    "orders": [
      { "_id": "...", "totalPrice": 20000000, "createdAt": "..." }
    ]
  }
}
```

**Server xử lý:**
- Dùng MongoDB Aggregation Pipeline để tính.
- Lọc theo `userId = req.user.id` + `status = 'completed'`.

---

## 4. Status codes

| Code | Ý nghĩa |
|---|---|
| 200 | OK - thành công |
| 201 | Created - tạo mới thành công |
| 400 | Bad Request - thiếu thông tin / không hợp lệ |
| 401 | Unauthorized - thiếu/sai token |
| 404 | Not Found - không tìm thấy |
| 500 | Internal Server Error - lỗi server |

---

## 5. Cấu trúc response chuẩn

Mọi response đều theo format:
```json
{
  "success": true | false,
  "message": "Thông báo (có thể null khi success)",
  "data": { ... }
}
```

Trong dev mode, response lỗi còn có:
```json
{
  "success": false,
  "message": "Mô tả lỗi",
  "stack": "Error: ...\n   at ..."
}
```

---

## 6. Test với cURL

```bash
# Đăng ký
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"fullName":"Test","email":"test@test.com","password":"123456"}'

# Đăng nhập
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@test.com","password":"123456"}'

# Lấy sản phẩm
curl http://localhost:3000/api/products

# Lấy sản phẩm kèm search
curl "http://localhost:3000/api/products?q=asus&sort=price_asc"

# Tạo sản phẩm (cần token)
TOKEN="eyJhbGc..."
curl -X POST http://localhost:3000/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"name":"Laptop Test","price":1000000}'

# Tạo đơn hàng
curl -X POST http://localhost:3000/api/orders \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"items":[{"name":"Test","price":100000,"quantity":1,"subtotal":100000}],"totalPrice":100000}'

# Doanh thu tháng
curl "http://localhost:3000/api/orders/revenue?type=month&month=2026-07" \
  -H "Authorization: Bearer $TOKEN"
```
