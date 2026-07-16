// ============================================================
// File: app_formatters.dart
// Mô tả: Các hàm tiện ích định dạng dữ liệu hiển thị (tiền, ngày, ...).
//
// Tách riêng file này để tránh lặp code ở nhiều màn hình.
// Dùng package `intl` - thư viện chính thức của Dart hỗ trợ đa ngôn ngữ.
// ============================================================

import 'package:intl/intl.dart';

class AppFormatters {
  /// formatPrice: định dạng số thành tiền VNĐ.
  ///
  /// Ví dụ: 199000.0 -> "199.000 đ".
  /// Sử dụng locale 'vi_VN' để có dấu phân cách hàng nghìn là dấu chấm.
  static String formatPrice(double price) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return '${formatter.format(price)} đ';
  }

  /// formatPriceSimple: định dạng số có dấu phân cách, KHÔNG kèm "đ".
  /// Ví dụ: 199000.0 -> "199.000".
  static String formatPriceSimple(double price) {
    final formatter = NumberFormat('#,##0', 'vi_VN');
    return formatter.format(price);
  }

  /// formatDate: định dạng DateTime thành chuỗi ngày/tháng/năm.
  /// Ví dụ: DateTime(2026, 7, 1) -> "01/07/2026".
  static String formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// formatDateTime: định dạng DateTime thành chuỗi ngày + giờ.
  /// Ví dụ: DateTime(2026, 7, 1, 14, 30) -> "01/07/2026 14:30".
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }
}