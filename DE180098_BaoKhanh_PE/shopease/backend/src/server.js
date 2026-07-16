// ============================================================
// File: server.js
// Mô tả: Điểm vào (entry point) của backend ShopEase.
// Khởi tạo Express app, kết nối MongoDB, đăng ký middleware và routes.
//
// Luồng hoạt động khi user chạy lệnh `npm start`:
//   1. Load các biến môi trường từ file .env (MONGODB_URI, JWT_SECRET, ...).
//   2. Tạo Express app.
//   3. Bật middleware: CORS, parse JSON body.
//   4. Mount các routes: /api/auth, /api/products, /api/orders.
//   5. Kết nối MongoDB (await connectDB()).
//   6. Listen port và đợi request từ Flutter.
// ============================================================

// Load các biến môi trường từ file .env vào process.env.
// Ví dụ: process.env.MONGODB_URI, process.env.JWT_SECRET.
// Nếu không có dotenv, phải set biến môi trường thủ công.
require('dotenv').config();

// Import Express - framework web phổ biến nhất Node.js.
const express = require('express');

// Import hàm kết nối MongoDB và middleware xử lý lỗi (đã viết ở file khác).
const connectDB = require('./config/database');
const errorHandler = require('./middleware/errorHandler');

// Tạo Express application. Đây là object trung tâm của backend.
const app = express();

// Đọc PORT từ .env, fallback 3000 nếu không có.
const PORT = process.env.PORT || 3000;

// ============================================================
// Cấu hình CORS (Cross-Origin Resource Sharing).
//
// Tại sao cần?
// - Flutter web chạy ở domain A (vd: localhost:8080).
// - Backend chạy ở domain B (vd: localhost:3000).
// - Trình duyệt chặn request cross-domain mặc định.
// - CORS cho phép Flutter web gọi API từ domain khác.
//
// Trong production nên chỉnh Access-Control-Allow-Origin
// thành domain cụ thể thay vì '*'.
// ============================================================
app.use((req, res, next) => {
  // Cho phép mọi origin (chỉ dùng cho dev).
  res.header('Access-Control-Allow-Origin', '*');
  // Cho phép các header tùy chỉnh: Authorization chứa JWT.
  res.header(
    'Access-Control-Allow-Headers',
    'Origin, X-Requested-With, Content-Type, Accept, Authorization'
  );
  // Cho phép các method HTTP cần dùng.
  res.header(
    'Access-Control-Allow-Methods',
    'GET, POST, PUT, DELETE, OPTIONS'
  );
  // Tiếp tục middleware kế tiếp.
  next();
});

// Parse JSON body của request thành object.
// Tăng limit lên 10MB để có thể nhận ảnh base64 trong tương lai.
app.use(express.json({ limit: '10mb' }));

// ============================================================
// Mount các Routes.
// Mỗi URL prefix sẽ được xử lý bởi router tương ứng.
// /api/auth/*        -> authRoutes.js
// /api/products/*    -> productRoutes.js
// /api/orders/*      -> orderRoutes.js
// ============================================================

// Route health-check: kiểm tra server có chạy không.
// Khi mở http://localhost:3000/ sẽ thấy response JSON bên dưới.
app.get('/', (req, res) => {
  res.json({
    success: true,
    message: 'API is running',
  });
});

// Mount các route con. Mỗi file router định nghĩa các endpoint cụ thể.
app.use('/api/auth', require('./routes/authRoutes'));
app.use('/api/products', require('./routes/productRoutes'));
app.use('/api/orders', require('./routes/orderRoutes'));
app.use('/api/reviews', require('./routes/reviewRoutes'));
app.use('/api/vouchers', require('./routes/voucherRoutes'));
app.use('/api/favorites', require('./routes/favoriteRoutes'));
app.use('/api/ai', require('./routes/aiRoutes'));

// ============================================================
// Middleware xử lý lỗi tập trung.
// Phải đặt SAU CÙNG - nó sẽ bắt mọi lỗi từ các route phía trên.
// ============================================================
app.use(errorHandler);

// ============================================================
// Hàm startServer: kết nối DB trước, sau đó mới listen.
// Lý do: Nếu DB lỗi, không nên cho server accept request.
// ============================================================
const startServer = async () => {
  // 1. Kết nối MongoDB. Throw error nếu không kết nối được.
  await connectDB();

  // 2. Sau khi DB OK, mới lắng nghe request.
  // Bind trên 0.0.0.0 để thiết bị khác mạng LAN, Android emulator, và Flutter
  // Web (chạy trên Chrome với cùng máy host) đều có thể kết nối.
  // Nếu chỉ dùng app.listen(PORT), Express mặc định bind trên
  // IPv6 '::' - có thể khiến một số môi trường (Flutter web qua 127.0.0.1)
  // không tới được.
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Server đang chạy ở port ${PORT}`);
    // 10.0.2.2 là địa chỉ localhost trong Android emulator trỏ về máy thật.
    console.log(`📱 Android emulator dùng: http://10.0.2.2:${PORT}`);
    console.log(`🌐 Trình duyệt dùng: http://localhost:${PORT}`);
  });
};

// Gọi hàm khởi động server.
startServer();