// ============================================================
// File: seed.template.js
// Mô tả: Template cho file seed-products.js sinh ra tự động.
//
// Chứa 1 placeholder __PLACEHOLDER_PRODUCTS_JSON__ sẽ được thay bằng
// JSON array của products khi generateSeed.js chạy.
//
// Tách riêng ra file này để:
//   - Không phải escape template literal trong template literal.
//   - Dễ đọc / chỉnh sửa output mong muốn.
//
// Lưu ý: file này KHÔNG chạy trực tiếp được. Hãy dùng generateSeed.js
// để sinh ra seed-products.js, rồi chạy file đó.
// ============================================================

require('dotenv').config({ path: require('path').join(__dirname, '..', '.env') });
const mongoose = require('mongoose');
const Product = require('../src/models/Product');

const RESET_MODE = process.argv.includes('--reset');
// DATA được parse từ chuỗi JSON — JSON.stringify đã an toàn escape mọi ký tự.
const DATA = JSON.parse('__PLACEHOLDER_PRODUCTS_JSON__');

async function main() {
  console.log('🔌 Đang kết nối MongoDB...');
  await mongoose.connect(process.env.MONGODB_URI);
  console.log('✅ Đã kết nối');

  if (RESET_MODE) {
    const deleted = await Product.deleteMany({});
    console.log(`🗑️  --reset: đã xoá ${deleted.deletedCount} sản phẩm cũ`);
  }

  let inserted = 0;
  let skipped = 0;

  for (const item of DATA) {
    const existing = item._id
      ? await Product.findById(item._id).lean()
      : null;
    if (existing) {
      skipped++;
      continue;
    }
    await Product.create(item);
    inserted++;
  }

  console.log(`✅ Import xong: ${inserted} mới / ${skipped} bỏ qua (trùng _id)`);
  const total = await Product.countDocuments();
  console.log(`📦 Tổng products trong DB: ${total}`);

  await mongoose.disconnect();
  console.log('👋 Đã ngắt kết nối.');
}

main().catch((err) => {
  console.error('❌ Lỗi:', err.message);
  process.exit(1);
});