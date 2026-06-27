import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/widgets/task_card.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;

/// =============================================================================
/// KANBANBOARD - Bảng Kanban hiển thị công việc theo cột
/// =============================================================================
/// Widget chính hiển thị bảng Kanban với 2 cột: "To Do" (Việc cần làm) và
/// "Done" (Việc đã hoàn thành).
///
/// Tính năng chính:
/// - Hiển thị công việc theo ngày được chọn (lọc theo deadline).
/// - Drag-and-drop để di chuyển công việc giữa các cột.
/// - Swipe (vuốt) sang phải để chỉnh sửa, sang trái để xóa.
/// - Chế độ hiển thị compact cho màn hình nhỏ.
///
/// Cấu trúc:
/// - KanbanBoard (widget chính): Header + 2 cột
/// - _KanbanColumn (internal): Mỗi cột chứa danh sách task có thể kéo thả
/// - _CompactKanbanCard (internal): Card compact cho màn hình hẹp
/// =============================================================================

/// Widget chính của Bảng Kanban.
/// Hiển thị header với icon, tiêu đề, date picker, và 2 cột công việc.
///
/// Props:
/// - [tasks]: Danh sách tất cả công việc cần hiển thị.
/// - [selectedDate]: Ngày được chọn để lọc công việc theo deadline.
/// - [onDateChanged]: Callback khi người dùng chọn ngày khác.
/// - [onStatusChanged]: Callback khi thay đổi trạng thái công việc.
/// - [onToggle]: Callback khi toggle hoàn thành công việc.
/// - [onDelete]: Callback khi xóa công việc.
/// - [onEdit]: Callback khi chỉnh sửa công việc.
/// - [onReorder]: Callback khi kéo thả công việc sang cột khác.
class KanbanBoard extends StatelessWidget {
  /// Danh sách tất cả công việc từ database/service.
  final List<TaskModel> tasks;

  /// Ngày được chọn hiện tại để lọc công việc.
  /// Chỉ hiển thị công việc có deadline trùng với ngày này (hoặc không có deadline).
  final DateTime selectedDate;

  /// Callback khi người dùng thay đổi ngày.
  /// Gọi với ngày mới được chọn từ DatePicker.
  final void Function(DateTime) onDateChanged;

  /// Callback khi thay đổi trạng thái (To Do <-> Done).
  final void Function(TaskModel, TaskStatus) onStatusChanged;

  /// Callback khi toggle trạng thái hoàn thành của công việc.
  final void Function(TaskModel) onToggle;

  /// Callback khi xóa công việc.
  final void Function(TaskModel) onDelete;

  /// Callback khi chỉnh sửa công việc.
  final void Function(TaskModel) onEdit;

  /// Callback khi kéo thả công việc sang cột khác.
  /// Được gọi khi user thả task vào DragTarget của cột mới.
  final Function(TaskModel, TaskStatus) onReorder;

  const KanbanBoard({
    super.key,
    required this.tasks,
    required this.selectedDate,
    required this.onDateChanged,
    required this.onStatusChanged,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onReorder,
  });

  /// Lọc công việc theo ngày được chọn.
  /// Trả về danh sách công việc có deadline trùng với [selectedDate],
  /// hoặc không có deadline (để hiển thị mọi lúc).
  List<TaskModel> get _dateFilteredTasks {
    return tasks.where((t) {
      // Công việc không có deadline luôn hiển thị
      if (t.deadline == null) return true;
      // Kiểm tra deadline có trùng với ngày được chọn không
      return _isSameDay(t.deadline!, selectedDate);
    }).toList();
  }

  /// So sánh 2 ngày xem có cùng ngày/tháng/năm không.
  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final screenWidth = MediaQuery.of(context).size.width;
    // Màn hình nhỏ (< 600px) sẽ có padding giảm
    final isNarrow = screenWidth < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ============== HEADER: Icon + Tiêu đề + Date Picker ==============
        SafeArea(
          bottom: false,
          child: Row(
            children: [
              // Icon Kanban
              Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.view_kanban_outlined, size: 22, color: primaryColor),
              ),
              const SizedBox(width: 10),
              // Tiêu đề "Kanban Board"
              Text(
                'Kanban Board',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              const Spacer(),
              // Date Picker button
              _buildDatePicker(context, isDark, primaryColor),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // ============== 2 CỘT KANBAN ==============
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Duyệt qua 2 trạng thái: To Do và Done
              for (final status in TaskStatus.values)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: isNarrow ? 3 : 8),
                    child: _KanbanColumn(
                      status: status,
                      // Lọc task theo status
                      tasks: _dateFilteredTasks.where((t) => t.status == status).toList(),
                      onToggle: onToggle,
                      onDelete: onDelete,
                      onEdit: onEdit,
                      onStatusChanged: onStatusChanged,
                      onReorder: onReorder,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// Xây dựng nút Date Picker hiển thị ngày hiện tại.
  /// Nhấn vào sẽ mở DatePicker dialog.
  Widget _buildDatePicker(BuildContext context, bool isDark, Color primaryColor) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _showDatePicker(context, isDark),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_today, size: 16, color: primaryColor),
            const SizedBox(width: 6),
            Text(
              app_utils.formatDate(selectedDate),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down, size: 18, color: primaryColor),
          ],
        ),
      ),
    );
  }

  /// Hiển thị DatePicker dialog.
  /// Cho phép chọn ngày từ 2020 đến 5 năm sau.
  Future<void> _showDatePicker(BuildContext context, bool isDark) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
      builder: (context, child) {
        // Theme riêng cho DatePicker theo dark/light mode
        return Theme(
          data: isDark
              ? ThemeData.dark().copyWith(
                  colorScheme: const ColorScheme.dark(
                    primary: Color(0xFF0D9488),
                    onPrimary: Colors.white,
                    surface: Color(0xFF1E293B),
                    onSurface: Colors.white,
                  ),
                )
              : ThemeData.light().copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFF0D9488),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF0F172A),
                  ),
                ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      onDateChanged(picked);
    }
  }
}

/// =============================================================================
/// _KANBANCOLUMN - Widget internal cho mỗi cột Kanban
/// =============================================================================
/// Widget internal (private) đại diện cho một cột trong bảng Kanban.
/// Mỗi cột có thể nhận công việc được kéo vào (DragTarget).
///
/// Tính năng:
/// - Hiển thị header với tên cột và số lượng task.
/// - Danh sách công việc có thể kéo thả.
/// - Animation khi có task đang di chuyển qua (hover).
/// - Hiển thị "Drop here" khi không có task.
///
/// Cơ chế Drag-and-Drop:
/// - LongPressDraggable: Giữ lâu để bắt đầu kéo task
/// - DragTarget: Vùng nhận task được thả vào
/// =============================================================================
class _KanbanColumn extends StatelessWidget {
  /// Trạng thái của cột (To Do hoặc Done).
  final TaskStatus status;

  /// Danh sách công việc thuộc cột này.
  final List<TaskModel> tasks;

  /// Callback khi toggle hoàn thành.
  final void Function(TaskModel) onToggle;

  /// Callback khi xóa công việc.
  final void Function(TaskModel) onDelete;

  /// Callback khi chỉnh sửa công việc.
  final void Function(TaskModel) onEdit;

  /// Callback khi thay đổi trạng thái.
  final void Function(TaskModel, TaskStatus) onStatusChanged;

  /// Callback khi kéo thả công việc.
  final void Function(TaskModel, TaskStatus) onReorder;

  const _KanbanColumn({
    required this.status,
    required this.tasks,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onStatusChanged,
    required this.onReorder,
  });

  /// Lấy màu nền của cột theo trạng thái và theme.
  /// - To Do: xanh nhạt
  /// - Done: xanh lá nhạt
  Color _columnColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (status) {
      case TaskStatus.todo:
        return isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE);
      case TaskStatus.done:
        return isDark ? const Color(0xFF052E16) : const Color(0xFFF0FDF4);
    }
  }

  /// Lấy màu accent (nhấn mạnh) của cột.
  /// - To Do: màu chính (teal)
  /// - Done: màu xanh lá
  Color _accentColor(BuildContext context) {
    switch (status) {
      case TaskStatus.todo:
        return Theme.of(context).colorScheme.primary;
      case TaskStatus.done:
        return const Color(0xFF2DC653);
    }
  }

  /// Lấy nhãn ngắn cho màn hình hẹp.
  String _shortLabel(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo: return 'To Do';
      case TaskStatus.done: return 'Done';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = _accentColor(context);

    // DragTarget: vùng nhận khi kéo task vào
    return DragTarget<TaskModel>(
      onAcceptWithDetails: (details) => onReorder(details.data, status),
      onWillAcceptWithDetails: (_) => true,
      builder: (context, candidateData, rejectedData) {
        // Kiểm tra có task đang di chuyển qua không
        final isHovering = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            // Đổi màu khi có task đang hover qua
            color: isHovering ? accentColor.withValues(alpha: 0.1) : _columnColor(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isHovering ? accentColor : Colors.transparent,
              width: isHovering ? 2 : 0,
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 180;
              // Padding giảm cho màn hình nhỏ
              final listPadH = isNarrow ? 4.0 : 8.0;
              final listPadB = isNarrow ? 4.0 : 8.0;

              return Column(
                children: [
                  // ============== HEADER CỘT ==============
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                    child: Row(
                      children: [
                        // Chấm tròn màu accent
                        Container(
                          width: isNarrow ? 7 : 9,
                          height: isNarrow ? 7 : 9,
                          decoration: BoxDecoration(color: accentColor, shape: BoxShape.circle),
                        ),
                        SizedBox(width: isNarrow ? 4 : 6),
                        // Tên cột (đầy đủ hoặc ngắn tùy độ rộng)
                        Expanded(
                          child: Text(
                            isNarrow ? _shortLabel(status) : status.label,
                            style: TextStyle(
                              fontSize: isNarrow ? 10 : 12,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Badge số lượng task
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: isNarrow ? 4 : 6, vertical: isNarrow ? 1 : 2),
                          decoration: BoxDecoration(
                            color: accentColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${tasks.length}',
                            style: TextStyle(
                              fontSize: isNarrow ? 9 : 11,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // ============== DANH SÁCH TASK ==============
                  Expanded(
                    child: tasks.isEmpty
                        // Trạng thái rỗng: hiển thị "Drop here"
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.move_down,
                                  size: isNarrow ? 18 : 28,
                                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                                ),
                                SizedBox(height: isNarrow ? 4 : 6),
                                Text(
                                  'Drop here',
                                  style: TextStyle(
                                    fontSize: isNarrow ? 10 : 12,
                                    color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                                  ),
                                ),
                              ],
                            ),
                          )
                        // Danh sách task
                        : ListView.builder(
                            padding: EdgeInsets.fromLTRB(listPadH, 0, listPadH, listPadB),
                            itemCount: tasks.length,
                            itemBuilder: (context, index) {
                              final task = tasks[index];
                              // Chiều rộng feedback khi kéo
                              final feedbackWidth = constraints.maxWidth - (listPadH * 2) - 16;

                              // Hàm tạo nội dung card (dùng chung cho dragging và không)
                              Widget cardContent({bool isDragging = false}) {
                                if (isNarrow) {
                                  // Chế độ compact cho màn hình nhỏ
                                  return _CompactKanbanCard(
                                    task: task,
                                    onToggle: () => onToggle(task),
                                    onDelete: () => onDelete(task),
                                    onEdit: () => onEdit(task),
                                  );
                                }
                                // Card đầy đủ
                                return TaskCard(
                                  task: task,
                                  onToggle: () => onToggle(task),
                                  onDelete: () => onDelete(task),
                                  onEdit: () => onEdit(task),
                                  onStatusChanged: (_) {},
                                  isKanban: true,  // Không gạch ngang task hoàn thành
                                  isDragging: isDragging,
                                );
                              }

                              return Padding(
                                padding: EdgeInsets.only(bottom: isNarrow ? 4 : 6),
                                // LongPressDraggable: giữ lâu để kéo task
                                child: LongPressDraggable<TaskModel>(
                                  data: task,
                                  // Widget hiển thị khi đang kéo
                                  feedback: Material(
                                    elevation: 8,
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox(
                                      width: feedbackWidth,
                                      child: cardContent(isDragging: true),
                                    ),
                                  ),
                                  // Widget thay thế tại vị trí gốc khi đang kéo
                                  childWhenDragging: Opacity(
                                    opacity: 0.4,
                                    child: cardContent(),
                                  ),
                                  // Dismissible: vuốt để edit (phải) hoặc delete (trái)
                                  child: Dismissible(
                                    key: ValueKey('kanban_${task.id}'),
                                    direction: DismissDirection.horizontal,
                                    // Xác nhận trước khi dismiss
                                    confirmDismiss: (direction) async {
                                      if (direction == DismissDirection.startToEnd) {
                                        // Vuốt phải → mở edit
                                        onEdit(task);
                                        return false;  // Không dismiss thật sự
                                      } else {
                                        // Vuốt trái → xác nhận xóa
                                        final confirmed = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Delete Task'),
                                            content: Text('Delete "${task.name}"?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx, false),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx, true),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: const Color(0xFFFF6B6B),
                                                ),
                                                child: const Text('Delete'),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirmed == true) {
                                          onDelete(task);
                                        }
                                        return false;  // Không dismiss thật sự
                                      }
                                    },
                                    // Background khi vuốt phải (Edit)
                                    background: Container(
                                      alignment: Alignment.centerLeft,
                                      padding: const EdgeInsets.only(left: 16),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.edit,
                                            color: Theme.of(context).colorScheme.primary,
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                              color: Theme.of(context).colorScheme.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Background khi vuốt trái (Delete)
                                    secondaryBackground: Container(
                                      alignment: Alignment.centerRight,
                                      padding: const EdgeInsets.only(right: 16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF6B6B).withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              color: Color(0xFFFF6B6B),
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(width: 8),
                                          Icon(
                                            Icons.delete,
                                            color: Color(0xFFFF6B6B),
                                          ),
                                        ],
                                      ),
                                    ),
                                    child: cardContent(),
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
}

/// =============================================================================
/// _COMPACTKANBANCARD - Card compact cho màn hình nhỏ
/// =============================================================================
/// Phiên bản rút gọn của TaskCard dùng trong KanbanBoard khi màn hình hẹp.
/// Chỉ hiển thị: tên task + priority badge + deadline + nút edit/delete.
/// Tiết kiệm không gian nhưng vẫn đủ thông tin cơ bản.
/// =============================================================================
class _CompactKanbanCard extends StatelessWidget {
  /// Công việc cần hiển thị.
  final TaskModel task;

  /// Callback khi toggle hoàn thành.
  final VoidCallback onToggle;

  /// Callback khi xóa công việc.
  final VoidCallback onDelete;

  /// Callback khi chỉnh sửa công việc.
  final VoidCallback onEdit;

  const _CompactKanbanCard({
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1)),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ============== HÀNG 1: Tên + Priority ==============
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  task.name,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 3),
              // Badge priority nhỏ
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                decoration: BoxDecoration(
                  color: task.priority.color(isDark).withValues(alpha: isDark ? 0.2 : 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  task.priority.label,
                  style: TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w600,
                    color: task.priority.color(isDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          // ============== HÀNG 2: Deadline + Actions ==============
          Row(
            children: [
              // Deadline (nếu có)
              if (task.deadline != null) ...[
                Icon(
                  task.isOverdue ? Icons.warning_amber_rounded : Icons.calendar_today_outlined,
                  size: 9,
                  color: task.isOverdue
                      ? const Color(0xFFFF6B6B)
                      : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                ),
                const SizedBox(width: 3),
                Text(
                  app_utils.formatDateTime(task.deadline),
                  style: TextStyle(
                    fontSize: 8,
                    color: task.isOverdue
                        ? const Color(0xFFFF6B6B)
                        : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                  ),
                ),
              ],
              const Spacer(),
              // Nút Edit
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: onEdit,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Icon(Icons.edit_outlined, size: 13, color: primaryColor.withValues(alpha: 0.8)),
                ),
              ),
              const SizedBox(width: 1),
              // Nút Delete
              InkWell(
                borderRadius: BorderRadius.circular(4),
                onTap: onDelete,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: const Icon(Icons.delete_outline, size: 13, color: Color(0xFFFF6B6B)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
