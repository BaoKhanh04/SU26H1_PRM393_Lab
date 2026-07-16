# Backend - Luồng Product CRUD

> File này giải thích chi tiết luồng CRUD sản phẩm trong backend.

---

## 1. Tổng quan

Product là resource **PUBLIC cho GET** (ai cũng xem được) nhưng **CẦN AUTH cho POST/PUT/DELETE** (chỉ user đăng nhập mới sửa được).

```
GET  /api/products         → public
GET  /api/products/:id     → public
POST /api/products         → cần JWT
PUT  /api/products/:id     → cần JWT
DELETE /api/products/:id   → cần JWT
```

---

## 2. GET /api/products - Lấy danh sách

### 2.1. Sơ đồ luồng

```
Client                       productRoutes         productController      Mongoose         MongoDB
  │                              │                       │                   │               │
  │ GET /api/products?q=asus     │                       │                   │               │
  ├─────────────────────────────→│                       │                   │               │
  │                              │ getAllProducts()      │                   │               │
  │                              ├──────────────────────→│                   │               │
  │                              │                       │ Build filter + sort               │
  │                              │                       │ Product.find(filter).sort(sort)   │
  │                              │                       ├──────────────────→│               │
  │                              │                       │                   │ Query         │
  │                              │                       │←──────────────────┤               │
  │                              │                       │                   │               │
  │                              │                       │ if (length == 0 && !query) {      │
  │                              │                       │   insertMany(getSampleProducts)  │
  │                              │                       │   find() again                    │
  │                              │                       │ }                  │               │
  │                              │←──────────────────────┤                    │              │
  │ 200 + products[]             │                       │                   │               │
  │←─────────────────────────────┤                       │                   │               │
```

### 2.2. Code chi tiết

```js
const getAllProducts = async (req, res, next) => {
  try {
    // 1. Parse query params
    const { q, sort } = req.query;

    // 2. Build filter object
    const filter = {};
    if (q) {
      // Tìm theo tên (regex, không phân biệt hoa thường)
      filter.name = { $regex: q, $options: 'i' };
    }

    // 3. Build sort option
    let sortOption = { name: 1 }; // mặc định A→Z
    if (sort === 'price_asc') sortOption = { price: 1 };
    else if (sort === 'price_desc') sortOption = { price: -1 };

    // 4. Query database
    let products = await Product.find(filter).sort(sortOption);

    // 5. Auto-seed nếu DB rỗng (fallback 6 sản phẩm mẫu)
    if (products.length === 0 && Object.keys(filter).length === 0) {
      await Product.insertMany(getSampleProducts());
      products = await Product.find().sort(sortOption);
    }

    // 6. Trả response
    res.json({
      success: true,
      count: products.length,
      data: { products },
    });
  } catch (err) {
    next(err);
  }
};
```

### 2.3. Logic tìm kiếm

```js
filter.name = { $regex: q, $options: 'i' };
```

- `$regex`: tìm kiếm theo biểu thức chính quy (MongoDB tự động escape special chars).
- `$options: 'i'`: không phân biệt hoa/thường.

**Ví dụ:**
- `q=asus` → match `Asus Vivobook`, `asus zenfone`, ...
- `q=laptop+asus` → match `Laptop Asus` (regex dấu `+` được hiểu là ký tự `+`).

### 2.4. Logic sắp xếp

```js
let sortOption = { name: 1 };   // A → Z
if (sort === 'price_asc') sortOption = { price: 1 };   // tăng dần
if (sort === 'price_desc') sortOption = { price: -1 }; // giảm dần
```

MongoDB sort: `1` = tăng dần, `-1` = giảm dần.

### 2.5. Auto-seed (khi DB rỗng)

Khi chưa có sản phẩm nào (sau khi `npm run seed` chưa chạy), nếu user gọi GET /api/products:
- Backend insert 6 sản phẩm mẫu (mặc định).
- Sau đó query lại và trả về.

**Lưu ý**: Chỉ auto-seed khi DB thật sự rỗng, không áp dụng khi đang search (vì search rỗng là bình thường).

Đây chỉ là **fallback**. Để có data đầy đủ 24 sản phẩm, chạy `npm run seed` thật.

---

## 3. GET /api/products/:id - Lấy 1 sản phẩm

```js
const getProductById = async (req, res, next) => {
  try {
    const product = await Product.findById(req.params.id);

    if (!product) {
      const err = new Error('Không tìm thấy sản phẩm');
      err.statusCode = 404;
      throw err;
    }

    res.json({
      success: true,
      data: { product },
    });
  } catch (err) {
    next(err);
  }
};
```

Lưu ý: nếu `id` không phải ObjectId hợp lệ → Mongoose throw `CastError` → errorHandler trả 500. Có thể bắt riêng để trả 400.

---

## 4. POST /api/products - Tạo sản phẩm

### 4.1. Sơ đồ luồng

```
Client                  Middleware protect      productController      Mongoose
  │                            │                       │                   │
  │ POST /api/products         │                       │                   │
  ├───────────────────────────→│                       │                   │
  │ Authorization: Bearer xxx  │ Verify JWT            │                   │
  │                            ├─→ ok                   │                   │
  │                            │ next()                │                   │
  │                            ├──────────────────────→│                   │
  │ {name, price, ...}         │                       │ Validate input    │
  │                            │                       │ Product.create()  │
  │                            │                       ├──────────────────→│
  │                            │                       │                   │ Insert
  │                            │                       │←──────────────────┤
  │                            │←──────────────────────┤                   │
  │ 201 + product              │                       │                   │
  │←───────────────────────────┤                       │                   │
```

### 4.2. Code chi tiết

```js
const createProduct = async (req, res, next) => {
  try {
    const { name, description, price, imageUrl, brand, category } = req.body;

    // Validate cơ bản
    if (!name || price === undefined) {
      const err = new Error('Tên và giá là bắt buộc.');
      err.statusCode = 400;
      throw err;
    }

    if (typeof price !== 'number' || price < 0) {
      const err = new Error('Giá phải là số ≥ 0.');
      err.statusCode = 400;
      throw err;
    }

    // Tạo sản phẩm
    const product = await Product.create({
      name,
      description,
      price,
      imageUrl,
      brand,
      category,
    });

    res.status(201).json({
      success: true,
      message: 'Tạo sản phẩm thành công.',
      data: { product },
    });
  } catch (err) {
    // Mongoose ValidationError thì statusCode = 400
    if (err.name === 'ValidationError') {
      err.statusCode = 400;
    }
    next(err);
  }
};
```

---

## 5. PUT /api/products/:id - Sửa

```js
const updateProduct = async (req, res, next) => {
  try {
    const product = await Product.findByIdAndUpdate(
      req.params.id,
      req.body,          // chỉ update các field có trong body
      { new: true, runValidators: true }
    );

    if (!product) {
      const err = new Error('Không tìm thấy sản phẩm');
      err.statusCode = 404;
      throw err;
    }

    res.json({
      success: true,
      message: 'Cập nhật sản phẩm thành công.',
      data: { product },
    });
  } catch (err) {
    if (err.name === 'ValidationError') err.statusCode = 400;
    next(err);
  }
};
```

**Giải thích `findByIdAndUpdate`:**
- `req.body`: object chỉ chứa các field muốn update.
- `{ new: true }`: trả về document SAU khi update (mặc định trả về document cũ).
- `{ runValidators: true }`: chạy lại Schema validation (mặc định KHÔNG chạy khi update).

---

## 6. DELETE /api/products/:id - Xoá

```js
const deleteProduct = async (req, res, next) => {
  try {
    const product = await Product.findByIdAndDelete(req.params.id);

    if (!product) {
      const err = new Error('Không tìm thấy sản phẩm');
      err.statusCode = 404;
      throw err;
    }

    res.json({
      success: true,
      message: 'Xóa sản phẩm thành công.',
    });
  } catch (err) {
    next(err);
  }
};
```

`findByIdAndDelete`:
- Trả về document đã xoá, hoặc `null` nếu không tìm thấy.
- Nếu không tìm thấy → 404.

---

## 7. Mongoose Schema cho Product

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

productSchema.index({ name: 'text' });   // Index cho full-text search
```

### Index

MongoDB tự động tạo index cho `_id` và các field có `unique: true`. Trong shop, ta thêm:

```js
productSchema.index({ name: 'text' });
```

→ Hỗ trợ tìm kiếm full-text `Product.find({ $text: { $search: 'laptop' } })` (hiện tại API dùng regex thay vì text index).

---

## 8. Routes summary

Trong `productRoutes.js`:

```js
const router = express.Router();

router.get('/', getAllProducts);                     // GET
router.get('/:id', getProductById);                  // GET
router.post('/', protect, createProduct);            // POST + JWT
router.put('/:id', protect, updateProduct);          // PUT + JWT
router.delete('/:id', protect, deleteProduct);       // DELETE + JWT

module.exports = router;
```

**Thứ tự** quan trọng:
- `router.get('/', ...)` PHẢI ĐẶT TRƯỚC `router.get('/:id', ...)`.
- Vì nếu đặt `:id` trước, request `GET /api/products` sẽ match với `:id='` (id = '') trước.

---

## 9. Lỗi thường gặp

| Lỗi | Nguyên nhân | Cách sửa |
|---|---|---|
| 401 Unauthorized | Thiếu hoặc sai JWT | Client cần login lại |
| 404 Not Found | id không tồn tại | Kiểm tra lại id |
| 400 ValidationError | Thiếu field required | Validate phía client |
| CastError | id không phải ObjectId | Không gửi id rỗng |
| 500 Server Error | Lỗi Mongoose khác | Xem `err.message` trong dev |
