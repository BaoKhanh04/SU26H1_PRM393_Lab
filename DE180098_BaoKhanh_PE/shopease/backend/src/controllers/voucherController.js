// ============================================================
// File: voucherController.js
// Mô tả: Controller xử lý voucher (mã giảm giá).
//
// Endpoint: /api/vouchers
//
// Các luồng chính:
//   - GET  /api/vouchers         : Lấy danh sách voucher còn hiệu lực.
//   - POST /api/vouchers/apply   : Validate mã voucher + tính số tiền giảm.
//   - POST /api/vouchers         : Tạo voucher (admin).
// ============================================================

const Voucher = require('../models/Voucher');

// Hàm helper: kiểm tra voucher còn dùng được không.
function isVoucherValid(voucher) {
  if (!voucher) return false;
  if (!voucher.active) return false;
  if (voucher.expiryDate < new Date()) return false;
  if (voucher.usageLimit !== null && voucher.usedCount >= voucher.usageLimit)
    return false;
  return true;
}

// Hàm helper: tính số tiền được giảm.
// Trả về { discount, finalTotal } để client hiển thị.
function calculateDiscount(voucher, orderTotal) {
  let discount = 0;
  if (voucher.type === 'percent') {
    // Giảm theo %: discount = orderTotal * (value / 100).
    discount = (orderTotal * voucher.value) / 100;
    // Áp dụng maxDiscount nếu có.
    if (voucher.maxDiscount !== null && discount > voucher.maxDiscount) {
      discount = voucher.maxDiscount;
    }
  } else if (voucher.type === 'fixed') {
    // Giảm cố định.
    discount = voucher.value;
  }

  // Không cho giảm quá tổng đơn.
  if (discount > orderTotal) discount = orderTotal;

  return {
    discount,
    finalTotal: orderTotal - discount,
  };
}

// ============================================================
// GET /api/vouchers - Lấy danh sách voucher còn hiệu lực.
// ============================================================
exports.getAllVouchers = async (req, res, next) => {
  try {
    const vouchers = await Voucher.find({
      active: true,
      expiryDate: { $gte: new Date() },
    }).sort({ expiryDate: 1 }); // Sắp xếp: sắp hết hạn trước.

    // Lọc thêm usageLimit ở app level (vì cần tính usedCount vs limit).
    const valid = vouchers.filter(isVoucherValid);

    res.status(200).json({
      success: true,
      count: valid.length,
      data: { vouchers: valid },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// POST /api/vouchers/apply - Validate mã + tính số tiền giảm.
// Body: { code, orderTotal }.
// Trả về: { voucher, discount, finalTotal } hoặc error.
// ============================================================
exports.applyVoucher = async (req, res, next) => {
  try {
    const { code, orderTotal } = req.body;

    if (!code || orderTotal === undefined) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu mã voucher hoặc tổng đơn hàng.',
      });
    }

    // Tìm voucher theo code (case-insensitive).
    const voucher = await Voucher.findOne({
      code: code.toUpperCase().trim(),
    });

    if (!isVoucherValid(voucher)) {
      return res.status(404).json({
        success: false,
        message: 'Mã voucher không hợp lệ hoặc đã hết hạn.',
      });
    }

    // Kiểm tra đơn tối thiểu.
    if (orderTotal < voucher.minOrderValue) {
      return res.status(400).json({
        success: false,
        message: `Đơn hàng tối thiểu ${voucher.minOrderValue.toLocaleString()}đ để áp dụng.`,
      });
    }

    const { discount, finalTotal } = calculateDiscount(voucher, orderTotal);

    res.status(200).json({
      success: true,
      data: {
        voucher,
        discount,
        finalTotal,
      },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// POST /api/vouchers - Tạo voucher (dùng để seed).
// Body: { code, type, value, ... }.
// ============================================================
exports.createVoucher = async (req, res, next) => {
  try {
    const voucher = await Voucher.create(req.body);
    res.status(201).json({
      success: true,
      message: 'Tạo voucher thành công.',
      data: { voucher },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// POST /api/vouchers/mark-used - Tăng usedCount (gọi sau khi checkout).
// Body: { code }.
// ============================================================
exports.markVoucherUsed = async (req, res, next) => {
  try {
    const { code } = req.body;
    if (!code) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu mã voucher.',
      });
    }

    const voucher = await Voucher.findOneAndUpdate(
      { code: code.toUpperCase().trim() },
      { $inc: { usedCount: 1 } },
      { new: true }
    );

    if (!voucher) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy voucher.',
      });
    }

    res.status(200).json({
      success: true,
      data: { voucher },
    });
  } catch (error) {
    next(error);
  }
};