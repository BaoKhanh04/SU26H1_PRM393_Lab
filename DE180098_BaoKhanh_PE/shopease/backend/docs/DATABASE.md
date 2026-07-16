# Backend - Database (MongoDB)

> File này giải thích cách backend kết nối MongoDB và định nghĩa các Schema (collection).

---

## 1. Kết nối MongoDB Atlas

### 1.1. File: `src/config/database.js`

```js
const mongoose = require('mongoose');

const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI);
    console.log(`✅ MongoDB đã kết nối: ${conn.connection.host}`);
  } catch (error) {
    console.error(`❌ Lỗi kết nối MongoDB: ${error.message}`);
    process.exit(1);  // Thoát app
  }
};

module.exports = connectDB;
```

### 1.2. Cách hoạt động

```
server.js
   │
   ├─ require('dotenv').config()  → đọc .env
   │     → process.env.MONGODB_URI = "mongodb+srv://..."
   │
   ├─ await connectDB()  → gọi connectDB
   │     → mongoose.connect(MONGODB_URI)
   │     → Mongoose thực hiện handshake với MongoDB Atlas
   │     → Trả về connection object
   │
   └─ app.listen(3000)
```

### 1.3. Connection string format

```
mongodb+srv://<user>:<password>@<cluster>.xxxxx.mongodb.net/<database>?<options>
```

Ví dụ:
```
mongodb+srv://admin:mySecretPwd@shopease-cluster.abc123.mongodb.net/shopease?retryWrites=true&w=majority
```

**Các thành phần:**
- `mongodb+srv://` - protocol (SRV record).
- `admin:mySecretPwd` - user:password.
- `shopease-cluster.abc123.mongodb.net` - cluster host.
- `/shopease` - tên database sẽ dùng.
- `?retryWrites=true&w=majority` - options (retry khi fail, write majority).

### 1.4. Cấu hình trong `.env`

```bash
MONGODB_URI=mongodb+srv://admin:password@cluster.xxxxx.mongodb.net/shopease?retryWrites=true&w=majority
```

### 1.5. Khi nào gọi connectDB?

Trong `server.js`:
```js
const connectDB = require('./config/database');

// Phải await trước khi listen
await connectDB();
app.listen(3000);
```

Nếu Mongoose lỗi → in error và `process.exit(1)` → server không start.

---

## 2. Mongoose và Schema

### 2.1. Mongoose là gì?

Mongoose là **ODM (Object Document Mapper)** - thư viện giúp Node.js tương tác với MongoDB dễ dàng hơn:

- Định nghĩa **Schema** (cấu trúc document).
- Validate dữ liệu.
- Cung cấp API đơn giản: `Model.find()`, `Model.create()`, ...
- Tự quản lý kết nối.

### 2.2. So sánh dùng Mongoose vs MongoDB driver thuần

```js
// MongoDB driver thuần - tốn nhiều code
const result = await db.collection('users').findOne({ email: 'a@b.com' });

// Mongoose - ngắn gọn
const user = await User.findOne({ email: 'a@b.com' });
```

### 2.3. Schema là gì?

Schema = cấu trúc document trong collection:

```js
const userSchema = new mongoose.Schema({
  fullName: { type: String, required: true, minlength: 2 },
  email:    { type: String, required: true, unique: true },
  password: { type: String, required: true, minlength: 6, select: false },
}, { timestamps: true });
```

→ Tất cả document trong collection `users` sẽ theo cấu trúc này.

### 2.4. Các field type

```js
type: String
type: Number
type: Boolean
type: Date
type: ObjectId         // tham chiếu collection khác
type: [String]         // array of String
type: mongoose.Schema.Types.Mixed   // bất kỳ (default)
```

---

## 3. Schema User (`models/User.js`)

### 3.1. Code đầy đủ

```js
const mongoose = require('mongoose');

const userSchema = new mongoose.Schema({
  fullName: {
    type: String,
    required: true,
    trim: true,
    minlength: 2,
  },
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true,
    match: [/^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/, 'Email không đúng định dạng'],
  },
  password: {
    type: String,
    required: true,
    minlength: 6,
    select: false,        // KHÔNG trả về khi query thường
  },
  createdAt: { type: Date, default: Date.now },
}, { timestamps: true });

// Loại bỏ password khi toJSON
userSchema.set('toJSON', {
  transform: (doc, ret) => {
    delete ret.password;
    return ret;
  },
});

module.exports = mongoose.model('User', userSchema);
```

### 3.2. Các điểm đáng chú ý

#### `unique: true`
- Tự tạo unique index trên field `email`.
- Nếu insert 2 document có email trùng → throw `MongoServerError` với `code: 11000`.

#### `select: false`
- Mặc định field password KHÔNG được trả về khi query.
- Để lấy password, dùng: `User.findOne({ email }).select('+password')`.

#### `timestamps: true`
- Tự động thêm 2 field vào document:
  - `createdAt` - thời điểm tạo.
  - `updatedAt` - thời điểm cập nhật cuối.

#### `toJSON` override
- Khi gọi `res.json({ user })`, Mongoose gọi `user.toJSON()`.
- `transform` hook sẽ xoá password + __v trước khi trả về client.

### 3.3. Ví dụ document

```json
{
  "_id": ObjectId("67abc..."),
  "fullName": "Nguyễn Văn A",
  "email": "a@example.com",
  "createdAt": ISODate("2026-07-01T..."),
  "updatedAt": ISODate("2026-07-01T..."),
  "__v": 0
}
```

> Password KHÔNG xuất hiện vì `select: false`.

### 3.4. Các thao tác thường dùng

```js
// CREATE
const user = await User.create({ fullName, email, password: hashed });

// READ
const user = await User.findById(id);
const user = await User.findOne({ email }).select('+password');
const users = await User.find();

// UPDATE
const user = await User.findByIdAndUpdate(id, { fullName: 'New name' }, { new: true });

// DELETE
await User.findByIdAndDelete(id);
```

---

## 4. Schema Product (`models/Product.js`)

### 4.1. Code đầy đủ

```js
const productSchema = new mongoose.Schema({
  name:        { type: String, required: true, trim: true },
  description: { type: String, default: '' },
  price:       { type: Number, required: true, min: 0 },
  imageUrl:    { type: String, default: 'placeholder' },
  brand:       { type: String, default: 'Khác' },
  category:    { type: String, default: 'Phụ kiện' },
  inStock:     { type: Boolean, default: true },
  rating:      { type: Number, default: 4.5, min: 0, max: 5 },
}, { timestamps: true });

// Index cho full-text search (tương lai)
productSchema.index({ name: 'text' });

module.exports = mongoose.model('Product', productSchema);
```

### 4.2. Đặc điểm

- **`required: true`**: bắt buộc phải có `name`, `price`.
- **`default: ''`**: nếu không truyền `description`, mặc định là chuỗi rỗng.
- **`min: 0`**: price không được âm.
- **`min: 0, max: 5`**: rating trong khoảng 0-5.
- **`index({ name: 'text' })`**: hỗ trợ text search (hiện không dùng).

### 4.3. Ví dụ document

```json
{
  "_id": ObjectId("67def..."),
  "name": "Laptop Asus Vivobook 15",
  "description": "Laptop văn phòng 15.6 inch...",
  "price": 15990000,
  "imageUrl": "https://picsum.photos/seed/laptop-asus-vivobook/600/400",
  "brand": "Asus",
  "category": "Laptop",
  "inStock": true,
  "rating": 4.5,
  "createdAt": ISODate("..."),
  "updatedAt": ISODate("...")
}
```

---

## 5. Schema Order (`models/Order.js`)

### 5.1. Code đầy đủ

```js
// Sub-schema cho từng item trong order
const orderItemSchema = new mongoose.Schema({
  productId:  { type: String, required: true },
  name:       { type: String, required: true },
  description: { type: String },
  price:      { type: Number, required: true },
  imageUrl:   { type: String },
  quantity:   { type: Number, required: true, min: 1 },
  subtotal:   { type: Number, required: true },
}, { _id: false });  // Không tạo _id riêng cho sub-doc

const orderSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
    index: true,    // Query theo userId nhanh
  },
  items: [orderItemSchema],     // Array of sub-doc
  totalPrice: {
    type: Number,
    required: true,
    min: 0,
  },
  itemCount: {
    type: Number,
    default: 0,
  },
  status: {
    type: String,
    enum: ['pending', 'completed', 'cancelled'],
    default: 'completed',
  },
}, { timestamps: true });

// Index cho sắp xếp theo thời gian
orderSchema.index({ createdAt: -1 });

module.exports = mongoose.model('Order', orderSchema);
```

### 5.2. Sub-schema `orderItemSchema`

```js
const orderItemSchema = new mongoose.Schema({ ... }, { _id: false });
```

- **Sub-schema** = schema con dùng trong mảng.
- **`{ _id: false }`**: mỗi sub-doc KHÔNG có `_id` riêng → database sạch hơn.

### 5.3. Quan hệ giữa Order và User

```js
userId: {
  type: mongoose.Schema.Types.ObjectId,
  ref: 'User',           // tham chiếu đến collection 'users'
}
```

- `userId` lưu `_id` của user tạo order.
- Có thể dùng `.populate('userId')` để lấy thông tin user đầy đủ.

ShopEase KHÔNG dùng populate cho order, vì:
- Order chỉ cần thông tin user qua `req.user.id` đã biết.
- Items được embed, không cần populate.

### 5.4. Ví dụ document

```json
{
  "_id": ObjectId("67ghi..."),
  "userId": ObjectId("67abc..."),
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
  "totalPrice": 18980000,
  "itemCount": 2,
  "status": "completed",
  "createdAt": ISODate("2026-07-01T..."),
  "updatedAt": ISODate("2026-07-01T...")
}
```

---

## 6. Index trong MongoDB

### 6.1. Index là gì?

Index trong MongoDB giống như "mục lục" trong sách - giúp tìm document nhanh hơn.

```js
// Chậm (scan toàn bộ)
db.users.find({ email: 'a@b.com' });

// Nhanh (dùng index)
userSchema.index({ email: 1 });  // tạo index
db.users.find({ email: 'a@b.com' });  // <-- dùng index
```

### 6.2. Index tự động tạo

MongoDB tự tạo index cho:
- `_id` (primary key).
- Các field có `unique: true`.

### 6.3. Index thủ công trong ShopEase

```js
userSchema.index({ email: 1 });     // Tự động (do unique: true)
// productSchema.index({ name: 'text' });   // Cho full-text search
orderSchema.index({ createdAt: -1 });  // Sort nhanh
orderSchema.index({ userId: 1 });    // (Thêm) query đơn user nhanh
```

### 6.4. Trade-off

- Nhiều index = query nhanh.
- Nhưng insert/update chậm hơn (vì phải update index).
- Đừng index quá nhiều field không dùng.

---

## 7. Quan hệ giữa các collection

```
User (collection: users)
   │
   │ 1 user có N orders
   ▼
Order (collection: orders)
   │
   │ 1 order có N items
   │ items[] là EMBED (lưu trực tiếp)
   ▼
OrderItem (sub-document trong order)
```

```
   ┌──────────────────────────────────────┐
   │  users (collection)                  │
   │  - _id                               │
   │  - fullName                          │
   │  - email (unique)                    │
   │  - password (hash, select: false)   │
   │  - createdAt, updatedAt              │
   └──────────────────────────────────────┘
                ▲
                │ userId (ObjectId, ref)
                │
   ┌──────────────────────────────────────┐
   │  orders (collection)                 │
   │  - _id                               │
   │  - userId ───────────────────────┐   │
   │  - items[] (embed)               │   │
   │  - totalPrice, itemCount         │   │
   │  - status                        │   │
   │  - createdAt, updatedAt          ▼   │
   └──────────────────────────────────────┘
                    │
                    │ items[] chứa snapshot
                    ▼
   ┌──────────────────────────────────────┐
   │  products (collection)               │
   │  - _id                               │
   │  - name, description, price, ...     │
   └──────────────────────────────────────┘
                    ▲
                    │ Snapshot được copy
                    │ vào order.items[] lúc checkout
                    │
   ┌──────────────────────────────────────┐
   │  orders.items[] (sub-document)       │
   │  - productId (chỉ là string,        │
   │             không phải ObjectId)     │
   │  - name                             │
   │  - price (snapshot)                 │
   │  - quantity, subtotal               │
   └──────────────────────────────────────┘
```

**Quan hệ:** Một User có Nhiều Orders. Mỗi Order chứa N items, là snapshot của Products tại thời điểm checkout.

---

## 8. Validation

### 8.1. Validation tự động

Mongoose tự động validate khi `Model.create()`, `Model.save()`, `findByIdAndUpdate(..., { runValidators: true })`.

```js
// Validation fail → throw ValidationError
const product = await Product.create({});  // Thiếu name, price
// → Error: Product validation failed: name: Path `name` is required.
```

### 8.2. Validation trong controller

```js
if (err.name === 'ValidationError') {
  err.statusCode = 400;
}
next(err);
```

→ Trả 400 Bad Request.

### 8.3. Validation tầng Mongoose vs tầng controller

| Tầng | Ưu | Nhược |
|---|---|---|
| Mongoose Schema | Tự động, tập trung | Trả error generic |
| Controller | Tự do, message thân thiện | Phải viết tay |

→ Best practice: cả hai. Mongoose bảo vệ cuối cùng, Controller cho UX tốt.

---

## 9. Lỗi thường gặp

| Lỗi | Nguyên nhân | Cách sửa |
|---|---|---|
| `MongoServerError: E11000 duplicate key` | Email đã tồn tại | Bắt `err.code === 11000` |
| `ValidationError` | Thiếu field required hoặc sai type | Validate trước ở client |
| `CastError: Cast to ObjectId failed` | id sai format | Check id trước |
| `MongoServerSelectionError` | Không kết nối được MongoDB | Check MONGODB_URI + IP whitelist |
| Timeout kết nối | IP chưa whitelist | Whitelist IP trên Atlas |

---

## 10. Kết nối MongoDB Atlas (tóm tắt)

Chi tiết trong [`SETUP.md`](./SETUP.md), dưới đây là tóm tắt:

1. Tạo tài khoản Atlas → https://www.mongodb.com/cloud/atlas/register
2. Tạo cluster M0 FREE (Singapore gần VN).
3. Tạo database user (username + password).
4. Whitelist IP `0.0.0.0/0` (dev) hoặc IP cụ thể.
5. Copy connection string.
6. Paste vào `.env` ở `backend/`.
7. `npm install && npm run seed && npm start`.
