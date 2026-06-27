import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// Widget hiển thị danh sách công việc được đề xuất dựa trên thời tiết hiện tại
/// Các công việc phù hợp với thời tiết (ví dụ: công việc ngoài trời khi trời đẹp)
/// sẽ được hiển thị tại đây để người dùng dễ dàng nhận biết và thực hiện
class OutdoorTaskCard extends StatelessWidget {
  /// Danh sách công việc được đề xuất dựa trên thời tiết
  final List<TaskModel> recommendedTasks;
  /// Callback khi người dùng toggle checkbox hoàn thành công việc
  final void Function(TaskModel) onToggle;
  /// Callback khi người dùng nhấn nút chỉnh sửa công việc
  final void Function(TaskModel) onEdit;

  const OutdoorTaskCard({
    super.key,
    required this.recommendedTasks,
    required this.onToggle,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.lg),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(
          color: AppDesignSystem.getCardBorderColor(context),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Header với icon và tiêu đề
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDesignSystem.xs * 1.5),
                decoration: BoxDecoration(
                  color: const Color(0xFF2DC653).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                ),
                child: const Icon(
                  Icons.star_outline,
                  color: Color(0xFF2DC653),
                  size: 16,
                ),
              ),
              const SizedBox(width: AppDesignSystem.sm),
              Text(
                'Công việc ưu tiên thời tiết',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppDesignSystem.getTextColorPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignSystem.md),

          /// Hiển thị thông báo nếu không có công việc nào được đề xuất
          if (recommendedTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppDesignSystem.md),
              child: Center(
                child: Text(
                  'Không có công việc cụ thể được đề xuất cho thời tiết này.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
              ),
            )
          /// Hiển thị danh sách công việc được đề xuất
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recommendedTasks.length,
              itemBuilder: (context, index) {
                final task = recommendedTasks[index];
                return _buildCompactTaskItem(context, task, isDark);
              },
            ),
        ],
      ),
    );
  }

  /// Xây dựng item công việc dạng compact với checkbox, tên, mức ưu tiên và danh mục
  Widget _buildCompactTaskItem(BuildContext context, TaskModel task, bool isDark) {
    final categoryColor = task.category.color;
    final priorityColor = task.priority.color(isDark);
    
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppDesignSystem.sm),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        side: BorderSide(
          color: AppDesignSystem.getCardBorderColor(context),
        ),
      ),
      color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.md, vertical: 2),
        /// Checkbox để toggle trạng thái hoàn thành
        leading: Checkbox(
          value: task.isCompleted,
          activeColor: categoryColor,
          onChanged: (_) => onToggle(task),
        ),
        /// Tên công việc với gạch ngang khi hoàn thành
        title: Text(
          task.name,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted 
                ? AppDesignSystem.getTextColorSecondary(context) 
                : AppDesignSystem.getTextColorPrimary(context),
          ),
        ),
        /// Dòng con hiển thị mức ưu tiên và danh mục
        subtitle: Row(
          children: [
            /// Chỉ báo mức ưu tiên
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: priorityColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 4),
            Text(
              task.priority.label,
              style: TextStyle(fontSize: 10, color: priorityColor),
            ),
            const SizedBox(width: 10),
            Icon(task.category.icon, size: 10, color: categoryColor),
            const SizedBox(width: 4),
            Text(
              task.category.label,
              style: TextStyle(fontSize: 10, color: categoryColor),
            ),
          ],
        ),
        /// Nút chỉnh sửa công việc
        trailing: IconButton(
          icon: Icon(Icons.edit_note, size: 18, color: AppDesignSystem.getTextColorSecondary(context)),
          onPressed: () => onEdit(task),
        ),
      ),
    );
  }
}
