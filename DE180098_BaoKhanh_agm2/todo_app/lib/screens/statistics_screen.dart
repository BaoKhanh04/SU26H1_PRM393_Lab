/// statistics_screen.dart — Màn hình thống kê năng suất.
///
/// Hiển thị phân tích chi tiết về task và thời gian focus:
///
/// 1. **Overview**: 4 stat cards — Total, Completed, Pending, Overdue
/// 2. **Completion Rate**: vòng tròn progress + progress bar + text
/// 3. **Overdue Tasks**: danh sách task đã quá hạn (bấm → edit)
/// 4. **Category Breakdown**: thanh tiến trình theo danh mục (Study/Work/Personal/Health)
/// 5. **Priority Breakdown**: thanh tiến trình theo ưu tiên (High/Medium/Low)
/// 6. **Pomodoro Sessions**: số phiên + tổng phút đã focus
///
/// Props được truyền từ HomeScreen (tính toán trước).
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/stat_card.dart';

/// Widget thống kê — Stateless, nhận dữ liệu đã tính toán từ HomeScreen.
///
/// Dữ liệu đầu vào:
/// - `totalTasks`, `completedTasks`, `pendingTasks`: counts cơ bản
/// - `completionRate`: tỷ lệ hoàn thành (0.0 → 1.0)
/// - `pomodoroSessions`: số phiên Pomodoro đã hoàn thành
/// - `overdueCount`, `overdueTasks`: thông tin task quá hạn
/// - `categoryBreakdown`, `priorityBreakdown`: Map<label, count>
/// - `onEditTask`: bấm vào task quá hạn → mở edit dialog
class StatisticsScreen extends StatelessWidget {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final double completionRate;
  final int pomodoroSessions;
  final int overdueCount;
  final Map<String, int> categoryBreakdown;
  final Map<String, int> priorityBreakdown;
  final List<TaskModel> overdueTasks;
  final Function(TaskModel) onEditTask;

  const StatisticsScreen({
    super.key,
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.completionRate,
    required this.pomodoroSessions,
    required this.overdueCount,
    required this.categoryBreakdown,
    required this.priorityBreakdown,
    required this.overdueTasks,
    required this.onEditTask,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDesignSystem.lg,
        vertical: AppDesignSystem.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Overview section: 4 stat cards trong một hàng
          _buildOverviewSection(context, isDark, primaryColor),
          const SizedBox(height: AppDesignSystem.xl),

          // 2. Overdue tasks (nếu có)
          if (overdueCount > 0) ...[
            _buildOverdueSection(context, isDark, primaryColor),
            const SizedBox(height: AppDesignSystem.xl),
          ],

          // 3. Category breakdown bar chart
          _buildBreakdownSection(
            context,
            'By Category',
            categoryBreakdown,
            isDark,
            primaryColor,
          ),
          const SizedBox(height: AppDesignSystem.xl),

          // 4. Priority breakdown bar chart
          _buildBreakdownSection(
            context,
            'By Priority',
            priorityBreakdown,
            isDark,
            primaryColor,
          ),
          const SizedBox(height: AppDesignSystem.xl),

          // 5. Pomodoro sessions summary
          _buildPomodoroSection(context, isDark, primaryColor),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  // ── Overview: 4 stat cards ────────────────────────────────────

  /// 4 stat cards: Total, Completed, Incomplete, Overdue.
  ///
  /// Responsive: 2x2 grid trên màn hình hẹp, 1 hàng 4 cards trên màn hình rộng.
  Widget _buildOverviewSection(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: AppDesignSystem.headingMedium(context).copyWith(
            color: AppDesignSystem.getTextColorSecondary(context),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppDesignSystem.md),
        // Completion rate circle
        _buildCompletionCircle(context, completionRate, isDark, primaryColor),
        const SizedBox(height: AppDesignSystem.lg),
        // 4 stat cards
        LayoutBuilder(
          builder: (context, constraints) {
            final isNarrow = constraints.maxWidth < 400;
            if (isNarrow) {
              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: StatCard(label: 'Total', value: '$totalTasks', icon: Icons.task_alt, color: primaryColor)),
                      const SizedBox(width: AppDesignSystem.sm),
                      Expanded(child: StatCard(label: 'Completed', value: '$completedTasks', icon: Icons.check_circle_outline, color: const Color(0xFF2DC653))),
                    ],
                  ),
                  const SizedBox(height: AppDesignSystem.sm),
                  Row(
                    children: [
                      Expanded(child: StatCard(label: 'Incomplete', value: '$pendingTasks', icon: Icons.pending_outlined, color: const Color(0xFFFFC857))),
                      const SizedBox(width: AppDesignSystem.sm),
                      Expanded(child: StatCard(label: 'Overdue', value: '$overdueCount', icon: Icons.warning_amber_rounded, color: const Color(0xFFFF6B6B))),
                    ],
                  ),
                ],
              );
            }
            final statCards = [
              StatCard(label: 'Total', value: '$totalTasks', icon: Icons.task_alt, color: primaryColor),
              StatCard(label: 'Completed', value: '$completedTasks', icon: Icons.check_circle_outline, color: const Color(0xFF2DC653)),
              StatCard(label: 'Incomplete', value: '$pendingTasks', icon: Icons.pending_outlined, color: const Color(0xFFFFC857)),
              StatCard(label: 'Overdue', value: '$overdueCount', icon: Icons.warning_amber_rounded, color: const Color(0xFFFF6B6B)),
            ];
            return Row(
              children: [
                for (int i = 0; i < statCards.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppDesignSystem.sm),
                  Expanded(child: statCards[i]),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  // ── Completion rate circle ────────────────────────────────────

  /// Vòng tròn progress + text hiển thị tỷ lệ hoàn thành.
  Widget _buildCompletionCircle(
    BuildContext context,
    double rate,
    bool isDark,
    Color primaryColor,
  ) {
    final percentage = (rate * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.xl),
      decoration: AppDesignSystem.cardDecoration(context),
      child: Row(
        children: [
          // Vòng tròn progress
          SizedBox(
            width: 90,
            height: 90,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 90,
                  height: 90,
                  child: CircularProgressIndicator(
                    value: rate,
                    strokeWidth: 8,
                    backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2DC653)),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2DC653),
                      ),
                    ),
                    Text(
                      'Done',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppDesignSystem.getTextColorSecondary(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDesignSystem.xl),
          // Text + progress bar
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completion Rate',
                  style: AppDesignSystem.headingMedium(context),
                ),
                const SizedBox(height: AppDesignSystem.xs),
                Text(
                  '$completedTasks of $totalTasks tasks completed',
                  style: AppDesignSystem.bodySecondary(context),
                ),
                const SizedBox(height: AppDesignSystem.sm + 2),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 6,
                    backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2DC653)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Overdue section ─────────────────────────────────────────

  /// Danh sách task quá hạn.
  ///
  /// Hiển thị danh sách task có deadline trong quá khứ và chưa hoàn thành.
  /// Mỗi item có icon bút chì → `onEditTask(task)`.
  Widget _buildOverdueSection(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDesignSystem.xs * 1.5),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
              ),
              child: const Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: Color(0xFFFF6B6B),
              ),
            ),
            const SizedBox(width: AppDesignSystem.sm),
            Text(
              'Overdue ($overdueCount)',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFFFF6B6B),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDesignSystem.md),
        // Danh sách task quá hạn
        ...overdueTasks.map(
          (task) => Padding(
            padding: const EdgeInsets.only(bottom: AppDesignSystem.sm),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDesignSystem.md,
                vertical: AppDesignSystem.sm + 2,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6B6B).withValues(
                  alpha: isDark ? 0.1 : 0.05,
                ),
                borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                border: Border.all(
                  color: const Color(0xFFFF6B6B).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFF6B6B),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppDesignSystem.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          task.name,
                          style: AppDesignSystem.bodyMedium(context).copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          task.category.label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: task.category.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, size: 16, color: primaryColor),
                    onPressed: () => onEditTask(task),
                    padding: const EdgeInsets.all(AppDesignSystem.xs),
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Breakdown bars ─────────────────────────────────────────

  /// Thanh tiến trình theo danh mục (category) hoặc ưu tiên (priority).
  ///
  /// Mỗi row gồm: label + progress bar + count.
  /// Màu thanh được resolve từ TaskCategory / TaskPriority enum.
  Widget _buildBreakdownSection(
    BuildContext context,
    String title,
    Map<String, int> breakdown,
    bool isDark,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppDesignSystem.headingMedium(context).copyWith(
            color: AppDesignSystem.getTextColorSecondary(context),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppDesignSystem.md),
        Container(
          padding: const EdgeInsets.all(AppDesignSystem.lg),
          decoration: AppDesignSystem.cardDecoration(context),
          child: Column(
            children: breakdown.entries.map((e) {
              final fraction = totalTasks > 0 ? e.value / totalTasks : 0.0;
              final barColor = _resolveBarColor(e.key, isDark, primaryColor);
              return Padding(
                padding: const EdgeInsets.only(bottom: AppDesignSystem.sm + 2),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        e.key,
                        style: AppDesignSystem.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                        child: LinearProgressIndicator(
                          value: fraction,
                          minHeight: 6,
                          backgroundColor:
                              isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    SizedBox(
                      width: 24,
                      child: Text(
                        '${e.value}',
                        textAlign: TextAlign.end,
                        style: AppDesignSystem.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppDesignSystem.getTextColorSecondary(context),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ── Pomodoro section ─────────────────────────────────────

  /// Số phiên Pomodoro đã hoàn thành + tổng phút focus.
  Widget _buildPomodoroSection(
    BuildContext context,
    bool isDark,
    Color primaryColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Pomodoro Focus Sessions',
          style: AppDesignSystem.headingMedium(context).copyWith(
            color: AppDesignSystem.getTextColorSecondary(context),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: AppDesignSystem.md),
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppDesignSystem.lg),
                decoration: AppDesignSystem.cardDecoration(context),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppDesignSystem.sm),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                      ),
                      child: Icon(Icons.timer_outlined, size: 20, color: primaryColor),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$pomodoroSessions',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        Text('Sessions', style: AppDesignSystem.caption(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppDesignSystem.sm),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(AppDesignSystem.lg),
                decoration: AppDesignSystem.cardDecoration(context),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppDesignSystem.sm),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                      ),
                      child: const Icon(Icons.access_time, size: 20, color: Color(0xFF6366F1)),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${pomodoroSessions * 25}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6366F1),
                          ),
                        ),
                        Text('Minutes', style: AppDesignSystem.caption(context)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Color resolver ──────────────────────────────────────

  /// Resolve màu thanh bar từ label.
  ///
  /// Kiểm tra TaskCategory và TaskPriority enums,
  /// nếu không khớp → dùng màu mặc định (primaryColor).
  Color _resolveBarColor(
    String label,
    bool isDark,
    Color defaultColor,
  ) {
    for (final cat in TaskCategory.values) {
      if (cat.label.toLowerCase() == label.toLowerCase()) {
        return cat.color;
      }
    }
    for (final p in TaskPriority.values) {
      if (p.label.toLowerCase() == label.toLowerCase()) {
        return p.color(isDark);
      }
    }
    return defaultColor;
  }
}
