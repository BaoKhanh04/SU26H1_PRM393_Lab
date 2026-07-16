// ============================================================
// File: orderController.js
// Mô tả: Controller xử lý đơn hàng và thống kê doanh thu.
//
// Endpoint: /api/orders
//
// Luồng Checkout:
//   1. User nhấn "Thanh toán" trong giỏ hàng Flutter.
//   2. Flutter gửi items + totalPrice -> POST /api/orders.
//   3. Server lưu Order vào collection "orders" trong MongoDB.
//   4. Server trả về order đã lưu để Flutter cập nhật UI.
// ============================================================

// Import Model Order.
const Order = require('../models/Order');
// Import mongoose để tạo ObjectId cho aggregate pipeline.
const mongoose = require('mongoose');

// ============================================================
// HÀM createOrder: Tạo đơn hàng mới (Checkout).
// Endpoint: POST /api/orders (yêu cầu auth).
// Body yêu cầu: { items: [...], totalPrice: number }.
//
// Mỗi item trong items phải có:
//   { productId, name, price, quantity, ... }
// ============================================================
exports.createOrder = async (req, res, next) => {
  try {
    const { items, totalPrice, voucherCode, discount, finalTotal } = req.body;

    // Validate: phải có ít nhất 1 sản phẩm.
    if (!items || items.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Giỏ hàng trống, không thể thanh toán.',
      });
    }

    // Validate: totalPrice phải >= 0.
    if (totalPrice === undefined || totalPrice < 0) {
      return res.status(400).json({
        success: false,
        message: 'Tổng tiền không hợp lệ.',
      });
    }

    // Tính tổng số lượng (cộng quantity các item).
    const itemCount = items.reduce((sum, item) => sum + item.quantity, 0);

    // Tạo Order mới. userId lấy từ req.user (do middleware protect gắn vào).
    // Lưu cả voucherCode + discount + finalTotal để thống kê sau này.
    const order = await Order.create({
      userId: req.user.id,
      items,
      totalPrice,                  // Tổng trước giảm.
      discount: discount || 0,     // Số tiền được giảm.
      finalTotal: finalTotal || totalPrice, // Tổng sau giảm = số tiền user thực trả.
      voucherCode: voucherCode || null,
      itemCount,
      status: 'completed',
    });

    // Tăng soldCount cho mỗi sản phẩm (best-effort, không block response nếu lỗi).
    try {
      for (const item of items) {
        await Product.findByIdAndUpdate(item.productId, {
          $inc: { soldCount: item.quantity || 1 },
        });
      }
    } catch (_) {
      // ignore
    }

    res.status(201).json({
      success: true,
      message: 'Đặt hàng thành công.',
      data: { order },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getAllOrders: Lấy tất cả đơn hàng của user hiện tại.
// Endpoint: GET /api/orders (yêu cầu auth).
// Chỉ trả về đơn hàng của user đang đăng nhập (lọc theo userId).
// ============================================================
exports.getAllOrders = async (req, res, next) => {
  try {
    const orders = await Order.find({ userId: req.user.id })
      .sort({ createdAt: -1 });   // Mới nhất lên đầu.

    res.status(200).json({
      success: true,
      count: orders.length,
      data: { orders },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getRevenue: Tính doanh thu.
// Endpoint: GET /api/orders/revenue (yêu cầu auth).
//
// Query params:
//   - type=day&date=2026-07-01 -> doanh thu ngày cụ thể.
//   - type=month&month=2026-07 -> doanh thu tháng (yyyy-mm).
//   - type=year&year=2026 -> doanh thu cả năm.
//   - (không truyền) -> tổng tất cả.
//
// Cách làm: dùng MongoDB Aggregation Pipeline - đặc trưng mạnh của MongoDB.
// ============================================================
exports.getRevenue = async (req, res, next) => {
  try {
    // Build match stage - điều kiện lọc.
    // Mặc định: chỉ tính đơn completed của user hiện tại.
    //
    // Lưu ý: req.user.id là string (do Mongoose virtual getter trả về).
    // Nhưng trong DB, userId được lưu dưới dạng ObjectId.
    // - Order.find() Mongoose TỰ ĐỘNG cast string -> ObjectId.
    // - Order.aggregate() KHÔNG cast, phải tự dùng mongoose.Types.ObjectId.
    // Nếu dùng string thẳng -> aggregate trả rỗng -> doanh thu = 0.
    const userObjectId = new mongoose.Types.ObjectId(req.user.id);
    const matchStage = { userId: userObjectId, status: 'completed' };

    // Nếu có type=day -> lọc theo ngày (theo LOCAL TIME).
    //
    // Client gửi `date` dạng "YYYY-MM-DD" là ngày local mà user chọn
    // (ví dụ: "2026-07-01" là ngày 1/7 theo giờ Việt Nam).
    // Server phải tạo khoảng thời gian [start, nextDay) tương ứng
    // với local date đó rồi so sánh với `createdAt` trong DB (lưu UTC).
    //
    // Lưu ý:
    //   - Nếu parse `YYYY-MM-DD` bằng `new Date('2026-07-01')` -> Date ở
    //     UTC midnight. Khoảng sẽ lệch khi so sánh với local date.
    //   - Cách chuẩn: tạo Date từ các thành phần (year, month-1, day)
    //     để Date ở LOCAL midnight, sau đó lấy nextDay local.
    //     .toISOString() sẽ convert về UTC, dùng để so sánh với DB UTC.
    if (req.query.type === 'day' && req.query.date) {
      const [yearStr, monthStr, dayStr] = req.query.date.split('-');
      const year = parseInt(yearStr);
      const month = parseInt(monthStr);   // 1-12.
      const day = parseInt(dayStr);
      // Tạo Date ở LOCAL midnight.
      const start = new Date(year, month - 1, day, 0, 0, 0, 0);
      const nextDay = new Date(year, month - 1, day + 1, 0, 0, 0, 0);
      matchStage.createdAt = { $gte: start, $lt: nextDay };
    }
    // Nếu có type=month -> lọc theo tháng (LOCAL TIME).
    // month format: "YYYY-MM" (ví dụ: "2026-07").
    else if (req.query.type === 'month' && req.query.month) {
      const [yearStr, monthStr] = req.query.month.split('-');
      const year = parseInt(yearStr);
      const month = parseInt(monthStr);     // 1-12.
      // Tạo Date ở LOCAL midnight đầu tháng và đầu tháng sau.
      const start = new Date(year, month - 1, 1, 0, 0, 0, 0);
      const end = new Date(year, month, 1, 0, 0, 0, 0);
      matchStage.createdAt = { $gte: start, $lt: end };
    }
    // Nếu có type=year -> lọc theo năm (LOCAL TIME).
    else if (req.query.type === 'year' && req.query.year) {
      const year = parseInt(req.query.year);
      const start = new Date(year, 0, 1, 0, 0, 0, 0);
      const end = new Date(year + 1, 0, 1, 0, 0, 0, 0);
      matchStage.createdAt = { $gte: start, $lt: end };
    }

    // ============================================================
    // Aggregation Pipeline: nhóm các đơn hàng và tính tổng.
    // Đây là cách tối ưu để tính toán trong DB (không phải kéo về Node.js).
    //
    // Pipeline:
    //   $match: lọc theo điều kiện (chỉ đơn completed của user).
    //   $group: nhóm theo _id: null (gom tất cả thành 1 nhóm) và tính tổng.
    // ============================================================
    const result = await Order.aggregate([
      { $match: matchStage },
      {
        $group: {
          _id: null,
          // Tổng tiền = cộng dồn totalPrice của tất cả document.
          totalRevenue: { $sum: '$totalPrice' },
          // Đếm số đơn hàng.
          orderCount: { $sum: 1 },
          // Tổng số sản phẩm.
          totalItems: { $sum: '$itemCount' },
        },
      },
    ]);

    // Lấy danh sách orders để trả về (cho màn hình danh sách đơn hàng).
    const orders = await Order.find(matchStage).sort({ createdAt: -1 });

    // result là mảng, lấy phần tử đầu (chỉ có 1 vì group theo null).
    // Nếu không có đơn nào -> result = [] -> dùng fallback 0.
    res.status(200).json({
      success: true,
      data: {
        totalRevenue: result[0]?.totalRevenue || 0,
        orderCount: result[0]?.orderCount || 0,
        totalItems: result[0]?.totalItems || 0,
        orders,                       // Danh sách đơn để hiển thị.
      },
    });
  } catch (error) {
    next(error);
  }
};

// ============================================================
// HÀM getRevenueChart: Lấy dữ liệu doanh thu theo NGÀY trong khoảng
// thời gian (mặc định 30 ngày gần nhất) để vẽ biểu đồ.
//
// Endpoint: GET /api/orders/revenue-chart?days=30
//
// Trả về:
//   { data: [ { date: '2026-07-01', revenue: 1500000, orderCount: 3 }, ... ] }
// Mỗi entry tương ứng 1 ngày. Ngày nào không có đơn -> revenue = 0.
// ============================================================
exports.getRevenueChart = async (req, res, next) => {
  try {
    const userObjectId = new mongoose.Types.ObjectId(req.user.id);

    // Số ngày lấy dữ liệu (mặc định 30).
    const days = Math.min(parseInt(req.query.days) || 30, 90); // tối đa 90 ngày.

    // Tính khoảng thời gian [start, now].
    const end = new Date();
    const start = new Date();
    start.setDate(start.getDate() - days + 1);
    start.setHours(0, 0, 0, 0); // Đầu ngày của `days` ngày trước.

    // Aggregate: group theo ngày (YYYY-MM-DD) trong local time.
    // $dateToString với timezone giúp format ngày theo local của server.
    const chart = await Order.aggregate([
      {
        $match: {
          userId: userObjectId,
          status: 'completed',
          createdAt: { $gte: start, $lte: end },
        },
      },
      {
        $group: {
          // Group theo ngày local. timezone: 'Asia/Ho_Chi_Minh' cho VN.
          _id: {
            $dateToString: {
              format: '%Y-%m-%d',
              date: '$createdAt',
              timezone: 'Asia/Ho_Chi_Minh',
            },
          },
          revenue: { $sum: '$finalTotal' }, // Dùng finalTotal (sau giảm giá).
          orderCount: { $sum: 1 },
        },
      },
      { $sort: { _id: 1 } },
    ]);

    // ============================================================
    // Fill các ngày không có đơn với revenue = 0 (để biểu đồ liên tục).
    // Duyệt từ `start` đến `end`, tạo 1 entry / ngày.
    // ============================================================
    const result = [];
    for (let i = 0; i < days; i++) {
      const d = new Date(start);
      d.setDate(start.getDate() + i);
      const dateStr = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;

      const found = chart.find((c) => c._id === dateStr);
      result.push({
        date: dateStr,
        revenue: found ? found.revenue : 0,
        orderCount: found ? found.orderCount : 0,
      });
    }

    res.status(200).json({
      success: true,
      data: { chart: result },
    });
  } catch (error) {
    next(error);
  }
};