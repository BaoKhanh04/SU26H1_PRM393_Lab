// ============================================================
// File: authController.js
// Mô tả: Controller xử lý logic đăng ký, đăng nhập, lấy thông tin user.
//
// Controller là "bộ não" xử lý request. Nó nhận dữ liệu từ req.body,
// xử lý logic nghiệp vụ (validate, hash, query DB, ...), rồi trả về res.
//
// Format response chuẩn cho ShopEase:
//   Thành công: { success: true, message, data? }
//   Thất bại: { success: false, message }
// ============================================================

// Import thư viện bcrypt để hash mật khẩu an toàn.
const bcrypt = require('bcryptjs');

// Import jsonwebtoken để tạo JWT.
const jwt = require('jsonwebtoken');

// Import Model User.
const User = require('../models/User');

// ============================================================
// Helper: generateToken(userId)
// Tạo JWT token chứa id của user.
//
// JWT format:  header.payload.signature
//   - header: thuật toán ký (HS256).
//   - payload: thông tin user (id, iat, exp).
//   - signature: chữ ký dùng JWT_SECRET để xác thực.
//
// Khi verify ở middleware protect, server sẽ kiểm tra chữ ký
// có khớp với JWT_SECRET không -> đảm bảo token do server tạo.
// ============================================================
const generateToken = (userId) => {
  // jwt.sign(payload, secret, options).
  // payload: { id: userId } - chỉ chứa id là đủ.
  // options.expiresIn: thời hạn (vd: '7d' = 7 ngày).
  return jwt.sign(
    { id: userId },
    process.env.JWT_SECRET,
    { expiresIn: process.env.JWT_EXPIRES_IN }
  );
};

// ============================================================
// HÀM register: Đăng ký tài khoản mới.
// Endpoint: POST /api/auth/register
// Body yêu cầu: { fullName, email, password }
// ============================================================
exports.register = async (req, res, next) => {
  try {
    // Bước 1: Trích xuất dữ liệu từ body request.
    // req.body là JSON client gửi lên (đã được express.json() parse).
    const { fullName, email, password } = req.body;

    // Bước 2: Validate cơ bản.
    // Validation chi tiết (định dạng email, độ dài password) do Mongoose Schema
    // xử lý tự động thông qua các rule trong User.js. Ở đây chỉ kiểm tra
    // nhanh để trả 400 sớm nếu thiếu field.
    if (!fullName || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng cung cấp đầy đủ thông tin.',
      });
    }

    // Bước 3: Kiểm tra email đã tồn tại chưa.
    // findOne({ email }) trả về document đầu tiên khớp, hoặc null nếu không có.
    const existingUser = await User.findOne({ email: email.toLowerCase() });
    if (existingUser) {
      return res.status(400).json({
        success: false,
        message: 'Email này đã được đăng ký.',
      });
    }

    // Bước 4: Hash mật khẩu bằng bcrypt.
    // bcrypt.hash(password, saltRounds):
    //   - saltRounds = 10: số vòng lặp tạo salt.
    //     Càng cao càng an toàn nhưng càng chậm (10 là đủ cho production).
    //   - Trả về chuỗi hash (vd: $2a$10$xyz...).
    const hashedPassword = await bcrypt.hash(password, 10);

    // Bước 5: Tạo user mới trong MongoDB.
    // User.create({...}) = insert một document mới.
    // Validation trong Schema sẽ chạy tự động (vd: email sai format -> lỗi).
    const newUser = await User.create({
      fullName,
      email,
      password: hashedPassword,   // LƯU PASSWORD ĐÃ HASH, KHÔNG BAO GIỜ LƯU PLAINTEXT.
    });

    // Bước 6: Tạo JWT token cho client.
    const token = generateToken(newUser._id);

    // Bước 7: Trả về response 201 Created.
    // - token: client sẽ lưu vào SharedPreferences.
    // - user: thông tin user (đã bỏ password nhờ toJSON override).
    res.status(201).json({
      success: true,
      message: 'Đăng ký thành công.',
      data: {
        token,
        user: newUser,
      },
    });
  } catch (error) {
    // Mọi lỗi đều chuyển về errorHandler middleware để trả JSON đẹp.
    // next(error) là cú pháp của Express.
    next(error);
  }
};

// ============================================================
// HÀM login: Đăng nhập bằng email + password.
// Endpoint: POST /api/auth/login
// Body yêu cầu: { email, password }
// ============================================================
exports.login = async (req, res, next) => {
  try {
    // Bước 1: Trích xuất email, password.
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Vui lòng nhập email và mật khẩu.',
      });
    }

    // Bước 2: Tìm user theo email.
    // Phải dùng .select('+password') vì field password có select: false
    // trong Schema (mặc định không trả về password).
    const user = await User.findOne({ email: email.toLowerCase() }).select('+password');

    // Bước 3: Nếu không tìm thấy user -> thông báo chung chung
    // (KHÔNG nói "email không tồn tại" vì lý do bảo mật).
    if (!user) {
      return res.status(401).json({
        success: false,
        message: 'Email hoặc mật khẩu không đúng.',
      });
    }

    // Bước 4: So sánh password nhập vào với password đã hash trong DB.
    // bcrypt.compare sẽ tự hash password nhập vào với salt từ DB rồi so sánh.
    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        // Thông báo GIỐNG với "user không tồn tại" -> bảo mật tốt hơn.
        message: 'Email hoặc mật khẩu không đúng.',
      });
    }

    // Bước 5: Tạo JWT token.
    const token = generateToken(user._id);

    // Bước 6: Bỏ password khỏi response (an toàn).
    user.password = undefined;

    // Bước 7: Trả về response 200 OK.
    res.status(200).json({
      success: true,
      message: 'Đăng nhập thành công.',
      data: {
        token,
        user,
      },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getMe: Lấy thông tin user hiện đang đăng nhập.
// Endpoint: GET /api/auth/me
// Yêu cầu: Header Authorization: Bearer <token>.
// Middleware protect sẽ chạy trước để verify token,
// gắn req.user vào trước khi vào hàm này.
// ============================================================
exports.getMe = async (req, res, next) => {
  try {
    // req.user đã được middleware protect gắn vào.
    // Lấy thông tin mới nhất từ DB (có thể user vừa đổi tên, ...).
    const user = await User.findById(req.user.id);

    // Trả về user (đã bỏ password nhờ toJSON).
    res.status(200).json({
      success: true,
      data: { user },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM updateProfile: Cập nhật thông tin cá nhân.
// Endpoint: PUT /api/auth/profile (yêu cầu auth).
// Body: { fullName?, phone?, address?, avatar? }.
// Chỉ cập nhật các field được gửi lên (không bắt buộc tất cả).
// ============================================================
exports.updateProfile = async (req, res, next) => {
  try {
    const { fullName, phone, address, avatar } = req.body;

    // Tạo object update chỉ với các field được gửi.
    // Dùng cách này để không ghi đè các field không được gửi.
    const updateData = {};
    if (fullName !== undefined) updateData.fullName = fullName;
    if (phone !== undefined) updateData.phone = phone;
    if (address !== undefined) updateData.address = address;
    if (avatar !== undefined) updateData.avatar = avatar;

    // findByIdAndUpdate với new: true trả về document SAU khi update.
    const user = await User.findByIdAndUpdate(
      req.user.id,
      updateData,
      { new: true, runValidators: true }
    );

    res.status(200).json({
      success: true,
      message: 'Cập nhật thông tin thành công.',
      data: { user },
    });
  } catch (error) {
    next(error);
  }
};