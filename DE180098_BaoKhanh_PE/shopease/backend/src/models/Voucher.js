// ============================================================
// File: Voucher.js
// Mô tả: Định nghĩa Schema cho collection "vouchers" trong MongoDB.
// Mỗi document = 1 mã giảm giá (voucher) user có thể áp dụng khi checkout.
//
// Loại giảm giá:
//   - 'percent': giảm theo % (vd: 10 = giảm 10%).
//   - 'fixed':   giảm số tiền cố định (vd: 50000 = giảm 50k VNĐ).
// ============================================================

const mongoose = require('mongoose');

const voucherSchema = new mongoose.Schema(
  {
    // code: mã voucher (viết hoa, không dấu cách). VD: "SALE10", "FREESHIP".
    code: {
      type: String,
      required: true,
      unique: true,
      uppercase: true,
      trim: true,
    },

    // description: mô tả ngắn cho voucher (hiển thị trên UI).
    description: {
      type: String,
      default: '',
    },

    // type: loại giảm giá.
    type: {
      type: String,
      enum: ['percent', 'fixed'],
      required: true,
    },

    // value: giá trị giảm (phần trăm hoặc số tiền tuỳ type).
    value: {
      type: Number,
      required: true,
      min: 0,
    },

    // minOrderValue: đơn hàng tối thiểu để áp dụng.
    minOrderValue: {
      type: Number,
      default: 0,
    },

    // maxDiscount: giảm tối đa (chỉ áp dụng cho type='percent').
    maxDiscount: {
      type: Number,
      default: null,
    },

    // usageLimit: tổng số lần voucher có thể dùng (toàn hệ thống).
    usageLimit: {
      type: Number,
      default: null, // null = không giới hạn
    },

    // usedCount: số lần đã sử dụng.
    usedCount: {
      type: Number,
      default: 0,
    },

    // expiryDate: ngày hết hạn.
    expiryDate: {
      type: Date,
      required: true,
    },

    // active: voucher còn hiệu lực hay không (admin có thể tắt).
    active: {
      type: Boolean,
      default: true,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Voucher', voucherSchema);