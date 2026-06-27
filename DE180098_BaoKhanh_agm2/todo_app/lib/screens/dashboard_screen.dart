import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/models/weather_model.dart';
import 'package:todo_app/models/recommendation_model.dart';
import 'package:todo_app/services/location_service.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;
import 'package:todo_app/widgets/weather_card.dart';
import 'package:todo_app/widgets/advice_card.dart';

/// Màn hình tổng quan hiển thị thông tin công việc, thời tiết và lời khuyên AI.
class DashboardScreen extends StatelessWidget {
  final List<TaskModel> tasks;
  final String username;
  final void Function(TaskModel) onToggle;
  final void Function(TaskModel) onEdit;
  final VoidCallback? onMenuPressed;
  final void Function(int subTab, int deadlineFilter) onNavigateToTasks;
  final CachedLocation? sessionLocation;
  final WeatherModel? sessionWeather;
  final RecommendationModel? sessionAdvice;
  final bool adviceLoading;
  final VoidCallback onRefreshAdvice;
  final VoidCallback? onChangeLocation;

  const DashboardScreen({
    super.key,
    required this.tasks,
    required this.username,
    required this.onToggle,
    required this.onEdit,
    required this.onNavigateToTasks,
    this.onMenuPressed,
    required this.sessionLocation,
    required this.sessionWeather,
    required this.sessionAdvice,
    required this.adviceLoading,
    required this.onRefreshAdvice,
    this.onChangeLocation,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: onMenuPressed != null
            ? IconButton(
                icon: const Icon(Icons.menu), 
                onPressed: onMenuPressed
              )
            : Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(Icons.home_outlined, size: 22, color: primaryColor),
              ),
        title: Text(
          'Dashboard',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => onRefreshAdvice(),
        color: primaryColor,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppDesignSystem.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome, $username!',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppDesignSystem.getTextColorPrimary(context),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                app_utils.formatDateTime(DateTime.now()),
                style: TextStyle(
                  fontSize: 13,
                  color: AppDesignSystem.getTextColorSecondary(context),
                ),
              ),
              const SizedBox(height: AppDesignSystem.lg),
              _buildTaskAlertsSummary(context, isDark),
              const SizedBox(height: AppDesignSystem.lg),
              _buildCompletionRate(context, isDark),
              const SizedBox(height: AppDesignSystem.lg),
              if (adviceLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (sessionWeather != null && sessionLocation != null) ...[
                WeatherCard(
                  weather: sessionWeather!,
                  city: sessionLocation!.city,
                  onRefresh: onRefreshAdvice,
                  onChangeLocation: onChangeLocation,
                ),
                const SizedBox(height: AppDesignSystem.lg),
              ],
              if (sessionAdvice != null) ...[
                AdviceCard(recommendation: sessionAdvice!),
                const SizedBox(height: AppDesignSystem.lg),
              ],
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }

  /// Xây dựng card hiển thị tỷ lệ hoàn thành công việc.
  Widget _buildCompletionRate(BuildContext context, bool isDark) {
    final int total = tasks.length;
    final int completed = tasks.where(
      (t) => t.isCompleted || t.status == TaskStatus.done,
    ).length;
    final double rate = total > 0 ? (completed / total) : 0.0;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.md),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('⭐', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 6),
                  Text(
                    "Completion Rate",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppDesignSystem.getTextColorPrimary(context),
                    ),
                  ),
                ],
              ),
              Text(
                '${(rate * 100).toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 8,
              backgroundColor: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            total == 0
                ? 'No tasks created yet.'
                : 'Completed $completed/$total tasks',
            style: TextStyle(
              fontSize: 12,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng phần tóm tắt các cảnh báo công việc (quá hạn và sắp đến hạn).
  Widget _buildTaskAlertsSummary(BuildContext context, bool isDark) {
    final now = DateTime.now();
    
    final overdueTasksCount = tasks.where(
      (t) => t.deadline != null && !t.isCompleted && now.isAfter(t.deadline!),
    ).length;
    
    final upcomingTasksCount = tasks.where(
      (t) =>
          t.deadline != null &&
          !t.isCompleted &&
          t.deadline!.isAfter(now) &&
          t.deadline!.isBefore(now.add(const Duration(days: 3))),
    ).length;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryAlertCard(
            context: context,
            count: overdueTasksCount,
            title: 'Overdue',
            subtitle: 'Tasks past deadline',
            icon: Icons.warning_amber_rounded,
            accentColor: const Color(0xFFFF6B6B),
            isDark: isDark,
            onTap: () => onNavigateToTasks(1, 0),
          ),
        ),
        const SizedBox(width: AppDesignSystem.md),
        Expanded(
          child: _buildSummaryAlertCard(
            context: context,
            count: upcomingTasksCount,
            title: 'Upcoming',
            subtitle: 'Due within 3 days',
            icon: Icons.event_outlined,
            accentColor: const Color(0xFFFFC857),
            isDark: isDark,
            onTap: () => onNavigateToTasks(1, 1),
          ),
        ),
      ],
    );
  }

  /// Xây dựng một ô hiển thị cảnh báo tóm tắt.
  Widget _buildSummaryAlertCard({
    required BuildContext context,
    required int count,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final hasTasks = count > 0;
    
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
          child: Container(
            padding: const EdgeInsets.all(AppDesignSystem.md),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
              border: Border.all(
                color: hasTasks
                    ? accentColor.withValues(alpha: 0.3)
                    : AppDesignSystem.getCardBorderColor(context),
                width: hasTasks ? 1.5 : 1,
              ),
              gradient: hasTasks
                  ? LinearGradient(
                      colors: [
                        accentColor.withValues(alpha: isDark ? 0.12 : 0.06),
                        accentColor.withValues(alpha: isDark ? 0.03 : 0.01),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppDesignSystem.sm + 2),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: hasTasks
                          ? [accentColor, accentColor.withValues(alpha: 0.7)]
                          : [Colors.grey.withValues(alpha: 0.3), Colors.grey.withValues(alpha: 0.1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: hasTasks
                        ? [
                            BoxShadow(
                              color: accentColor.withValues(alpha: 0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            )
                          ]
                        : null,
                  ),
                  child: Icon(
                    icon,
                    color: hasTasks ? Colors.white : AppDesignSystem.getTextColorSecondary(context),
                    size: 18,
                  ),
                ),
                const SizedBox(width: AppDesignSystem.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: hasTasks ? accentColor : AppDesignSystem.getTextColorPrimary(context),
                        ),
                      ),
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppDesignSystem.getTextColorPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: AppDesignSystem.getTextColorSecondary(context),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
