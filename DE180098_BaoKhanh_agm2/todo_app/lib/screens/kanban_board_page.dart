/// kanban_board_page.dart — Màn hình Kanban Board (kéo-thả task).
///
/// Hiển thị task dưới dạng 3 cột Kanban:
///
/// - **To Do**: task chưa hoàn thành
/// - **In Progress**: task đang làm (tap để chuyển sang In Progress)
/// - **Done**: task đã hoàn thành
///
/// Props (từ HomeScreen):
/// - `tasks`: toàn bộ task của user
/// - `onUpdateTask`: cập nhật task (status + vị trí)
/// - `onEditTask`, `onToggle`, `onDeleteTask`: callbacks CRUD
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;

/// Widget màn hình Kanban Board.
///
/// Props được truyền từ HomeScreen.
class KanbanBoardPage extends StatefulWidget {
  final List<TaskModel> tasks;
  final Function(TaskModel) onUpdateTask;
  final Function(TaskModel) onEditTask;
  final Function(TaskModel) onToggle;
  final Function(String) onDeleteTask;

  const KanbanBoardPage({
    super.key,
    required this.tasks,
    required this.onUpdateTask,
    required this.onEditTask,
    required this.onToggle,
    required this.onDeleteTask,
  });

  @override
  State<KanbanBoardPage> createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  /// Gom task theo trạng thái:
  /// - "todo" + chưa completed → To Do
  /// - "todo" + completed → In Progress
  /// - "done" → Done
  List<TaskModel> get _todoTasks => widget.tasks
      .where((t) => t.status == TaskStatus.todo && !t.isCompleted)
      .toList();

  List<TaskModel> get _inProgressTasks => widget.tasks
      .where((t) => t.status == TaskStatus.todo && t.isCompleted)
      .toList();

  List<TaskModel> get _doneTasks => widget.tasks
      .where((t) => t.status == TaskStatus.done)
      .toList();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final columnWidth = (screenWidth / 3).clamp(200.0, 280.0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cột 1: To Do
            _KanbanColumn(
              title: 'To Do',
              color: const Color(0xFF6366F1),
              tasks: _todoTasks,
              columnWidth: columnWidth,
              onUpdateTask: widget.onUpdateTask,
              onEditTask: widget.onEditTask,
              onToggle: widget.onToggle,
              onDeleteTask: widget.onDeleteTask,
            ),
            const SizedBox(width: 12),
            // Cột 2: In Progress
            _KanbanColumn(
              title: 'In Progress',
              color: const Color(0xFFFFC857),
              tasks: _inProgressTasks,
              columnWidth: columnWidth,
              onUpdateTask: widget.onUpdateTask,
              onEditTask: widget.onEditTask,
              onToggle: widget.onToggle,
              onDeleteTask: widget.onDeleteTask,
            ),
            const SizedBox(width: 12),
            // Cột 3: Done
            _KanbanColumn(
              title: 'Done',
              color: const Color(0xFF2DC653),
              tasks: _doneTasks,
              columnWidth: columnWidth,
              onUpdateTask: widget.onUpdateTask,
              onEditTask: widget.onEditTask,
              onToggle: widget.onToggle,
              onDeleteTask: widget.onDeleteTask,
            ),
          ],
        ),
      ),
    );
  }
}

/// Một cột Kanban.
///
/// Props:
/// - `title`: tên cột
/// - `color`: màu accent
/// - `tasks`: danh sách task trong cột
/// - `columnWidth`: chiều rộng cố định (đảm bảo 3 cột bằng nhau)
///
/// Hỗ trợ:
/// - Kéo task từ cột này sang cột khác (LongPressDraggable + DragTarget)
/// - Swipe trái → xóa, swipe phải → sửa (GestureDetector)
class _KanbanColumn extends StatelessWidget {
  final String title;
  final Color color;
  final List<TaskModel> tasks;
  final double columnWidth;
  final Function(TaskModel) onUpdateTask;
  final Function(TaskModel) onEditTask;
  final Function(TaskModel) onToggle;
  final Function(String) onDeleteTask;

  const _KanbanColumn({
    required this.title,
    required this.color,
    required this.tasks,
    required this.columnWidth,
    required this.onUpdateTask,
    required this.onEditTask,
    required this.onToggle,
    required this.onDeleteTask,
  });

  /// Xác định target status khi thả task vào cột này.
  TaskModel _makeUpdatedTask(TaskModel original) {
    if (title == 'Done') {
      return original.copyWith(status: TaskStatus.done, isCompleted: true);
    } else if (title == 'In Progress') {
      return original.copyWith(status: TaskStatus.todo, isCompleted: true);
    } else {
      // To Do
      return original.copyWith(status: TaskStatus.todo, isCompleted: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: columnWidth,
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        children: [
          // Header: title + count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppDesignSystem.radiusLg),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: color,
                    letterSpacing: 0.3,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.25 : 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${tasks.length}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Danh sách task: DragTarget
          Expanded(
            child: DragTarget<TaskModel>(
              onWillAcceptWithDetails: (details) => true,
              onAcceptWithDetails: (details) {
                final updated = _makeUpdatedTask(details.data);
                onUpdateTask(updated);
              },
              builder: (context, candidateData, rejectedData) {
                return Container(
                  decoration: BoxDecoration(
                    color: candidateData.isNotEmpty
                        ? color.withValues(alpha: isDark ? 0.05 : 0.03)
                        : Colors.transparent,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(AppDesignSystem.radiusLg),
                    ),
                  ),
                  child: tasks.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Text(
                              'Drop tasks here',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppDesignSystem.getTextColorSecondary(context),
                              ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(8),
                          itemCount: tasks.length,
                          itemBuilder: (ctx, i) {
                            final task = tasks[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: _KanbanTaskCard(
                                task: task,
                                columnColor: color,
                                onEdit: () => onEditTask(task),
                                onToggle: () => onToggle(task),
                                onDelete: () => onDeleteTask(task.id),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Task card trong Kanban column.
///
/// Hỗ trợ:
/// - **Swipe right**: mở dialog chỉnh sửa
/// - **Swipe left**: hỏi xác nhận xóa
/// - **Long press + kéo**: di chuyển sang cột khác
class _KanbanTaskCard extends StatelessWidget {
  final TaskModel task;
  final Color columnColor;
  final VoidCallback onEdit;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _KanbanTaskCard({
    required this.task,
    required this.columnColor,
    required this.onEdit,
    required this.onToggle,
    required this.onDelete,
  });

  void _confirmDelete(TaskModel t, BuildContext ctx, VoidCallback cb) async {
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${t.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) cb();
  }

  Widget _cardContent(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: task.category.color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              task.category.label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: task.category.color,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            task.name,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppDesignSystem.getTextColorPrimary(context),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (task.deadline != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 10,
                  color: AppDesignSystem.getTextColorSecondary(context),
                ),
                const SizedBox(width: 3),
                Text(
                  app_utils.formatDate(task.deadline!),
                  style: TextStyle(
                    fontSize: 9,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LongPressDraggable<TaskModel>(
      data: task,
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        child: SizedBox(
          width: 180,
          child: _cardContent(context),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _cardContent(context),
      ),
      child: GestureDetector(
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity < -200) {
            _confirmDelete(task, context, onDelete);
          } else if (velocity > 200) {
            onEdit();
          }
        },
        child: _cardContent(context),
      ),
    );
  }
}
