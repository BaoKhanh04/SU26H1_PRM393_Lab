// ============================================================
// File: errorHandler.js (Middleware)
// Mô tả: Middleware xử lý lỗi tập trung cho toàn bộ backend.
//
// Tại sao cần middleware này?
// - Khi controller throw error hoặc gọi next(error), Express không biết
//   xử lý thế nào -> trả về HTML error mặc định (xấu).
// - Middleware này sẽ "bắt" mọi lỗi và trả về JSON đẹp cho client.
//
// Cách hoạt động:
// - Mỗi controller trong routes gọi next(err) hoặc throw err.
// - Lỗi được chuyển xuống middleware (đặt SAU CÙNG trong server.js).
// - Middleware này parse lỗi và trả về JSON chuẩn cho client.
// ============================================================

/**
 * Middleware errorHandler: xử lý mọi lỗi phát sinh trong ứng dụng.
 *
 * Express middleware có 4 tham số: (err, req, res, next).
 * Khi Express phát hiện middleware có 4 tham số, nó tự hiểu đây là
 * "error handling middleware".
 *
 * Cú pháp next(err) trong controller sẽ chuyển lỗi về đây.
 *
 * @param {Error} err - Đối tượng Error được throw/next từ controller.
 * @param {Object} req - Request.
 * @param {Object} res - Response.
 * @param {Function} next - Express next function (không dùng nhưng BẮT BUỘC có).
 */
// eslint-disable-next-line no-unused-vars
function errorHandler(err, req, res, next) {
  // Log lỗi ra console để developer thấy khi debug.
  console.error('❌ Lỗi:', err.message);

  // ============================================================
  // Xác định status code trả về:
  // - Nếu lỗi có statusCode (vd: 404, 400 do ta set) -> dùng nó.
  // - Nếu không có -> mặc định 500 Internal Server Error.
  // ============================================================
  const statusCode = err.statusCode || 500;

  // ============================================================
  // Trả về response JSON chuẩn cho client.
  // Format: { success, message, ...optional stack trace }
  // ============================================================
  res.status(statusCode).json({
    success: false,
    message: err.message || 'Lỗi server nội bộ.',
    // Chỉ trả về stack trace khi ở môi trường development.
    // Production nên ẩn stack trace để tránh lộ thông tin nội bộ.
    ...(process.env.NODE_ENV === 'development' && { stack: err.stack }),
  });
}

// Export middleware để server.js require().
module.exports = errorHandler;