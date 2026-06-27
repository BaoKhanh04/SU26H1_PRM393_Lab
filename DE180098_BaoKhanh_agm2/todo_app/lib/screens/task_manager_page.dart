/// task_manager_page.dart — Màn hình quản lý task (danh sách).
///
/// Chức năng:
///
/// 1. **Filter Bar**: chips để lọc theo Category (All/Study/Work/Personal/Health)
///    - Gọi `onFilterChanged(categories)` khi user bấm chip
///
/// 2. **Task List**: danh sách task đã lọc, sắp xếp theo:
///    - Quá hạn trước
///    - Rồi theo deadline
///    - Rồi theo mức ưu tiên
///    - Rồi theo createdAt (mới nhất trước)
///
/// 3. **Empty State**: hiển thị khi không có task
///
/// 4. **FAB**: nút tạo task mới → `_showTaskDialog`
///
/// Props (truyền từ HomeScreen):
/// - `tasks`: toàn bộ task của user
/// - `defaultPriority`, `defaultCategory`: giá trị mặc định từ Settings
/// - `onAddTask`, `onEditTask`, `onToggle`, `onDeleteTask`: CRUD callbacks
/// - `onGenerateWithAI`: mở dialog AI task generation
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/task_card.dart';
import 'package:todo_app/widgets/create_task_form.dart';
import 'package:todo_app/widgets/edit_task_dialog.dart';

/// Widget màn hình quản lý task.
///
/// State được quản lý tại HomeScreen, widget này chỉ nhận props.
class TaskManagerPage extends StatefulWidget {
  final List<TaskModel> tasks;
  final TaskPriority defaultPriority;
  final TaskCategory defaultCategory;
  final Function(TaskModel) onAddTask;
  final Function(TaskModel) onEditTask;
  final Function(TaskModel) onToggle;
  final Function(String) onDeleteTask;
  final VoidCallback onGenerateWithAI;

  const TaskManagerPage({
    super.key,
    required this.tasks,
    required this.defaultPriority,
    required this.defaultCategory,
    required this.onAddTask,
    required this.onEditTask,
    required this.onToggle,
    required this.onDeleteTask,
    required this.onGenerateWithAI,
  });

  @override
  State<TaskManagerPage> createState() => _TaskManagerPageState();
}

class _TaskManagerPageState extends State<TaskManagerPage> {
  /// Tập hợp category đang được chọn (filter).
  /// Mặc định: tất cả category được chọn.
  Set<TaskCategory> _selectedCategories = Set.from(TaskCategory.values);

  @override
  void initState() {
    super.initState();
    // Khi mở Task Manager, mặc định hiển thị tất cả category.
    _selectedCategories = Set.from(TaskCategory.values);
  }

  /// Task đã được lọc theo `_selectedCategories`.
  List<TaskModel> get _filteredTasks {
    return widget.tasks.where((t) => _selectedCategories.contains(t.category)).toList();
  }

  /// Task đã được lọc VÀ sắp xếp.
  ///
  /// Thứ tự:
  /// 1. Overdue (deadline < now && !completed)
  /// 2. Today (deadline == today && !completed)
  /// 3. Upcoming (deadline > now && !completed)
  /// 4. No deadline && !completed
  /// 5. Completed (luôn ở dưới cùng)
  /// Trong mỗi nhóm: theo priority, rồi createdAt
  List<TaskModel> get _sortedTasks {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<TaskModel> filterAndSort(List<TaskModel> source) {
      final filtered = source.where((t) => _selectedCategories.contains(t.category)).toList();
      filtered.sort((a, b) {
        // Ưu tiên: completed xuống dưới
        final aDone = a.isCompleted || a.status == TaskStatus.done;
        final bDone = b.isCompleted || b.status == TaskStatus.done;
        if (aDone != bDone) return aDone ? 1 : -1;

        // Nhóm: overdue → today → upcoming → no deadline
        int groupOf(TaskModel t) {
          if (t.deadline == null) return 3;
          final d = DateTime(t.deadline!.year, t.deadline!.month, t.deadline!.day);
          if (t.deadline!.isBefore(today) && !t.isCompleted) return 0;
          if (d == today && !t.isCompleted) return 1;
          if (!t.isCompleted) return 2;
          return 3;
        }

        final ga = groupOf(a);
        final gb = groupOf(b);
        if (ga != gb) return ga.compareTo(gb);

        // Trong cùng nhóm: priority cao hơn lên trên
        if (a.priority.index != b.priority.index) {
          return b.priority.index.compareTo(a.priority.index);
        }

        // Cuối: mới nhất trước
        return b.createdAt.compareTo(a.createdAt);
      });
      return filtered;
    }

    return filterAndSort(_filteredTasks);
  }

  // ── Filter: category chips ─────────────────────────────

  /// Toggle một category trong filter.
  void _toggleCategory(TaskCategory cat) {
    setState(() {
      if (_selectedCategories.contains(cat)) {
        // Không cho bỏ chọn hết — nếu chỉ còn 1 thì không bỏ
        if (_selectedCategories.length > 1) {
          _selectedCategories.remove(cat);
        }
      } else {
        _selectedCategories.add(cat);
      }
    });
  }

  // ── Task dialog ───────────────────────────────────────

  /// Mở dialog tạo task mới.
  void _showTaskDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: CreateTaskForm(
          onAdd: (task) {
            widget.onAddTask(task);
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  void _showEditDialog(TaskModel task) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditTaskDialog(
        task: task,
        onSave: (updated) {
          widget.onEditTask(updated);
          Navigator.pop(ctx);
        },
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final sortedTasks = _sortedTasks;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ── Filter chips: Category ──────────────────────
          Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: TaskCategory.values.map((cat) {
                final isSelected = _selectedCategories.contains(cat);
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(cat.label),
                    selected: isSelected,
                    onSelected: (_) => _toggleCategory(cat),
                    backgroundColor: AppDesignSystem.getCardBackground(context),
                    selectedColor: cat.color.withValues(alpha: 0.25),
                    checkmarkColor: cat.color,
                    labelStyle: TextStyle(
                      color: isSelected
                          ? cat.color
                          : AppDesignSystem.getTextColorSecondary(context),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? cat.color.withValues(alpha: 0.4)
                            : AppDesignSystem.getInputBorderColor(context),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 8),

          // ── Task list ──────────────────────────────────
          Expanded(
            child: sortedTasks.isEmpty
                ? _buildEmptyState(isDark, primaryColor)
                : ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 90,
                    ),
                    itemCount: sortedTasks.length,
                    itemBuilder: (ctx, i) {
                      final task = sortedTasks[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TaskCard(
                          task: task,
                          onDetail: () => _showEditDialog(task),
                          onToggle: () => widget.onToggle(task),
                          onDelete: () => _confirmDelete(task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // FAB: tạo task mới + AI generate
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Mini FAB: AI generate
          FloatingActionButton.small(
            heroTag: 'task_ai',
            backgroundColor: primaryColor,
            onPressed: widget.onGenerateWithAI,
            child: const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 8),
          // Main FAB: tạo task
          FloatingActionButton(
            heroTag: 'task_add',
            backgroundColor: primaryColor,
            onPressed: () => _showTaskDialog(),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────

  /// Widget hiển thị khi không có task nào.
  Widget _buildEmptyState(bool isDark, Color primaryColor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_outlined,
            size: 64,
            color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to create your first task',
            style: TextStyle(
              fontSize: 13,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  // ── Delete confirm ─────────────────────────────────────

  /// Hỏi xác nhận trước khi xóa task.
  void _confirmDelete(TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Delete "${task.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDeleteTask(task.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
