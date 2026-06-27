import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/widgets/task_card.dart';
import 'package:todo_app/widgets/task_detail_dialog.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;

/*
 * Màn hình Kanban Board - Hiển thị công việc dưới dạng bảng Kanban
 * 
 * Mục đích: Cung cấp giao diện quản lý công việc trực quan với 2 cột chính:
 * - Cột "To Do" (Cần làm): Chứa các công việc chưa hoàn thành
 * - Cột "Done" (Hoàn thành): Chứa các công việc đã hoàn thành
 * 
 * Tính năng chính:
 * - Drag and drop: Kéo thả công việc giữa các cột để thay đổi trạng thái
 * - Responsive: Tự động điều chỉnh layout theo kích thước màn hình
 * - Dismissible: Vuốt sang phải để sửa, vuốt sang trái để xóa
 * - Compact mode: Hiển thị thu gọn trên màn hình hẹp
 * 
 * Các widget nội bộ:
 * - _BoardColumn: Widget cột trong bảng Kanban
 * - _CompactTaskCard: Widget thẻ công việc thu gọn cho chế độ Kanban
 */
class KanbanBoardScreen extends StatelessWidget {
  // Danh sách công việc cần hiển thị
  final List<TaskModel> tasks;
  
  // Ngày được chọn (để lọc công việc theo ngày nếu cần)
  final DateTime selectedDate;
  
  // Callback khi ngày thay đổi
  final void Function(DateTime) onDateChanged;
  
  // Callback khi trạng thái công việc thay đổi (ví dụ: kéo thả sang cột khác)
  final void Function(TaskModel, TaskStatus) onStatusChanged;
  
  // Callback khi toggle hoàn thành công việc
  final void Function(TaskModel) onToggle;
  
  // Callback khi xóa công việc
  final void Function(TaskModel) onDelete;
  
  // Callback khi sửa công việc
  final void Function(TaskModel) onEdit;
  
  // Callback khi danh sách subtask thay đổi
  final void Function(TaskModel, List<SubTaskModel>) onSubtasksChanged;

  const KanbanBoardScreen({
    super.key,
    required this.tasks,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onStatusChanged,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onSubtasksChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Phần nội dung chính của bảng Kanban
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Xác định đây có phải màn hình rộng hay không (>= 600px)
              // Màn hình rộng sẽ có khoảng cách giữa các cột lớn hơn
              final isWide = constraints.maxWidth >= 600;
              
              if (isWide) {
                // Layout cho màn hình rộng: 2 cột với khoảng cách 16px
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Duyệt qua 2 trạng thái: To Do và Done
                      for (final status in [TaskStatus.todo, TaskStatus.done]) ...[
                        // Mỗi cột chiếm 1 nửa không gian
                        Expanded(
                          child: _BoardColumn(
                            status: status,
                            // Lọc công việc theo trạng thái tương ứng
                            tasks: _getTasksForStatus(status),
                            onStatusChanged: onStatusChanged,
                            onToggle: onToggle,
                            onDelete: onDelete,
                            onEdit: onEdit,
                            // Hiển thị dialog chi tiết khi tap vào công việc
                            onDetail: (task) => _showDetailDialog(context, task),
                          ),
                        ),
                        // Thêm khoảng cách giữa 2 cột (trừ cột cuối cùng)
                        if (status != TaskStatus.done) const SizedBox(width: 16),
                      ],
                    ],
                  ),
                );
              } else {
                // Layout cho màn hình hẹp: 2 cột với khoảng cách 8px
                // Phù hợp với điện thoại di động
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final status in [TaskStatus.todo, TaskStatus.done]) ...[
                        Expanded(
                          child: _BoardColumn(
                            status: status,
                            tasks: _getTasksForStatus(status),
                            onStatusChanged: onStatusChanged,
                            onToggle: onToggle,
                            onDelete: onDelete,
                            onEdit: onEdit,
                            onDetail: (task) => _showDetailDialog(context, task),
                          ),
                        ),
                        if (status != TaskStatus.done) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }

  // Lọc và trả về danh sách công việc theo trạng thái
  // - TaskStatus.todo: Các công việc chưa hoàn thành
  // - TaskStatus.done: Các công việc đã hoàn thành
  List<TaskModel> _getTasksForStatus(TaskStatus status) {
    return tasks.where((t) => t.status == status).toList();
  }

  // Hiển thị dialog chi tiết công việc
  // Dialog cho phép xem, sửa, xóa và thay đổi trạng thái công việc
  void _showDetailDialog(BuildContext context, TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => TaskDetailDialog(
        task: task,
        onToggle: () => onToggle(task),
        onEdit: () => onEdit(task),
        onDelete: () => onDelete(task),
        onStatusChanged: (s) => onStatusChanged(task, s),
        onSubtasksChanged: (subtasks) => onSubtasksChanged(task, subtasks),
      ),
    );
  }
}


/*
 * Widget _BoardColumn - Cột trong bảng Kanban
 * 
 * Mỗi cột hiển thị một nhóm công việc có cùng trạng thái
 * Cột hỗ trợ drag and drop để nhận công việc từ cột khác
 * 
 * Cấu trúc:
 * - Header: Tiêu đề cột + số lượng công việc
 * - Body: Danh sách công việc hoặc placeholder "Drop here"
 * - Màu sắc: Thay đổi theo trạng thái và theme (sáng/tối)
 */
class _BoardColumn extends StatelessWidget {
  // Trạng thái của cột này (todo hoặc done)
  final TaskStatus status;
  
  // Danh sách công việc trong cột
  final List<TaskModel> tasks;
  
  // Callback khi thay đổi trạng thái công việc (khi drop)
  final void Function(TaskModel, TaskStatus) onStatusChanged;
  
  // Callback khi toggle hoàn thành
  final void Function(TaskModel) onToggle;
  
  // Callback khi xóa công việc
  final void Function(TaskModel) onDelete;
  
  // Callback khi sửa công việc
  final void Function(TaskModel) onEdit;
  
  // Callback khi xem chi tiết công việc
  final void Function(TaskModel) onDetail;

  const _BoardColumn({
    required this.status,
    required this.tasks,
    required this.onStatusChanged,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onDetail,
  });

  // Xác định màu nền của cột dựa trên trạng thái và theme
  // - To Do: Màu xanh nhạt (teal)
  // - Done: Màu xanh lục nhạt
  // Màu sắc thay đổi giữa chế độ sáng và tối
  Color _columnColor(bool isDark) {
    switch (status) {
      case TaskStatus.todo:
        // Màu xanh ngọc cho cột "Cần làm"
        return isDark ? const Color(0xFF132A2A) : const Color(0xFFF0FDF9);
      case TaskStatus.done:
        // Màu xanh lục nhạt cho cột "Hoàn thành"
        return isDark ? const Color(0xFF0F2516) : const Color(0xFFF0FDF4);
    }
  }

  // Lấy màu accent (nhấn mạnh) cho cột dựa trên trạng thái
  // Màu này được dùng cho viền, icon và badge
  Color _accentColor() {
    switch (status) {
      case TaskStatus.todo: 
        // Màu teal cho cột To Do
        return const Color(0xFF0D9488);
      case TaskStatus.done: 
        // Màu xanh lục cho cột Done
        return const Color(0xFF2DC653);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kiểm tra theme hiện tại (sáng hoặc tối)
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = _accentColor();

    // DragTarget cho phép cột này nhận công việc được kéo vào
    // Khi công việc được thả vào, callback onStatusChanged sẽ được gọi
    return DragTarget<TaskModel>(
      // Xử lý khi công việc được thả vào cột
      onAcceptWithDetails: (details) => onStatusChanged(details.data, status),
      // Cho phép nhận mọi công việc (luôn trả về true)
      onWillAcceptWithDetails: (_) => true,
      builder: (context, candidateData, rejectedData) {
        // Kiểm tra xem có công việc đang được kéo qua cột này không
        final hovering = candidateData.isNotEmpty;
        
        return AnimatedContainer(
          // Hiệu ứng animation khi hover (200ms)
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            // Đổi màu nền khi có công việc đang được kéo qua
            color: hovering ? accent.withValues(alpha: isDark ? 0.15 : 0.08) : _columnColor(isDark),
            // Bo góc tròn
            borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
            // Viền: màu accent khi hover, màu border thường khi không
            border: Border.all(
              color: hovering 
                  ? accent 
                  : (isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0)),
              width: hovering ? 2 : 1,
            ),
            // Đổ bóng nhẹ
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.01),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Kiểm tra nếu cột quá hẹp (< 180px) thì hiển thị chế độ compact
              final isNarrow = constraints.maxWidth < 180;
              
              return Column(
                children: [
                  // ===== PHẦN HEADER CỦA CỘT =====
                  Container(
                    padding: EdgeInsets.all(isNarrow ? AppDesignSystem.xs : AppDesignSystem.md),
                    child: Row(
                      children: [
                        // Icon trạng thái (chấm tròn màu)
                        Container(
                          width: isNarrow ? 8 : 10,
                          height: isNarrow ? 8 : 10,
                          decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                        ),
                        SizedBox(width: isNarrow ? AppDesignSystem.xs : AppDesignSystem.sm),
                        
                        // Tiêu đề cột
                        Expanded(
                          child: Text(
                            // Hiển thị tên ngắn nếu cột hẹp
                            isNarrow ? _shortLabel(status) : status.label,
                            style: TextStyle(
                              fontSize: isNarrow ? 11 : 14,
                              fontWeight: FontWeight.bold,
                              color: AppDesignSystem.getTextColorPrimary(context),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        
                        // Badge hiển thị số lượng công việc
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isNarrow ? AppDesignSystem.xs * 1.5 : AppDesignSystem.sm,
                            vertical: isNarrow ? 1 : 3,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${tasks.length}',
                            style: TextStyle(
                              fontSize: isNarrow ? 10 : 12,
                              fontWeight: FontWeight.bold,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // ===== PHẦN BODY: DANH SÁCH CÔNG VIỆC =====
                  Expanded(
                    child: tasks.isEmpty
                        // Nếu không có công việc: hiển thị placeholder "Drop here"
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.move_down,
                                  size: isNarrow ? 20 : 32,
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFCBD5E1),
                                ),
                                SizedBox(height: isNarrow ? AppDesignSystem.xs : AppDesignSystem.sm),
                                Text(
                                  'Drop here',
                                  style: TextStyle(
                                    fontSize: isNarrow ? 10 : 12,
                                    color: AppDesignSystem.getTextColorSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          )
                        // Nếu có công việc: hiển thị danh sách
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(
                              isNarrow ? AppDesignSystem.xs : AppDesignSystem.sm,
                              0,
                              isNarrow ? AppDesignSystem.xs : AppDesignSystem.sm,
                              AppDesignSystem.sm,
                            ),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              // Tính toán chiều rộng cho feedback khi kéo
                              final feedbackWidth = constraints.maxWidth - (isNarrow ? 8 : 16);
                              
                              return Padding(
                                padding: EdgeInsets.only(bottom: isNarrow ? AppDesignSystem.xs : AppDesignSystem.sm),
                                child: LongPressDraggable<TaskModel>(
                                  data: task,
                                  // Widget hiển thị khi đang kéo công việc
                                  feedback: Material(
                                    elevation: 8,
                                    borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                                    color: Colors.transparent,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                                      child: SizedBox(
                                        width: feedbackWidth,
                                        child: TaskCard(
                                          task: task,
                                          onToggle: () {},
                                          onDelete: () {},
                                          onEdit: () {},
                                          onStatusChanged: (_) {},
                                          isDragging: true,
                                          isKanban: true,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Widget hiển thị tại vị trí ban đầu khi đang kéo
                                  childWhenDragging: Opacity(
                                    opacity: 0.4,
                                    child: TaskCard(
                                      task: task,
                                      onToggle: () {},
                                      onDelete: () {},
                                      onEdit: () {},
                                      onStatusChanged: (_) {},
                                      onDetail: () => onDetail(task),
                                      isKanban: true,
                                    ),
                                  ),
                                  // Widget chính với Dismissible để vuốt sửa/xóa
                                  child: Dismissible(
                                    key: Key('dismiss_${task.id}'),
                                    // Hướng vuốt: ngang (trái-phải)
                                    direction: DismissDirection.horizontal,
                                    // Xác nhận trước khi thực hiện hành động
                                    confirmDismiss: (direction) async {
                                      if (direction == DismissDirection.startToEnd) {
                                        // Vuốt phải -> Mở dialog sửa
                                        onEdit(task);
                                        return false; // Không dismiss
                                      } else if (direction == DismissDirection.endToStart) {
                                        // Vuốt trái -> Xóa công việc
                                        onDelete(task);
                                        return false; // Không dismiss
                                      }
                                      return false;
                                    },
                                    // Background khi vuốt từ trái sang phải (sửa)
                                    background: Container(
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary,
                                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                                      ),
                                      child: const Icon(Icons.edit_outlined, color: Colors.white),
                                    ),
                                    // Background khi vuốt từ phải sang trái (xóa)
                                    secondaryBackground: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF6B6B),
                                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                                      ),
                                      child: const Icon(Icons.delete_outline, color: Colors.white),
                                    ),
                                    // Widget thẻ công việc thu gọn
                                    child: _CompactTaskCard(
                                      task: task,
                                      onToggle: () => onToggle(task),
                                      onDelete: () => onDelete(task),
                                      onEdit: () => onEdit(task),
                                      onDetail: () => onDetail(task),
                                      compact: isNarrow,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  // Trả về nhãn ngắn cho cột (dùng khi cột hẹp)
  String _shortLabel(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo: return 'To Do';
      case TaskStatus.done: return 'Done';
    }
  }
}


/*
 * Widget _CompactTaskCard - Thẻ công việc thu gọn cho chế độ Kanban
 * 
 * Hiển thị thông tin cơ bản của công việc với kích thước nhỏ gọn
 * Phù hợp với không gian hạn chế trong bảng Kanban
 * 
 * Thông tin hiển thị:
 * - Tên công việc (bắt buộc)
 * - Mô tả ngắn (nếu có)
 * - Badge danh mục (category)
 * - Badge deadline (nếu có)
 * - Badge subtask (số subtask đã hoàn thành)
 */
class _CompactTaskCard extends StatelessWidget {
  // Công việc cần hiển thị
  final TaskModel task;
  
  // Callback khi toggle hoàn thành
  final VoidCallback onToggle;
  
  // Callback khi xóa công việc
  final VoidCallback onDelete;
  
  // Callback khi sửa công việc
  final VoidCallback onEdit;
  
  // Callback khi xem chi tiết công việc
  final VoidCallback onDetail;
  
  // Chế độ hiển thị thu gọn (khi cột quá hẹp)
  final bool compact;

  const _CompactTaskCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onDetail,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Lấy màu theo mức độ ưu tiên của công việc
    final priorityColor = task.priority.color(isDark);

    return GestureDetector(
      // Tap vào thẻ để xem chi tiết
      onTap: onDetail,
      child: Container(
        decoration: BoxDecoration(
          // Màu nền thẻ theo theme
          color: AppDesignSystem.getCardBackground(context),
          // Bo góc tròn
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          // Viền thẻ
          border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
          // Đổ bóng nhẹ
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 4,
              offset: const Offset(0, 1),
            )
          ],
        ),
        // Padding tùy theo chế độ compact hay không
        padding: EdgeInsets.all(compact ? AppDesignSystem.xs * 1.5 : AppDesignSystem.sm + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ===== HÀNG 1: Icon ưu tiên + Tên công việc =====
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Chấm tròn màu biểu thị mức độ ưu tiên
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 4, right: 6),
                  decoration: BoxDecoration(
                    color: priorityColor,
                    shape: BoxShape.circle,
                  ),
                ),
                // Tên công việc (tối đa 2 dòng)
                Expanded(
                  child: Text(
                    task.name,
                    style: TextStyle(
                      fontSize: compact ? 11 : 13,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorPrimary(context),
                      decoration: null,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            
            // ===== HÀNG 2: Mô tả (nếu có) =====
            if (task.description.isNotEmpty) ...[
              const SizedBox(height: AppDesignSystem.xs),
              Padding(
                padding: const EdgeInsets.only(left: 14),
                child: Text(
                  task.description,
                  style: TextStyle(
                    fontSize: compact ? 9 : 11,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            
            // ===== HÀNG 3: Các badge thông tin =====
            const SizedBox(height: AppDesignSystem.sm),
            Padding(
              padding: const EdgeInsets.only(left: 14),
              child: Wrap(
                spacing: AppDesignSystem.xs,
                runSpacing: AppDesignSystem.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  // Badge danh mục công việc
                  _buildMiniCategoryBadge(isDark),
                  
                  // Badge deadline (nếu có deadline)
                  if (task.deadline != null)
                    _buildMiniDeadlineBadge(isDark),
                  
                  // Badge subtask (nếu có subtask)
                  if (task.subtasks.isNotEmpty)
                    _buildMiniSubtaskBadge(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
   * Tạo badge thu gọn cho danh mục công việc
   * Hiển thị icon và tên danh mục với màu tương ứng
   */
  Widget _buildMiniCategoryBadge(bool isDark) {
    final catColor = task.category.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: catColor.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(task.category.icon, size: 8, color: catColor),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              task.category.label,
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: catColor),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /*
   * Tạo badge thu gọn cho deadline
   * - Màu đỏ nếu đã quá hạn
   * - Màu xám nếu chưa quá hạn
   * Hiển thị thời gian còn lại hoặc đã quá bao lâu
   */
  Widget _buildMiniDeadlineBadge(bool isDark) {
    final isOverdue = task.isOverdue;
    // Chọn màu: đỏ nếu quá hạn, xám nếu chưa
    final color = isOverdue
        ? const Color(0xFFFF6B6B)
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));
    final bgColor = isOverdue
        ? const Color(0xFFFF6B6B).withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue ? Icons.warning_amber_rounded : Icons.calendar_today_outlined,
            size: 8,
            color: color,
          ),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              // Chế độ compact: chỉ hiển thị ngày
              // Chế độ bình thường: hiển thị ngày và giờ
              compact ? app_utils.formatDate(task.deadline) : app_utils.formatDateTime(task.deadline),
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: color),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  /*
   * Tạo badge thu gọn cho subtask
   * Hiển thị số subtask đã hoàn thành / tổng số subtask
   * Màu xanh lục nếu tất cả đã hoàn thành
   */
  Widget _buildMiniSubtaskBadge(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final completed = task.completedSubtasksCount;
    final total = task.subtasks.length;
    final allDone = completed == total;
    
    // Chọn màu: xanh lục nếu tất cả done, xám nếu chưa
    final color = allDone 
        ? const Color(0xFF2DC653) 
        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B));
    final bgColor = allDone
        ? const Color(0xFF2DC653).withValues(alpha: isDark ? 0.15 : 0.08)
        : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_box_outlined, size: 8, color: color),
          const SizedBox(width: 2),
          Flexible(
            child: Text(
              '$completed/$total',
              style: TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: color),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
