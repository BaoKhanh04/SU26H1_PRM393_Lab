// ============================================================
// File: generateSeed.js
// Mô tả: Bước 3 của quy trình backup data.
//
// Đọc file products.json (sinh ra bởi dumpProducts.js ở bước 1+2),
// điền vào seed.template.js để sinh ra seed-products.js có thể
// chạy độc lập để import lại vào MongoDB bất kỳ lúc nào.
//
// Cách chạy cả pipeline:
//   cd backend
//   node databackup/dumpProducts.js          # bước 1+2
//   node databackup/generateSeed.js          # bước 3
//
// Sau đó khi muốn đẩy lại DB:
//   node databackup/seed-products.js         # thêm mới, bỏ qua trùng
//   node databackup/seed-products.js --reset # xoá hết rồi import
// ============================================================

const fs = require('fs');
const path = require('path');

const INPUT_JSON = path.join(__dirname, 'products.json');
const TEMPLATE = path.join(__dirname, 'seed.template.js');
const OUTPUT_SEED = path.join(__dirname, 'seed-products.js');
const PLACEHOLDER = '__PLACEHOLDER_PRODUCTS_JSON__';

function readData() {
  if (!fs.existsSync(INPUT_JSON)) {
    throw new Error(
      `Không tìm thấy ${INPUT_JSON}. Hãy chạy dumpProducts.js trước.`,
    );
  }
  return JSON.parse(fs.readFileSync(INPUT_JSON, 'utf-8'));
}

function main() {
  console.log('📂 [3/3] Đọc products.json...');
  const products = readData();
  console.log(`   Tìm thấy ${products.length} sản phẩm.`);

  if (!fs.existsSync(TEMPLATE)) {
    throw new Error(`Không tìm thấy template ${TEMPLATE}`);
  }
  let template = fs.readFileSync(TEMPLATE, 'utf-8');

  // Chèn JSON vào placeholder. JSON.stringify đã có escape an toàn
  // cho mọi ký tự đặc biệt (nháy, newline, unicode).
  // Dùng dạng 1 dòng để placeholder nằm gọn trong JSON.parse('...')
  // — tránh vỡ syntax khi nhiều dòng JSON nằm trong assignment.
  const productsLiteral = JSON.stringify(products);
  if (!template.includes(PLACEHOLDER)) {
    throw new Error(`Template thiếu placeholder ${PLACEHOLDER}`);
  }
  // Dùng replaceAll để thay tất cả occurrence (có 2 chỗ: 1 comment + 1 dòng code).
  template = template.replaceAll(PLACEHOLDER, productsLiteral);

  console.log('🛠️  Đang sinh seed-products.js...');
  fs.writeFileSync(OUTPUT_SEED, template, 'utf-8');

  console.log(`✅ Đã sinh file: ${OUTPUT_SEED}`);
  console.log('');
  console.log('▶ Bước tiếp theo (khi muốn đẩy lại DB):');
  console.log('   node databackup/seed-products.js          # thêm mới, bỏ qua trùng');
  console.log('   node databackup/seed-products.js --reset  # xoá cũ rồi import');
}

try {
  main();
} catch (err) {
  console.error('❌ Lỗi:', err.message);
  process.exit(1);
}