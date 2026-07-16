# databackup/

Thư mục này chứa công cụ **dump → seed** để thu thập dữ liệu sản phẩm
từ MongoDB và đẩy lại bất kỳ lúc nào.

## Cấu trúc file

| File | Vai trò |
|------|---------|
| `dumpProducts.js` | Bước 1 + 2: kết nối DB, truy vấn `products`, xuất `products.json`. |
| `generateSeed.js` | Bước 3: đọc `products.json`, sinh `seed-products.js` chạy được. |
| `seed.template.js` | Template cho file `seed-products.js` (có placeholder `__PLACEHOLDER_PRODUCTS_JSON__`). |
| `products.json` | Output của bước 1+2 (sinh tự động). |
| `seed-products.js` | Output của bước 3 (sinh tự động). |

## Quy trình 3 bước

```bash
cd backend

# Bước 1 + 2: dump dữ liệu hiện tại → products.json
node databackup/dumpProducts.js

# Bước 3: sinh seed-products.js từ products.json
node databackup/generateSeed.js
```

## Đẩy lại DB khi cần

```bash
cd backend

# Import an toàn — bỏ qua nếu _id đã tồn tại (không xoá data cũ)
node databackup/seed-products.js

# Import kèm xoá sạch products cũ
node databackup/seed-products.js --reset
```

## Lưu ý

- Cả 3 script đều đọc `MONGODB_URI` từ `backend/.env`.
- `dumpProducts.js` dùng `.lean()` để serialize sạch (bỏ qua Mongoose Document wrapper).
- `_id`, `createdAt`, `updatedAt` được chuyển về dạng string để JSON ổn định.
- Khi import lại, file sẽ giữ nguyên `_id` cũ để không vỡ các liên kết
  (orders, reviews, favorites...) nếu có tham chiếu.