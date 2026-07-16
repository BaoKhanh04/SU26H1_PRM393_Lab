// ============================================================
// File: database.js
// Mô tả: Hàm kết nối tới MongoDB Atlas thông qua Mongoose.
//
// Mongoose là ODM (Object Document Mapper) - thư viện phổ biến nhất
// để Node.js tương tác với MongoDB. Nó cung cấp:
// - Schema validation (đảm bảo dữ liệu đúng format).
// - Type casting (tự chuyển đổi kiểu dữ liệu).
// - Middleware (chạy code trước/sau khi lưu DB).
// ============================================================

// Import mongoose. Đã cài qua npm install.
const mongoose = require('mongoose');

/**
 * Hàm connectDB: kết nối ứng dụng với MongoDB Atlas.
 *
 * Luồng hoạt động:
 *   1. Đọc connection string từ biến môi trường MONGODB_URI (trong .env).
 *   2. Gọi mongoose.connect() - Mongoose sẽ tự quản lý connection pool.
 *   3. Nếu thành công: log ra host đã kết nối.
 *   4. Nếu thất bại: in lỗi và thoát tiến trình (process.exit(1)).
 *
 * Connection string có dạng:
 *   mongodb+srv://user:password@cluster.xxxxx.mongodb.net/shopease?retryWrites=true&w=majority
 */
const connectDB = async () => {
  try {
    // Gọi mongoose.connect với URI từ .env.
    // Mongoose 8.x không cần useNewUrlParser/useUnifiedTopology options nữa.
    const conn = await mongoose.connect(process.env.MONGODB_URI);

    // In ra console để developer xác nhận đã kết nối thành công.
    // conn.connection.host chứa tên host của cluster (vd: cluster0-shard-00-02.xxxxx.mongodb.net).
    console.log(`✅ MongoDB đã kết nối: ${conn.connection.host}`);
  } catch (error) {
    // Nếu có lỗi (sai password, sai cluster, mất mạng, ...):
    console.error(`❌ Lỗi kết nối MongoDB: ${error.message}`);
    // Thoát tiến trình với mã lỗi 1 (1 = thất bại theo chuẩn Unix).
    // Server sẽ không start nếu DB không kết nối được.
    process.exit(1);
  }
};

// Export hàm để server.js gọi.
module.exports = connectDB;