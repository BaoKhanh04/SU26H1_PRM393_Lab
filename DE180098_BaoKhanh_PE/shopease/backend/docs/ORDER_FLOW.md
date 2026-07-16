# Backend - Luồng Order & Revenue

> File này giải thích chi tiết luồng đơn hàng (checkout) và tính doanh thu trong backend.

---

## 1. Tổng quan

Order là resource **RIÊNG TƯ** - mỗi user chỉ xem và tạo đơn của chính mình.

```
POST /api/orders           → cần JWT, tạo đơn hàng
GET  /api/orders           → cần JWT, lấy đơn của user hiện tại
GET  /api/orders/revenue   → cần JWT, tính doanh thu (có filter)
```

**Điểm đặc biệt**: order **EMBED** toàn bộ thông tin sản phẩm (tên, giá, ảnh...) thay vì chỉ lưu productId. Lý do: nếu sản phẩm sau này bị xoá/sửa, đơn vẫn hiển thị đúng thông tin lúc mua.

---

## 2. POST /api/orders - Checkout

### 2.1. Sơ đồ luồng

```
Client              Middleware protect        orderController          Mongoose         MongoDB
  │                       │                          │                    │               │
  │ POST /api/orders      │                          │                    │               │
  ├──────────────────────→│                          │                    │               │
  │ {items, totalPrice}   │ Verify JWT → req.user    │                    │               │
  │                       │ next()                   │                    │               │
  │                       ├─────────────────────────→│                    │               │
  │                       │                          │ Validate items     │               │
  │                       │                          │ Calculate itemCount│               │
  │                       │                          │ Order.create({     │               │
  │                       │                          │   userId, items,   │               │
  │                       │                          │   totalPrice,      │               │
  │                       │                          │   itemCount,       │               │
  │                       │                          │   status           │               │
  │                       │                          │ })                 │               │
  │                       │                          ├───────────────────→│               │
  │                       │                          │                    │ Insert        │
  │                       │                          │←───────────────────┤               │
  │                       │←─────────────────────────┤                    │               │
  │ 201 + order           │                          │                    │               │
  │←──────────────────────┤                          │                    │               │
```

### 2.2. Code chi tiết

```js
const createOrder = async (req, res, next) => {
  try {
    const { items, totalPrice } = req.body;

    // 1. Validate
    if (!items || !Array.isArray(items) || items.length === 0) {
      const err = new Error('Giỏ hàng trống.');
      err.statusCode = 400;
      throw err;
    }

    if (typeof totalPrice !== 'number' || totalPrice < 0) {
      const err = new Error('Tổng tiền không hợp lệ.');
      err.statusCode = 400;
      throw err;
    }

    // 2. Tính itemCount = tổng quantity
    const itemCount = items.reduce((sum, item) => sum + item.quantity, 0);

    // 3. Tạo order trong DB
    const order = await Order.create({
      userId: req.user.id,    // từ middleware protect
      items,
      totalPrice,
      itemCount,
      status: 'completed',
    });

    res.status(201).json({
      success: true,
      message: 'Đặt hàng thành công.',
      data: { order },
    });
  } catch (err) {
    if (err.name === 'ValidationError') err.statusCode = 400;
    next(err);
  }
};
```

### 2.3. Tại sao embed items thay vì populate?

Có 2 cách thiết kế:

**Cách A: Embed (ShopEase chọn)**
```js
order = {
  items: [
    {
      productId: "67abc...",
      name: "Laptop Asus...",
      price: 15990000,
      imageUrl: "...",
      quantity: 1,
      subtotal: 15990000
    }
  ]
}
```

✅ Lịch sử đơn độc lập (sản phẩm xoá → đơn vẫn đầy đủ).
✅ Query nhanh (1 lần find).
❌ Data bị lặp (cùng thông tin sản phẩm xuất hiện ở nhiều đơn).

**Cách B: Reference + populate**
```js
order = {
  items: [
    { productId: "67abc...", quantity: 1, subtotal: 15990000 }
  ]
}
// Sau đó: Order.find().populate('items.productId')
```

✅ Data không lặp.
❌ Nếu sản phẩm bị xoá → mất thông tin trong đơn.
❌ Phải populate mỗi lần query (chậm hơn).

**Quyết định**: với đồ án đơn giản này, **chọn embed** để code dễ hiểu và lịch sử đơn độc lập.

### 2.4. Order schema và sub-schema

```js
// orderItemSchema - sub-schema cho từng item (không có _id riêng)
const orderItemSchema = new mongoose.Schema({
  productId:  { type: String, required: true },
  name:       { type: String, required: true },
  description: { type: String },
  price:      { type: Number, required: true },
  imageUrl:   { type: String },
  quantity:   { type: Number, required: true, min: 1 },
  subtotal:   { type: Number, required: true },
}, { _id: false });   // không tạo _id cho sub-doc

// orderSchema
const orderSchema = new mongoose.Schema({
  userId:     { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  items:      [orderItemSchema],   // Array of sub-doc
  totalPrice: { type: Number, required: true, min: 0 },
  itemCount:  { type: Number, default: 0 },
  status:     { type: String, enum: ['pending', 'completed', 'cancelled'], default: 'completed' },
}, { timestamps: true });

// Index để query sắp xếp nhanh
orderSchema.index({ createdAt: -1 });
```

**Chi tiết**:
- `{ _id: false }`: mỗi sub-document trong array KHÔNG có `_id` riêng.
- `ref: 'User'`: mối quan hệ với collection `users` (tham chiếu).
- `enum: [...]`: chỉ cho phép 1 trong 3 giá trị.

---

## 3. GET /api/orders - Lấy đơn của user

```js
const getAllOrders = async (req, res, next) => {
  try {
    const orders = await Order.find({ userId: req.user.id })
      .sort({ createdAt: -1 });  // Mới nhất trước

    res.json({
      success: true,
      count: orders.length,
      data: { orders },
    });
  } catch (err) {
    next(err);
  }
};
```

**Quan trọng**: filter theo `userId: req.user.id` để MỖI USER chỉ thấy đơn của mình.

---

## 4. GET /api/orders/revenue - Tính doanh thu (Aggregation)

### 4.1. Aggregation Pipeline là gì?

MongoDB Aggregation = cách xử lý dữ liệu phức tạp (nhóm, đếm, tính tổng, ...) trực tiếp trong DB.

```js
db.orders.aggregate([
  { $match: { status: 'completed' } },      // Stage 1: filter
  { $group: {                               // Stage 2: nhóm
    _id: null,
    total: { $sum: '$totalPrice' },
    count: { $sum: 1 },
  }},
]);
```

**Các stage thường dùng:**
- `$match`: filter (giống `WHERE`).
- `$group`: gom nhóm, tính tổng (giống `GROUP BY`).
- `$sort`: sắp xếp.
- `$project`: chỉ chọn 1 số field.

### 4.2. Code chi tiết

```js
const getRevenue = async (req, res, next) => {
  try {
    // 1. Lấy query params
    const { type, date, month, year } = req.query;

    // 2. Build match stage
    const matchStage = {
      userId: new mongoose.Types.ObjectId(req.user.id),
      status: 'completed',
    };

    if (type === 'day' && date) {
      // Lọc từ 0h ngày đó đến trước 0h ngày hôm sau
      const start = new Date(date);
      const end = new Date(start);
      end.setDate(end.getDate() + 1);
      matchStage.createdAt = { $gte: start, $lt: end };
    } else if (type === 'month' && month) {
      // Format month: "2026-07"
      const [y, m] = month.split('-').map(Number);
      matchStage.createdAt = {
        $gte: new Date(y, m - 1, 1),
        $lt: new Date(y, m, 1),
      };
    } else if (type === 'year' && year) {
      matchStage.createdAt = {
        $gte: new Date(Number(year), 0, 1),
        $lt: new Date(Number(year) + 1, 0, 1),
      };
    }

    // 3. Aggregation
    const result = await Order.aggregate([
      { $match: matchStage },
      {
        $group: {
          _id: null,
          totalRevenue: { $sum: '$totalPrice' },
          orderCount:   { $sum: 1 },
          totalItems:   { $sum: '$itemCount' },
        },
      },
    ]);

    const stats = result[0] || { totalRevenue: 0, orderCount: 0, totalItems: 0 };

    // 4. Lấy chi tiết các đơn để hiển thị
    const orders = await Order.find(matchStage).sort({ createdAt: -1 });

    // 5. Trả response
    res.json({
      success: true,
      data: {
        ...stats,
        orders,
      },
    });
  } catch (err) {
    next(err);
  }
};
```

### 4.3. Giải thích từng filter

#### Filter theo ngày

```js
const start = new Date('2026-07-01T00:00:00');
const end   = new Date('2026-07-01T00:00:00');
end.setDate(end.getDate() + 1);
// start = 2026-07-01 00:00:00
// end   = 2026-07-02 00:00:00

matchStage.createdAt = { $gte: start, $lt: end };
// → Lấy đơn từ 0h ngày 1/7 đến trước 0h ngày 2/7
```

#### Filter theo tháng

```js
const [y, m] = '2026-07'.split('-').map(Number);
// y = 2026, m = 7

matchStage.createdAt = {
  $gte: new Date(2026, 6, 1),    // tháng 7 = index 6 trong JS Date
  $lt:  new Date(2026, 7, 1),    // tháng 8
};
```

#### Filter theo năm

```js
matchStage.createdAt = {
  $gte: new Date(2026, 0, 1),    // 1/1/2026
  $lt:  new Date(2027, 0, 1),    // 1/1/2027
};
```

### 4.4. Kết quả aggregation

```js
const result = await Order.aggregate([
  { $match: matchStage },
  {
    $group: {
      _id: null,                       // gom tất cả thành 1 nhóm
      totalRevenue: { $sum: '$totalPrice' },
      orderCount:   { $sum: 1 },
      totalItems:   { $sum: '$itemCount' },
    },
  },
]);
```

**`$sum: 1`** đếm số lượng document (mỗi document đếm 1).

**`$sum: '$totalPrice'`** tính tổng giá trị của field `totalPrice`.

**`_id: null`** nghĩa là KHÔNG nhóm theo field nào cả → tất cả thành 1 nhóm duy nhất.

### 4.5. Xử lý kết quả rỗng

```js
const stats = result[0] || { totalRevenue: 0, orderCount: 0, totalItems: 0 };
```

Nếu DB rỗng (chưa có đơn nào), `result = []` → `result[0] = undefined` → fall back về object mặc định.

### 4.6. Tại sao không populate userId?

Do `/api/orders/revenue` chỉ trả thông tin thống kê + danh sách order, không cần thông tin user → không cần populate.

Nếu cần thêm thông tin user (vd: tên user hiện tại), Client đã có `AuthProvider.currentUser` rồi.

---

## 5. Toàn bộ luồng Checkout (kết hợp Flutter + Backend)

```
User nhấn "Thanh toán" trong CartScreen
   │
   ▼
Flutter: gọi OrderProvider.createOrder(items, totalPrice)
   │
   ▼
Flutter: DatabaseService.createOrder() build JSON
   │
   ▼
Flutter: ApiClient.post('/orders', body)
        + header Authorization: Bearer <token>
   │
   ▼
Backend: orderRoutes match POST /orders
   │
   ▼
Backend: middleware protect verify JWT
        → req.user = user
   │
   ▼
Backend: orderController.createOrder(req, res)
   │
   ▼
Backend: Order.create({ userId, items, totalPrice, itemCount })
        → Mongoose insert document vào collection "orders"
   │
   ▼
Backend: res.json({ success: true, data: { order } })
   │
   ▼
Flutter: response trả về → clear cart → reload orders
   │
   ▼
UI: SnackBar "Thanh toán thành công!"
```

---

## 6. Index quan trọng

```js
orderSchema.index({ createdAt: -1 });
```

Index giúp query `find().sort({ createdAt: -1 })` NHANH, kể cả khi collection có hàng triệu documents.

Đây là compound-friendly index:
- Filter theo `userId` → nhanh.
- Filter theo `createdAt` → nhanh.
- Sort theo `createdAt` → nhanh.

---

## 7. Routes summary

```js
// orderRoutes.js
router.post('/',          protect, createOrder);   // Tạo đơn
router.get('/',           protect, getAllOrders);  // Lấy đơn user
router.get('/revenue',    protect, getRevenue);    // Tính doanh thu

// ⚠ Thứ tự: /revenue phải ĐẶT TRƯỚC /:id
// Vì Express match theo thứ tự khai báo
```

---

## 8. Lỗi thường gặp

| Lỗi | Nguyên nhân | Cách sửa |
|---|---|---|
| 400 "Giỏ hàng trống" | items rỗng hoặc không phải array | Client phải chọn SP trước |
| CastError userId | req.user.id không phải ObjectId | Bọc trong `new mongoose.Types.ObjectId(...)` |
| 401 Unauthorized | Token hết hạn | Client login lại |
| Total sai | Client tính sai, không match server | Client & server cùng tính từ items |
