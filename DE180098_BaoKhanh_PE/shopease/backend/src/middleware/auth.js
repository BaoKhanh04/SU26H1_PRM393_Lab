// ============================================================
// File: auth.js (Middleware)
// Mô tả: Middleware xác thực JWT (JSON Web Token).
// Đây là "bảo vệ cửa" cho các route yêu cầu đăng nhập.
//
// Cách hoạt động:
//   1. Đọc token từ header "Authorization: Bearer <token>".
//   2. Verify token có hợp lệ không (chữ ký đúng + chưa hết hạn).
//   3. Tìm user trong DB theo id trong token.
//   4. Gắn user vào req.user để controller phía sau dùng.
//   5. Nếu lỗi bất kỳ bước nào -> trả 401 Unauthorized.
//
// Cách dùng trong routes:
//   router.get('/profile', protect, controller.someFunction);
// ============================================================

// Import thư viện jsonwebtoken để ký/verify JWT.
const jwt = require('jsonwebtoken');

// Import Model User để query user từ DB.
const User = require('../models/User');

/**
 * Middleware protect: bảo vệ các route cần xác thực.
 *
 * @param {Object} req - Request object từ Express.
 * @param {Object} res - Response object để trả về cho client.
 * @param {Function} next - Hàm next() để chuyển sang middleware/controller tiếp theo.
 */
const protect = async (req, res, next) => {
  try {
    // ============================================================
    // Bước 1: Lấy token từ header Authorization.
    // Frontend gửi:  Authorization: Bearer eyJhbGci...
    // Ta cần tách phần "Bearer " để lấy được token phía sau.
    // ============================================================
    let token;

    // Kiểm tra header tồn tại và bắt đầu bằng "Bearer".
    if (
      req.headers.authorization &&
      req.headers.authorization.startsWith('Bearer')
    ) {
      // Tách chuỗi bằng dấu cách, lấy phần tử thứ [1] (sau "Bearer").
      // Ví dụ: "Bearer abc123" -> ["Bearer", "abc123"] -> lấy "abc123".
      token = req.headers.authorization.split(' ')[1];
    }

    // ============================================================
    // Bước 2: Nếu không có token -> trả lỗi 401.
    // ============================================================
    if (!token) {
      return res.status(401).json({
        success: false,
        message: 'Vui lòng đăng nhập để tiếp tục.',
      });
    }

    // ============================================================
    // Bước 3: Verify token.
    // jwt.verify(token, secret) sẽ:
    //   - Giải mã token.
    //   - Kiểm tra chữ ký (đảm bảo token do server ký, không bị sửa).
    //   - Kiểm tra hạn (exp).
    // Nếu token hết hạn hoặc sai chữ ký -> throw error.
    //
    // Payload sau khi verify chứa các field đã ký lúc login, ví dụ:
    //   { id: '67abc...', iat: 1234567890, exp: 1235678900 }
    // ============================================================
    const decoded = jwt.verify(token, process.env.JWT_SECRET);

    // ============================================================
    // Bước 4: Tìm user trong DB theo id trong payload.
    // Nếu user đã bị xóa (không tìm thấy) -> token không hợp lệ.
    // ============================================================
    const currentUser = await User.findById(decoded.id);

    if (!currentUser) {
      return res.status(401).json({
        success: false,
        message: 'Token không hợp lệ - user không tồn tại.',
      });
    }

    // ============================================================
    // Bước 5: Gắn user vào request.
    // Controller phía sau có thể dùng req.user.id, req.user.email, ...
    // ============================================================
    req.user = currentUser;

    // ============================================================
    // Bước 6: Cho phép request đi tiếp sang controller kế tiếp.
    // Nếu không gọi next(), request sẽ bị treo mãi mãi.
    // ============================================================
    next();
  } catch (error) {
    // Token sai chữ ký, hết hạn, hoặc format không hợp lệ.
    // Tất cả các trường hợp lỗi -> trả 401.
    return res.status(401).json({
      success: false,
      message: 'Token không hợp lệ hoặc đã hết hạn.',
    });
  }
};

// Export middleware. Cú pháp { protect } cho phép import nhiều middleware sau này.
module.exports = { protect };