// ============================================================
// File: dumpProducts.js
// Mô tả: Bước 1 + 2 của quy trình backup data.
//
// Bước 1: Kết nối MongoDB Atlas (dùng MONGODB_URI trong .env).
// Bước 2: Truy vấn toàn bộ collection "products", lưu ra file JSON.
//
// Kết quả: sinh file products.json trong cùng thư mục databackup/,
//          dùng làm input cho bước 3 (generateSeed.js).
//
// Cách chạy:
//   cd backend
//   node databackup/dumpProducts.js
// ============================================================

const fs = require('fs');
const path = require('path');
require('dotenv').config({ path: path.join(__dirname, '..', '.env') });

const mongoose = require('mongoose');
const Product = require('../src/models/Product');

const OUTPUT_FILE = path.join(__dirname, 'products.json');

async function main() {
  console.log('🔌 [1/2] Đang kết nối MongoDB...');
  await mongoose.connect(process.env.MONGODB_URI);
  console.log('✅ Đã kết nối:', mongoose.connection.host);

  console.log('🔍 [2/2] Đang truy vấn collection "products"...');
  // .lean() trả về plain object (không phải Mongoose Document) để serialize JSON sạch.
  const products = await Product.find({}).lean();

  // Chuẩn hoá ObjectId + Date về string để JSON an toàn.
  const serialized = products.map((p) => ({
    ...p,
    _id: p._id ? String(p._id) : undefined,
    createdAt: p.createdAt instanceof Date ? p.createdAt.toISOString() : p.createdAt,
    updatedAt: p.updatedAt instanceof Date ? p.updatedAt.toISOString() : p.updatedAt,
  }));

  fs.writeFileSync(
    OUTPUT_FILE,
    JSON.stringify(serialized, null, 2),
    'utf-8',
  );

  console.log(`✅ Đã xuất ${serialized.length} sản phẩm → ${OUTPUT_FILE}`);
  console.log('📊 Thống kê:');
  const byCat = serialized.reduce((acc, p) => {
    acc[p.category] = (acc[p.category] || 0) + 1;
    return acc;
  }, {});
  Object.entries(byCat).forEach(([cat, n]) =>
    console.log(`   - ${cat}: ${n}`),
  );

  await mongoose.disconnect();
  console.log('👋 Đã ngắt kết nối.');
}

main().catch((err) => {
  console.error('❌ Lỗi:', err.message);
  process.exit(1);
});