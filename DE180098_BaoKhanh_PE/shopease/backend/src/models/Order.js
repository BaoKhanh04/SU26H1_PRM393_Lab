// ============================================================
// File: Order.js
// Mô tả: Định nghĩa Schema cho collection "orders" trong MongoDB.
// Mỗi document = 1 đơn hàng được tạo khi user nhấn Checkout.
//
// Đặc điểm thiết kế:
// - Lưu thông tin user (userId) tham chiếu tới collection "users".
// - Lưu thông tin sản phẩm (items) DẠNG EMBED (nhúng) ngay trong order.
//   Lý do: dù sản phẩm sau này bị xóa/sửa thì đơn hàng vẫn hiển thị
//   thông tin lịch sử đầy đủ.
// ============================================================

// Import mongoose.
const mongoose = require('mongoose');

// ============================================================
// Sub-schema cho một item trong đơn hàng.
//
// Sub-schema giống schema thường nhưng là con của schema khác.
// Dùng khi muốn một mảng các document lồng nhau.
// ============================================================
const orderItemSchema = new mongoose.Schema(
  {
    // productId: id của Product (tham chiếu tới collection "products").
    // Lưu String vì _id của MongoDB khi JSON sẽ là chuỗi.
    productId: {
      type: String,
      required: true,
    },

    // Nhân bản thông tin sản phẩm để hiển thị lịch sử:
    // (không populate, copy thẳng vào order).
    name: { type: String, required: true },
    description: String,
    price: { type: Number, required: true },
    imageUrl: String,

    // quantity: số lượng user mua.
    quantity: {
      type: Number,
      required: true,
      min: 1,    // Tối thiểu 1.
    },

    // subtotal: thành tiền của item này (price * quantity).
    // Tính sẵn khi tạo đơn, không cần tính lại.
    subtotal: {
      type: Number,
      required: true,
    },
  },
  { _id: false }  // Không tạo _id cho sub-document này (tiết kiệm).
);

// Schema chính cho Order.
const orderSchema = new mongoose.Schema(
  {
    // userId: ai đã đặt đơn hàng này.
    // Dùng ObjectId tham chiếu tới User (relationship).
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'User',         // Tên Model tham chiếu.
      required: true,
    },

    // items: danh sách các sản phẩm trong đơn hàng.
    // Mảng các sub-document (embedded).
    items: [orderItemSchema],

    // totalPrice: tổng tiền của cả đơn hàng (TRƯỚC khi giảm giá).
    totalPrice: {
      type: Number,
      required: true,
      min: 0,
    },

    // discount: số tiền được giảm (do voucher).
    discount: {
      type: Number,
      default: 0,
      min: 0,
    },

    // finalTotal: tổng tiền SAU khi giảm (số tiền user thực trả).
    finalTotal: {
      type: Number,
      default: function () { return this.totalPrice; },
      min: 0,
    },

    // voucherCode: mã voucher đã dùng (null nếu không áp dụng).
    voucherCode: {
      type: String,
      default: null,
    },

    // itemCount: tổng số lượng sản phẩm (cộng dồn quantity của các items).
    itemCount: {
      type: Number,
      default: 0,
    },

    // status: trạng thái đơn hàng (mở rộng cho tương lai).
    // - pending: đang xử lý (chưa thanh toán).
    // - completed: đã hoàn thành (thanh toán xong).
    // - cancelled: đã hủy.
    status: {
      type: String,
      enum: ['pending', 'completed', 'cancelled'],
      default: 'completed',   // Sau Checkout là completed luôn (giả lập).
    },
  },
  {
    timestamps: true,
  }
);

// Index trên createdAt để query doanh thu theo thời gian nhanh hơn.
// descending: đơn mới nhất lên đầu.
orderSchema.index({ createdAt: -1 });

// Export Model.
module.exports = mongoose.model('Order', orderSchema);