import 'package:flutter/material.dart';

/// Widget thẻ thống kê đơn giản - hiển thị một chỉ số với icon, giá trị và nhãn
/// Được sử dụng trong dialog thống kê để hiển thị các số liệu như:
/// tổng số công việc, công việc đã hoàn thành, chuỗi ngày liên tiếp...
class StatCard extends StatelessWidget {
  /// Nhãn mô tả chỉ số (ví dụ: "Tổng", "Hoàn thành")
  final String label;
  /// Giá trị số của chỉ số (ví dụ: "42", "15 ngày")
  final String value;
  /// Icon biểu diễn chỉ số
  final IconData icon;
  /// Màu sắc cho icon và accent của thẻ
  final Color color;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Container chứa icon với background màu nhạt của màu accent
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.2 : 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 10),

          /// Giá trị số - hiển thị lớn và đậm
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),

          /// Nhãn mô tả - hiển thị nhỏ và mờ hơn
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
