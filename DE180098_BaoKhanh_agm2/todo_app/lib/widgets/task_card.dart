import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;

/// =============================================================================
/// TASKCARD - Thẻ hiển thị thông tin công việc
/// =============================================================================
/// Widget hiển thị một công việc (Task) dưới dạng thẻ card với đầy đủ thông tin
/// như: checkbox đánh dấu hoàn thành, tên, mô tả, deadline, danh mục, độ ưu tiên,
/// và số lượng subtask.
///
/// Các props chính:
/// - [task]: Đối tượng TaskModel chứa toàn bộ dữ liệu của công việc.
/// - [onToggle]: Callback khi người dùng nhấn vào checkbox để toggle trạng thái.
/// - [onDelete]: Callback khi nhấn nút xóa công việc.
/// - [onEdit]: Callback khi nhấn nút chỉnh sửa công việc.
/// - [onStatusChanged]: Callback khi thay đổi trạng thái (To Do / Done).
/// - [onDetail]: Callback khi nhấn vào thẻ để xem chi tiết.
/// - [isDragging]: Cờ cho biết thẻ đang được kéo (drag), sẽ hiển thị màu nền khác.
/// - [showStatusRow]: Hiển thị hàng chọn trạng thái (To Do / Done) hay không.
/// - [isSelected]: Chế độ chọn nhiều (checkbox), dùng cho bulk selection.
/// - [onSelect]: Callback khi nhấn checkbox chọn trong chế độ bulk selection.
/// - [isKanban]: Chế độ Kanban - khi true, công việc hoàn thành KHÔNG hiển thị
///   gạch ngang (strikethrough), để giữ UI đồng nhất trên Kanban board.
///
/// Logic render chính:
/// 1. Container chính với AnimatedContainer để có animation mượt khi thay đổi.
/// 2. Màu nền thay đổi theo trạng thái: dragging (xanh nhạt), selected (tím nhạt),
///    hoặc mặc định theo theme.
/// 3. Hàng trên cùng: checkbox + tên công việc + nút edit/delete.
/// 4. Hàng dưới: badges hiển thị độ ưu tiên, danh mục, deadline, subtask count.
/// 5. Hàng trạng thái (optional): chọn To Do / Done.
/// =============================================================================
class TaskCard extends StatelessWidget {
  /// Đối tượng TaskModel chứa dữ liệu công việc cần hiển thị.
  /// Chứa: id, name, description, category, priority, deadline, subtasks, status...
  final TaskModel task;

  /// Callback khi người dùng nhấn vào checkbox để toggle trạng thái hoàn thành.
  /// Nếu null, checkbox sẽ không hiển thị (trừ khi đang ở chế độ select).
  final VoidCallback? onToggle;

  /// Callback khi nhấn nút xóa công việc.
  /// Hiển thị icon thùng rác màu đỏ.
  final VoidCallback? onDelete;

  /// Callback khi nhấn nút chỉnh sửa công việc.
  /// Hiển thị icon bút chì màu tím.
  final VoidCallback? onEdit;

  /// Callback khi thay đổi trạng thái công việc (To Do / Done).
  /// Chỉ hoạt động khi [showStatusRow] = true.
  final Function(TaskStatus)? onStatusChanged;

  /// Callback khi nhấn vào thẻ để xem chi tiết.
  /// Thường dùng khi không có onToggle.
  final VoidCallback? onDetail;

  /// Cờ cho biết thẻ đang được kéo (drag). Khi true:
  /// - Màu nền chuyển sang xanh nhạt/sáng tùy theme.
  /// - Border có màu tím đậm hơn.
  /// - Box shadow tăng cường với độ blur lớn hơn.
  final bool isDragging;

  /// Hiển thị hàng chọn trạng thái (To Do / Done) phía dưới hay không.
  /// Mặc định là false.
  final bool showStatusRow;

  /// Chế độ chọn nhiều (bulk selection mode).
  /// Khi true, hiển thị checkbox vuông thay vì checkbox tròn.
  final bool isSelected;

  /// Callback khi nhấn checkbox chọn trong chế độ bulk selection.
  /// Chỉ hoạt động khi [isSelected] hoặc [onSelect] được set.
  final VoidCallback? onSelect;

  /// Chế độ Kanban Board.
  /// Khi true, công việc đã hoàn thành KHÔNG hiển thị strikethrough (gạch ngang).
  /// Điều này giữ UI đồng nhất trên Kanban board vì task vẫn hiển thị ở cột Done.
  final bool isKanban;

  const TaskCard({
    super.key,
    required this.task,
    this.onToggle,
    this.onDelete,
    this.onEdit,
    this.onStatusChanged,
    this.onDetail,
    this.isDragging = false,
    this.showStatusRow = false,
    this.isSelected = false,
    this.onSelect,
    this.isKanban = false,
  });

  @override
  Widget build(BuildContext context) {
    // Lấy theme và màu sắc cơ bản
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    // Lấy màu theo độ ưu tiên (cao = đỏ, trung bình = vàng, thấp = xanh lá)
    final priorityColor = task.priority.color(isDark);

    // Container chính có animation mượt 200ms khi thay đổi props
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      // Decoration thay đổi theo trạng thái:
      // - isDragging: nền xanh nhạt với border tím
      // - isSelected: nền tím nhạt với border tím đậm
      // - Mặc định: nền theo theme với border nhạt
      decoration: BoxDecoration(
        color: isDragging
            ? (isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE))
            : (isSelected
                ? primaryColor.withValues(alpha: isDark ? 0.15 : 0.08)
                : AppDesignSystem.getCardBackground(context)),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(
          color: isSelected
              ? primaryColor
              : (isDragging
                  ? primaryColor
                  : AppDesignSystem.getCardBorderColor(context)),
          width: isSelected ? 2 : 1,
        ),
        // Shadow thay đổi khi dragging để tạo hiệu ứng nổi
        boxShadow: isDragging
            ? [
                BoxShadow(
                  color: primaryColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        // InkWell để có ripple effect khi tap
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          // Tap vào thẻ: ưu tiên onDetail, sau đó onToggle
          onTap: onDetail ?? onToggle,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignSystem.md,
              vertical: AppDesignSystem.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ============== HÀNG CHÍNH: Checkbox + Tên + Actions ==============
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- Checkbox / Selection ----
                    if (onSelect != null) ...[
                      // Chế độ bulk selection: checkbox vuông
                      GestureDetector(
                        onTap: onSelect,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(right: AppDesignSystem.sm, top: 2),
                          decoration: BoxDecoration(
                            color: isSelected ? primaryColor : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm - 2),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : (isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)),
                              width: 2,
                            ),
                          ),
                          // Hiển thị dấu tick khi được chọn
                          child: isSelected
                              ? const Icon(Icons.check, size: 12, color: Colors.white)
                              : null,
                        ),
                      ),
                    ] else if (onToggle != null) ...[
                      // Chế độ toggle thông thường: checkbox tròn
                      GestureDetector(
                        onTap: onToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 20,
                          height: 20,
                          margin: const EdgeInsets.only(right: AppDesignSystem.sm, top: 2),
                          decoration: BoxDecoration(
                            color: task.isCompleted
                                ? const Color(0xFF2DC653)  // Xanh lá khi hoàn thành
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: task.isCompleted
                                  ? const Color(0xFF2DC653)
                                  : (isDark ? const Color(0xFF475569) : const Color(0xFF94A3B8)),
                              width: 2,
                            ),
                          ),
                          child: task.isCompleted
                              ? const Icon(Icons.check, size: 12, color: Colors.white)
                              : null,
                        ),
                      ),
                    ],
                    // ---- Tên và Mô tả công việc ----
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tên công việc
                          Text(
                            task.name,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              // Nếu hoàn thành VÀ KHÔNG phải chế độ Kanban -> gạch ngang
                              color: task.isCompleted && !isKanban
                                  ? AppDesignSystem.getTextColorSecondary(context)
                                  : AppDesignSystem.getTextColorPrimary(context),
                              decoration: task.isCompleted && !isKanban
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: AppDesignSystem.getTextColorSecondary(context),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // Mô tả (nếu có)
                          if (task.description.isNotEmpty) ...[
                            const SizedBox(height: AppDesignSystem.xs),
                            Text(
                              task.description,
                              style: TextStyle(
                                fontSize: 12,
                                color: task.isCompleted && !isKanban
                                    ? AppDesignSystem.getTextColorSecondary(context).withValues(alpha: 0.6)
                                    : AppDesignSystem.getTextColorSecondary(context),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    // ---- Nút Edit/Delete (nếu có) ----
                    if (onSelect == null || onEdit != null || onDelete != null) ...[
                      const SizedBox(width: AppDesignSystem.sm),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Nút Edit
                          if (onEdit != null)
                            IconButton(
                              onPressed: onEdit,
                              icon: const Icon(Icons.edit_outlined),
                              iconSize: 16,
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                              color: primaryColor.withValues(alpha: 0.8),
                              splashRadius: 16,
                              tooltip: 'Edit',
                            ),
                          // Nút Delete
                          if (onDelete != null) ...[
                            const SizedBox(width: AppDesignSystem.xs),
                            IconButton(
                              onPressed: onDelete,
                              icon: const Icon(Icons.delete_outline),
                              iconSize: 16,
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                              color: const Color(0xFFFF6B6B),
                              splashRadius: 16,
                              tooltip: 'Delete',
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDesignSystem.sm + 2),
                // ============== HÀNG BADGES: Priority + Category + Deadline + Subtasks ==============
                Row(
                  children: [
                    // Offset để căn chỉnh với checkbox phía trên
                    if (onSelect != null || onToggle != null)
                      const SizedBox(width: 28),
                    Expanded(
                      child: Wrap(
                        spacing: AppDesignSystem.xs * 1.5,
                        runSpacing: AppDesignSystem.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Badge độ ưu tiên (màu đỏ/vàng/xanh)
                          _buildPriorityBadge(priorityColor, isDark),
                          // Badge danh mục (Work/Personal/Study/Health)
                          _buildCategoryBadge(isDark),
                          // Badge deadline (nếu có)
                          if (task.deadline != null)
                            _buildDeadlineBadge(isDark),
                          // Badge số subtask đã hoàn thành
                          if (task.subtasks.isNotEmpty)
                            _buildSubtaskBadge(context),
                        ],
                      ),
                    ),
                  ],
                ),
                // ============== HÀNG TRẠNG THÁI: To Do / Done (optional) ==============
                if (showStatusRow && onStatusChanged != null) ...[
                  const SizedBox(height: AppDesignSystem.sm + 2),
                  Row(
                    children: [
                      if (onSelect != null || onToggle != null)
                        const SizedBox(width: 28),
                      Expanded(
                        child: _buildStatusRow(context, isDark, primaryColor),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Xây dựng badge hiển thị độ ưu tiên của công việc.
  /// - High: màu đỏ (urgency cao)
  /// - Medium: màu vàng cam
  /// - Low: màu xanh lá
  ///
  /// [color]: Màu sắc được tính toán từ priority
  /// [isDark]: Theme hiện tại (dark/light)
  Widget _buildPriorityBadge(Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.1),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        border: Border.all(
          color: color.withValues(alpha: isDark ? 0.3 : 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Chấm tròn màu theo priority
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              task.priority.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng badge hiển thị danh mục của công việc.
  /// - Work: màu tím
  /// - Personal: màu xanh dương
  /// - Study: màu cam
  /// - Health: màu hồng
  ///
  /// Hiển thị icon và tên danh mục.
  Widget _buildCategoryBadge(bool isDark) {
    final catColor = task.category.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: catColor.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        border: Border.all(
          color: catColor.withValues(alpha: isDark ? 0.3 : 0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(task.category.icon, size: 10, color: catColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              task.category.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: catColor,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng badge hiển thị deadline của công việc.
  /// - Nếu deadline đã qua: hiển thị màu đỏ với icon warning
  /// - Nếu còn hạn: hiển thị màu xám với icon calendar
  ///
  /// Sử dụng hàm [task.isOverdue] để kiểm tra đã quá hạn hay chưa.
  Widget _buildDeadlineBadge(bool isDark) {
    final isOverdue = task.isOverdue;
    final color = isOverdue
        ? const Color(0xFFFF6B6B)
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));
    final bgColor = isOverdue
        ? const Color(0xFFFF6B6B).withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final borderColor = isOverdue
        ? const Color(0xFFFF6B6B).withValues(alpha: 0.3)
        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue ? Icons.warning_amber_rounded : Icons.calendar_today_outlined,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              app_utils.formatDateTime(task.deadline),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng badge hiển thị số lượng subtask đã hoàn thành.
  /// Format: "3/5 Subtasks"
  /// - Nếu tất cả hoàn thành: màu xanh lá
  /// - Nếu còn pending: màu xám
  Widget _buildSubtaskBadge(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completed = task.completedSubtasksCount;
    final total = task.subtasks.length;
    final allDone = completed == total;

    final color = allDone
        ? const Color(0xFF2DC653)
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));
    final bgColor = allDone
        ? const Color(0xFF2DC653).withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final borderColor = allDone
        ? const Color(0xFF2DC653).withValues(alpha: 0.3)
        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
        border: Border.all(color: borderColor, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_box_outlined, size: 10, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '$completed/$total Subtasks',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng hàng chọn trạng thái To Do / Done.
  /// Chỉ hiển thị khi [showStatusRow] = true.
  /// Cho phép thay đổi trạng thái bằng cách tap vào từng option.
  Widget _buildStatusRow(BuildContext context, bool isDark, Color primaryColor) {
    final statuses = [
      (TaskStatus.todo, 'To Do'),
      (TaskStatus.done, 'Done'),
    ];

    return Row(
      children: statuses.map((s) {
        final isActive = task.status == s.$1;
        final color = _statusColor(s.$1);
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: s.$1 != TaskStatus.done ? AppDesignSystem.xs : 0,
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
              onTap: () => onStatusChanged!(s.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 6),
                decoration: BoxDecoration(
                  color: isActive
                      ? color.withValues(alpha: isDark ? 0.15 : 0.08)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                  border: Border.all(
                    color: isActive
                        ? color
                        : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    width: isActive ? 1.5 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    s.$2,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                      color: isActive
                          ? color
                          : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Lấy màu sắc theo trạng thái công việc.
  /// - To Do: màu teal (xanh ngọc)
  /// - Done: màu xanh lá
  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return const Color(0xFF0D9488);
      case TaskStatus.done:
        return const Color(0xFF2DC653);
    }
  }
}
