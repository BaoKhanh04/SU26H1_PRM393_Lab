import 'package:flutter/material.dart';
import 'package:todo_app/widgets/stat_card.dart';

/// Dialog hiển thị đầy đủ thống kê công việc của người dùng
/// Bao gồm: tổng số, đã hoàn thành, đang chờ, tỷ lệ hoàn thành,
/// phiên Pomodoro, phân tích theo danh mục và mức ưu tiên
class StatisticsDialog extends StatelessWidget {
  /// Tổng số công việc
  final int totalTasks;
  /// Số công việc đã hoàn thành
  final int completedTasks;
  /// Số công việc đang chờ xử lý
  final int pendingTasks;
  /// Tỷ lệ hoàn thành (0.0 - 1.0)
  final double completionRate;
  /// Số ngày liên tiếp hoàn thành công việc
  final int currentStreak;
  /// Số phiên Pomodoro đã hoàn thành
  final int pomodoroSessions;
  /// Số công việc theo từng danh mục
  final Map<String, int> categoryBreakdown;
  /// Số công việc theo từng mức ưu tiên
  final Map<String, int> priorityBreakdown;

  const StatisticsDialog({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.completionRate,
    required this.currentStreak,
    required this.pomodoroSessions,
    required this.categoryBreakdown,
    required this.priorityBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header với icon và tiêu đề
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bar_chart_rounded, color: primaryColor, size: 24),
                      const SizedBox(width: 10),
                      Text(
                        'Thống kê',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// Hàng đầu tiên: Thẻ Tổng và Hoàn thành
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Tổng',
                      value: '$totalTasks',
                      icon: Icons.task_alt,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Hoàn thành',
                      value: '$completedTasks',
                      icon: Icons.check_circle_outline,
                      color: const Color(0xFF2DC653),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              /// Hàng thứ hai: Thẻ Đang chờ và Chuỗi ngày
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      label: 'Đang chờ',
                      value: '$pendingTasks',
                      icon: Icons.pending_outlined,
                      color: const Color(0xFFFFC857),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StatCard(
                      label: 'Chuỗi ngày',
                      value: '$currentStreak ngày',
                      icon: Icons.local_fire_department,
                      color: const Color(0xFFFF6B6B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// Phần hiển thị tỷ lệ hoàn thành
              _buildSectionTitle('Tỷ lệ hoàn thành', isDark),
              const SizedBox(height: 10),
              _buildProgressBar(completionRate, isDark),
              const SizedBox(height: 20),

              /// Phần hiển thị phiên Pomodoro
              _buildSectionTitle('Phiên Pomodoro', isDark),
              const SizedBox(height: 10),
              _buildPomodoroSection(isDark, primaryColor),
              const SizedBox(height: 20),

              /// Phần phân tích theo danh mục
              _buildSectionTitle('Theo danh mục', isDark),
              const SizedBox(height: 10),
              ...categoryBreakdown.entries.map(
                (e) => _buildBreakdownRow(context, e.key, e.value, totalTasks, isDark),
              ),
              const SizedBox(height: 20),

              /// Phần phân tích theo mức ưu tiên
              _buildSectionTitle('Theo mức ưu tiên', isDark),
              const SizedBox(height: 10),
              ...priorityBreakdown.entries.map(
                (e) => _buildBreakdownRow(context, e.key, e.value, totalTasks, isDark),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Xây dựng tiêu đề phần
  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        letterSpacing: 0.5,
      ),
    );
  }

  /// Xây dựng thanh progress hiển thị tỷ lệ hoàn thành
  Widget _buildProgressBar(double rate, bool isDark) {
    final percentage = (rate * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
        ),
      ),
      child: Column(
        children: [
          /// Hàng hiển thị phần trăm số và tổng
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2DC653),
                ),
              ),
              Text(
                '$percentage / 100',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          /// Thanh progress
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 8,
              backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2DC653)),
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng phần hiển thị phiên Pomodoro
  Widget _buildPomodoroSection(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.timer_outlined, color: primaryColor, size: 24),
          const SizedBox(width: 12),
          /// Số phiên đã hoàn thành
          Text(
            '$pomodoroSessions phiên',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const Spacer(),
          /// Tổng thời gian đã focus (số phiên * 25 phút)
          Text(
            '${pomodoroSessions * 25} phút',
            style: TextStyle(
              fontSize: 14,
              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng một dòng phân tích với nhãn, thanh progress và số lượng
  Widget _buildBreakdownRow(
    BuildContext context,
    String label,
    int count,
    int total,
    bool isDark,
  ) {
    /// Tính tỷ lệ phần trăm
    final fraction = total > 0 ? count / total : 0.0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          /// Nhãn danh mục/mức ưu tiên
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white : const Color(0xFF0F172A),
              ),
            ),
          ),
          /// Thanh progress
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 6,
                backgroundColor: isDark
                    ? const Color(0xFF334155)
                    : const Color(0xFFE0F2FE),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          /// Số lượng
          SizedBox(
            width: 30,
            child: Text(
              '$count',
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
