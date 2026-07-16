// ============================================================
// File: seedData.js
// Mô tả: Script seed dữ liệu mẫu vào MongoDB Atlas.
//
// Cách chạy:  npm run seed
//   (xem script "seed" trong package.json)
//
// Script này sẽ:
//   1. Kết nối MongoDB Atlas (dùng MONGODB_URI trong .env).
//   2. Xoá sạch dữ liệu cũ trong 3 collection: users, products, orders.
//   3. Tạo 2 user mẫu (admin + customer).
//   4. Tạo 10 sản phẩm gồm 5 laptop + 5 phụ kiện.
//   5. In thống kê sau khi seed xong.
//
// Lưu ý: file này tách riêng khỏi server.js để:
//   - Chạy độc lập, không cần start server.
//   - Có thể chạy lại nhiều lần (xoá cũ + tạo mới).
// ============================================================

// Load .env để đọc MONGODB_URI.
require('dotenv').config();

const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

// Import Models.
const User = require('../models/User');
const Product = require('../models/Product');
const Order = require('../models/Order');
const Voucher = require('../models/Voucher');

// ============================================================
// Mảng VOUCHER mẫu.
// Mỗi voucher: code, type, value, minOrderValue, expiryDate, ...
// ============================================================
const vouchers = [
  {
    code: 'WELCOME10',
    description: 'Giảm 10% cho đơn hàng đầu tiên',
    type: 'percent',
    value: 10,
    minOrderValue: 0,
    maxDiscount: 500000,
    expiryDate: new Date(Date.now() + 90 * 24 * 60 * 60 * 1000), // 90 ngày.
  },
  {
    code: 'SAVE200K',
    description: 'Giảm ngay 200.000đ cho đơn từ 5 triệu',
    type: 'fixed',
    value: 200000,
    minOrderValue: 5000000,
    expiryDate: new Date(Date.now() + 60 * 24 * 60 * 60 * 1000),
  },
  {
    code: 'SALE20',
    description: 'Giảm 20% tối đa 1 triệu',
    type: 'percent',
    value: 20,
    minOrderValue: 10000000,
    maxDiscount: 1000000,
    expiryDate: new Date(Date.now() + 30 * 24 * 60 * 60 * 1000),
  },
];

// ============================================================
// Mảng USER mẫu.
// Mỗi user: fullName, email, password (sẽ hash bằng bcrypt).
// ============================================================
const users = [
  {
    fullName: 'Nguyễn Văn Admin',
    email: 'admin@shopease.com',
    password: 'admin123',
  },
  {
    fullName: 'Trần Thị Khách Hàng',
    email: 'customer@shopease.com',
    password: '123456',
  },
];

// ============================================================
// Hàm tiện ích: tạo mô tả từ các thông số kỹ thuật.
//
// Nhận vào 1 object chứa các field kỹ thuật (cpuOrChip, ramOrMemory,
// storage, ...) -> trả về chuỗi mô tả tiếng Việt có dấu, đọc tự nhiên.
// ============================================================
const buildDescription = (p) => {
  const parts = [];
  parts.push(`${p.name} - ${p.brand} chính hãng.`);

  if (p.cpuOrChip) parts.push(`Vi xử lý: ${p.cpuOrChip}.`);
  if (p.gpuOrDriver) parts.push(`Đồ hoạ / driver: ${p.gpuOrDriver}.`);
  if (p.ramOrMemory) parts.push(`RAM: ${p.ramOrMemory}.`);
  if (p.storage) parts.push(`Bộ nhớ: ${p.storage}.`);
  if (p.displayOrSpec) parts.push(`Màn hình / thông số: ${p.displayOrSpec}.`);
  if (p.osOrConnection) {
    parts.push(`Hệ điều hành / kết nối: ${p.osOrConnection}.`);
  }
  if (p.weight) parts.push(`Trọng lượng: ${p.weight}.`);
  if (p.warranty) parts.push(`Bảo hành: ${p.warranty}.`);

  parts.push('Sản phẩm phân phối chính hãng tại ShopEase.');
  return parts.join(' ');
};

// ============================================================
// Mảng PRODUCT mẫu - LAPTOP & PHỤ KIỆN.
//
// Cấu trúc mỗi sản phẩm:
//   - name, brand, category, price: thông tin cơ bản.
//   - cpuOrChip, gpuOrDriver, ramOrMemory, storage: cấu hình chính.
//   - displayOrSpec, osOrConnection: màn hình / hệ điều hành / kết nối.
//   - weight, warranty: trọng lượng và bảo hành.
//   - description: tự sinh từ các thông số ở trên (buildDescription).
//
// imageUrl dùng link Google từ danh sách bạn cung cấp.
// ============================================================
const productSeeds = [
  // ============================================================
  // LAPTOP (5 sản phẩm)
  // ============================================================
  {
    name: 'ASUS ROG Strix G16',
    category: 'Laptop',
    brand: 'ASUS',
    price: 34990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRhWLZefrxDni0J4FJwxUKAD5rKFi3ytw0aFSjszKFx-A&s=10',
    cpuOrChip: 'Intel Core i9-13980HX',
    gpuOrDriver: 'NVIDIA RTX 4070 8GB',
    ramOrMemory: '32GB DDR5',
    storage: '1TB SSD NVMe',
    displayOrSpec: '16 inch FHD+ 165Hz',
    osOrConnection: 'Windows 11',
    weight: '2.5kg',
    warranty: '24 tháng',
    inStock: true,
    rating: 4.8,
  },
  {
    name: 'MacBook Pro 14 M3 Pro',
    category: 'Laptop',
    brand: 'Apple',
    price: 44990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQ3VnMAvlrH_0z_jc0_UmM-ipY3T4IKbD9QeNCHYM9t1w&s=10',
    cpuOrChip: 'Apple M3 Pro',
    gpuOrDriver: '14-core GPU',
    ramOrMemory: '18GB Unified Memory',
    storage: '512GB SSD',
    displayOrSpec: '14.2 inch Liquid Retina XDR',
    osOrConnection: 'macOS',
    weight: '1.55kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.9,
  },
  {
    name: 'Dell XPS 13 Plus',
    category: 'Laptop',
    brand: 'Dell',
    price: 32990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSqttCYUKB_Falq05SYvODII1zWZ-7oQjG0d_Y6vBvQ2Q&s=10',
    cpuOrChip: 'Intel Core i7-1360P',
    gpuOrDriver: 'Intel Iris Xe',
    ramOrMemory: '16GB LPDDR5',
    storage: '512GB SSD',
    displayOrSpec: '13.4 inch OLED',
    osOrConnection: 'Windows 11',
    weight: '1.26kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.7,
  },
  {
    name: 'HP Spectre x360 14',
    category: 'Laptop',
    brand: 'HP',
    price: 37990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTHO-eh_OTihAG-vnN3UvcYTlwHogRZwodbQoHmdWnu7g&s=10',
    cpuOrChip: 'Intel Core Ultra 7',
    gpuOrDriver: 'Intel Arc',
    ramOrMemory: '32GB RAM',
    storage: '1TB SSD',
    displayOrSpec: '14 inch OLED Touch',
    osOrConnection: 'Windows 11',
    weight: '1.44kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.7,
  },
  {
    name: 'Lenovo Legion Pro 5',
    category: 'Laptop',
    brand: 'Lenovo',
    price: 38990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTMJuiVxQEV8UE92gKrvDdMtS7n5CdB5FJGnCw5Jbl3_A&s',
    cpuOrChip: 'Ryzen 9 7945HX',
    gpuOrDriver: 'RTX 4070',
    ramOrMemory: '32GB DDR5',
    storage: '1TB SSD',
    displayOrSpec: '16 inch 240Hz',
    osOrConnection: 'Windows 11',
    weight: '2.5kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.6,
  },

  // ============================================================
  // PHỤ KIỆN (5 sản phẩm)
  // ============================================================
  {
    name: 'Sony WH-1000XM5',
    category: 'Tai nghe',
    brand: 'Sony',
    price: 8990000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSqTz5FmQ_WcK4x7uuD7Lab9IAgd66uex_uiQVvVrPO9w&s',
    cpuOrChip: 'Bluetooth 5.2',
    gpuOrDriver: '',
    ramOrMemory: '',
    storage: '',
    displayOrSpec: '40mm Driver',
    osOrConnection: '',
    weight: '0.25kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.9,
  },
  {
    name: 'Logitech MX Keys S',
    category: 'Bàn phím',
    brand: 'Logitech',
    price: 2690000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcS57ckiUVC5701IsBdxGWagn8bBqQpwwUXMzfpSWoB1kQ&s=10',
    cpuOrChip: 'Bluetooth',
    gpuOrDriver: '',
    ramOrMemory: '',
    storage: 'Pin 5 tháng',
    displayOrSpec: 'Full size',
    osOrConnection: 'Windows/macOS',
    weight: '0.81kg',
    warranty: '12 tháng',
    inStock: true,
    rating: 4.7,
  },
  {
    name: 'Kingston Fury Beast 16GB DDR5',
    category: 'RAM',
    brand: 'Kingston',
    price: 1390000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTtQ5QkhiLvNilnZM2N6gS4mTiUerv6t7cc2rGRR-k1CQ&s=10',
    cpuOrChip: '',
    gpuOrDriver: '',
    ramOrMemory: '16GB DDR5 5200MHz',
    storage: '',
    displayOrSpec: '',
    osOrConnection: '',
    weight: '0.05kg',
    warranty: '36 tháng',
    inStock: true,
    rating: 4.8,
  },
  {
    name: 'Samsung 990 Pro 1TB',
    category: 'Ổ cứng SSD',
    brand: 'Samsung',
    price: 2790000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRm3ZKNjiCX2A4IuFmK0jHmurNPu6YbuoLjq7f1s_cgQA&s=10',
    cpuOrChip: 'PCIe 4.0 NVMe',
    gpuOrDriver: '',
    ramOrMemory: '',
    storage: '1TB',
    displayOrSpec: '',
    osOrConnection: '',
    weight: '0.09kg',
    warranty: '60 tháng',
    inStock: true,
    rating: 4.9,
  },
  {
    name: 'Anker 100W GaN Charger',
    category: 'Sạc laptop',
    brand: 'Anker',
    price: 1590000,
    imageUrl:
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRtBlZefYzzZq26unhidAslpMAwPqLmKL8kyFHgg-NjHQ&s=10',
    cpuOrChip: 'GaN II',
    gpuOrDriver: '',
    ramOrMemory: '',
    storage: 'USB-C PD 100W',
    displayOrSpec: '',
    osOrConnection: '',
    weight: '0.2kg',
    warranty: '18 tháng',
    inStock: true,
    rating: 4.7,
  },
];

// Sinh ra mảng products cuối cùng (đã có description tự động).
const products = productSeeds.map((p) => ({
  ...p,
  description: buildDescription(p),
}));

// ============================================================
// Hàm seed() - toàn bộ logic seed.
// ============================================================
const seed = async () => {
  try {
    // ============================================================
    // Bước 1: Kết nối MongoDB.
    // ============================================================
    console.log('🔌 Đang kết nối MongoDB...');
    await mongoose.connect(process.env.MONGODB_URI);
    console.log('✅ Đã kết nối MongoDB.');

    // ============================================================
    // Bước 2: Xoá sạch dữ liệu cũ.
    // ============================================================
    console.log('🗑️  Đang xoá dữ liệu cũ...');
    await User.deleteMany({});
    await Product.deleteMany({});
    await Order.deleteMany({});
    await Voucher.deleteMany({});
    console.log('✅ Đã xoá xong.');

    // ============================================================
    // Bước 3: Tạo user mẫu.
    // ============================================================
    console.log('👤 Đang tạo user mẫu...');
    const hashedUsers = await Promise.all(
      users.map(async (u) => ({
        fullName: u.fullName,
        email: u.email,
        password: await bcrypt.hash(u.password, 10),
      })),
    );
    const createdUsers = await User.insertMany(hashedUsers);
    console.log(`✅ Đã tạo ${createdUsers.length} user.`);

    // ============================================================
    // Bước 4: Tạo sản phẩm mẫu.
    // ============================================================
    console.log('📦 Đang tạo sản phẩm mẫu...');
    const createdProducts = await Product.insertMany(products);
    console.log(`✅ Đã tạo ${createdProducts.length} sản phẩm.`);

    // Bước 4b: Tạo voucher mẫu.
    console.log('🎟️  Đang tạo voucher mẫu...');
    const createdVouchers = await Voucher.insertMany(vouchers);
    console.log(`✅ Đã tạo ${createdVouchers.length} voucher.`);

    // ============================================================
    // Bước 5: In thống kê.
    // ============================================================
    console.log('\n========================================');
    console.log('🎉 SEED HOÀN TẤT!');
    console.log('========================================');
    console.log(`👤 Users:    ${createdUsers.length}`);
    console.log(`📦 Products: ${createdProducts.length}`);
    console.log(`📋 Orders:   0 (tạo khi user checkout)`);
    console.log('========================================');
    console.log('\n📋 Tài khoản mẫu:');
    console.log('   Admin:    admin@shopease.com / admin123');
    console.log('   Customer: customer@shopease.com / 123456');
    console.log('========================================\n');
  } catch (error) {
    console.error('❌ Lỗi khi seed:', error.message);
    process.exit(1);
  } finally {
    await mongoose.connection.close();
    console.log('🔌 Đã đóng kết nối MongoDB.');
    process.exit(0);
  }
};

// Gọi hàm seed.
seed();