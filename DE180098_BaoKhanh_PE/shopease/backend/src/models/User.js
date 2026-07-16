// ============================================================
// File: User.js
// Mô tả: Định nghĩa Schema cho collection "users" trong MongoDB.
// Mỗi document trong collection users = 1 user trong ShopEase.
//
// Schema giống như "bảng" trong SQL nhưng linh hoạt hơn.
// Mỗi field có thể có:
//   - type: kiểu dữ liệu (String, Number, Date, ...).
//   - required: bắt buộc phải có.
//   - unique: không trùng lặp trong collection.
//   - default: giá trị mặc định nếu không cung cấp.
//   - match: regex validation.
//   - minlength/maxlength: độ dài tối thiểu/tối đa.
// ============================================================

// Import mongoose - đã cài qua npm install mongoose.
const mongoose = require('mongoose');

// Khai báo schema cho User.
const userSchema = new mongoose.Schema(
  {
    // fullName: họ và tên người dùng.
    fullName: {
      type: String,
      required: [true, 'Họ tên là bắt buộc'],  // Custom message lỗi.
      trim: true,                              // Tự bỏ khoảng trắng đầu/cuối.
      minlength: [2, 'Họ tên phải có ít nhất 2 ký tự'],
    },

    // email: địa chỉ email, dùng để đăng nhập.
    email: {
      type: String,
      required: [true, 'Email là bắt buộc'],
      unique: true,                            // Mỗi email chỉ tồn tại 1 lần trong DB.
      lowercase: true,                        // Tự động chuyển sang chữ thường (A@X.com -> a@x.com).
      trim: true,
      // Validation: email phải đúng format cơ bản.
      // ^[\w-\.]+ : phần trước @ gồm chữ, số, _, -, .
      // @([\w-]+\.)+ : @domain.something.
      // [\w-]{2,4}$ : đuôi 2-4 ký tự (com, vn, io, ...).
      match: [
        /^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$/,
        'Email không đúng định dạng',
      ],
    },

    // password: mật khẩu đã HASH bằng bcrypt (không bao giờ lưu plaintext).
    // Lưu ý quan trọng: KHÔNG BAO GIỜ lưu mật khẩu thô (raw password).
    // Bcrypt sẽ được dùng trong authController.js để hash trước khi lưu.
    password: {
      type: String,
      required: [true, 'Mật khẩu là bắt buộc'],
      minlength: 6,                            // Tối thiểu 6 ký tự (theo yêu cầu bài lab).
      select: false,                           // Mặc định KHÔNG trả về password khi query.
                                                // Phải dùng .select('+password') mới lấy được.
    },

    // avatar: URL ảnh đại diện (optional).
    // Mặc định dùng ảnh placeholder từ dicebear (tạo avatar theo email).
    avatar: {
      type: String,
      default: function () {
        return 'https://api.dicebear.com/7.x/initials/svg?seed=' + this.email;
      },
    },

    // phone: số điện thoại (optional).
    phone: {
      type: String,
      default: '',
    },

    // address: địa chỉ giao hàng (optional).
    address: {
      type: String,
      default: '',
    },

    // createdAt: ngày tạo tài khoản.
    createdAt: {
      type: Date,
      default: Date.now,                       // Mặc định là thời điểm tạo.
    },
  },
  {
    // Option timestamps: true sẽ tự động thêm 2 field:
    //   - createdAt: thời điểm tạo document.
    //   - updatedAt: thời điểm update cuối.
    timestamps: true,
  }
);

// ============================================================
// Override hàm toJSON: tuỳ chỉnh JSON trả về qua API.
//
// Mặc định, khi gọi res.json(user), Mongoose sẽ trả về cả:
//   - password (rất nhạy cảm!)
//   - __v (version key do Mongoose quản lý, không cần thiết).
//
// Ta sẽ xoá 2 field này trước khi trả về client.
// ============================================================
userSchema.methods.toJSON = function () {
  // Convert document sang plain object.
  const user = this.toObject();
  // Xoá field nhạy cảm.
  delete user.password;
  delete user.__v;
  return user;
};

// Tạo Model từ schema và export.
// mongoose.model('User', userSchema) tạo Model với tên "User".
// Mongoose tự ánh xạ sang collection "users" (chữ thường + số nhiều) trong MongoDB.
// Ví dụ: User -> users, Product -> products, Order -> orders.
module.exports = mongoose.model('User', userSchema);