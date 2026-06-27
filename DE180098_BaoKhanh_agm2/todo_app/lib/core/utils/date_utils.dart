/// date_utils.dart — Các hàm tiện ích định dạng ngày giờ.
///
/// Cung cấp các hàm chuyển DateTime → chuỗi hiển thị.
///
/// Ví dụ:
/// ```
/// formatDate(DateTime.now())           // "Today"
/// formatDateTime(DateTime.now())      // "Today 14:30"
/// formatTime(DateTime.now())         // "14:30"
/// formatDuration(Duration(...))      // "25:00"
/// ```
///
/// Định dạng ngày thành chuỗi:
///
/// - Hôm nay → "Today"
/// - Ngày mai → "Tomorrow"
/// - Hôm qua → "Yesterday"
/// - Các ngày khác → "18/6/2026"
String formatDate(DateTime? date) {
  if (date == null) return '';
  final now = DateTime.now();
  // So sánh chỉ ngày (bỏ giờ).
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);
  final diff = dateOnly.difference(today).inDays;

  if (diff == 0) return 'Today';
  if (diff == 1) return 'Tomorrow';
  if (diff == -1) return 'Yesterday';
  return '${date.day}/${date.month}/${date.year}';
}

/// Định dạng ngày + giờ:
///
/// Trả về "Today 14:30", "Tomorrow 09:00", "18/6/2026 14:30".
String formatDateTime(DateTime? date) {
  if (date == null) return '';
  final dateStr = formatDate(date);
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$dateStr $hour:$minute';
}

/// Chỉ định dạng giờ:phút.
///
/// Trả về "14:30".
String formatTime(DateTime? date) {
  if (date == null) return '';
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Định dạng Duration thành mm:ss.
///
/// Dùng cho Pomodoro timer.
///
/// Ví dụ:
/// - Duration(minutes: 25) → "25:00"
/// - Duration(seconds: 90)  → "30:00"
String formatDuration(Duration duration) {
  final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}
