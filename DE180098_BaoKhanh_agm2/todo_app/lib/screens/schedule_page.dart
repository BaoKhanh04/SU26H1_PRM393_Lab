/// schedule_page.dart — Màn hình lịch trình (calendar + task list).
///
/// Chức năng:
///
/// 1. **Date Selector**: nút hiển thị ngày hiện tại.
///    - Bấm → mở `_CalendarPopup` (popup calendar)
///    - User chọn ngày → hiển thị task của ngày đó
///
/// 2. **Task List for Selected Date**: danh sách task có deadline = ngày đã chọn.
///
/// 3. **Generate Plan by AI**: nút mở `AiScheduleDialog`.
///    - AI tạo lịch trình dựa trên task + deadline + schedule cũ
///    - User review → edit → delete → Accept để lưu
///
/// Props (từ HomeScreen):
/// - `tasks`: toàn bộ task của user
/// - `onAddTask`, `onEditTask`, `onToggle`, `onDeleteTask`: CRUD
/// - `onGenerateSchedule`: gọi AiScheduleDialog
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;
class SchedulePage extends StatefulWidget {
  final List<TaskModel> tasks;
  final Function(TaskModel) onAddTask;
  final Function(TaskModel) onEditTask;
  final Function(TaskModel) onToggle;
  final Function(String) onDeleteTask;
  final VoidCallback onGenerateSchedule;

  const SchedulePage({
    super.key,
    required this.tasks,
    required this.onAddTask,
    required this.onEditTask,
    required this.onToggle,
    required this.onDeleteTask,
    required this.onGenerateSchedule,
  });

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  /// Ngày được chọn trên calendar.
  /// Mặc định: hôm nay.
  DateTime _selectedDate = DateTime.now();

  /// Task của ngày đã chọn.
  List<TaskModel> get _tasksForDate {
    final dateOnly = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
    );
    return widget.tasks.where((t) {
      if (t.deadline == null) return false;
      final d = DateTime(t.deadline!.year, t.deadline!.month, t.deadline!.day);
      return d == dateOnly;
    }).toList();
  }

  // ── Calendar popup ───────────────────────────────────

  /// Hiển thị popup calendar.
  ///
  /// `_CalendarPopup` là một StatefulWidget con, tách riêng để dễ quản lý state.
  /// Trả về ngày được chọn qua callback `onDateSelected`.
  void _showCalendar() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _CalendarPopup(
        initialDate: _selectedDate,
        tasks: widget.tasks,
        onDateSelected: (date) {
          Navigator.pop(ctx);
          setState(() {
            _selectedDate = date;
          });
        },
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tasksForDate = _tasksForDate;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // ── Header: date button + AI button ─────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Nút mở calendar
                Expanded(
                  child: _DateButton(
                    date: _selectedDate,
                    onTap: _showCalendar,
                  ),
                ),
                const SizedBox(width: 12),
                // Nút AI schedule
                _AiButton(onTap: widget.onGenerateSchedule),
              ],
            ),
          ),
          // ── Task list for selected date ──────────────
          Expanded(
            child: tasksForDate.isEmpty
                ? _buildEmptyState(isDark)
                : ListView.builder(
                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 90),
                    itemCount: tasksForDate.length,
                    itemBuilder: (ctx, i) {
                      final task = tasksForDate[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _ScheduleTaskItem(
                          task: task,
                          onToggle: () => widget.onToggle(task),
                          onDelete: () => _confirmDelete(task),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  /// Empty state: không có task nào cho ngày đã chọn.
  Widget _buildEmptyState(bool isDark) {
    final dayLabel = _isToday(_selectedDate)
        ? 'today'
        : '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}';
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.event_busy_outlined,
            size: 56,
            color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 12),
          Text(
            'No tasks for $dayLabel',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap the calendar to choose another date',
            style: TextStyle(
              fontSize: 12,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && date.month == now.month && date.day == now.day;
  }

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

// ─────────────────────────────────────────────────────
// _DateButton — nút hiển thị ngày, bấm → mở calendar
// ─────────────────────────────────────────────────────

/// Nút hiển thị ngày hiện tại.
///
/// Hiển thị: icon calendar + "Today" / "Tomorrow" / day string.
/// Bấm → gọi `onTap`.
class _DateButton extends StatelessWidget {
  final DateTime date;
  final VoidCallback onTap;

  const _DateButton({required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateOnly = DateTime(date.year, date.month, date.day);
    final label = dateOnly == today
        ? 'Today'
        : dateOnly == today.add(const Duration(days: 1))
            ? 'Tomorrow'
            : '${date.day}/${date.month}/${date.year}';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppDesignSystem.getCardBackground(context),
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today_outlined, size: 18, color: primaryColor),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppDesignSystem.getTextColorPrimary(context),
                ),
              ),
            ),
            Icon(
              Icons.unfold_more,
              size: 18,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// _AiButton — nút Generate Plan by AI
// ─────────────────────────────────────────────────────

/// Nút "Generate Plan by AI".
class _AiButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AiButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              primaryColor,
              primaryColor.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        ),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            const Text(
              'AI Schedule',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// _ScheduleTaskItem — item task trong danh sách schedule
// ─────────────────────────────────────────────────────

/// Item task hiển thị trong schedule list.
///
/// Chỉ có toggle (checkbox) và delete.
/// Không có tap-to-edit (giữ màn hình schedule đơn giản).
class _ScheduleTaskItem extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _ScheduleTaskItem({
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isCompleted = task.isCompleted || task.status == TaskStatus.done;

    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete Task'),
            content: Text('Delete "${task.name}"?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Delete', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        ),
        child: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B), size: 20),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppDesignSystem.getCardBackground(context),
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
        ),
        child: Row(
          children: [
            // Checkbox toggle
            InkWell(
              onTap: onToggle,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? const Color(0xFF2DC653) : Colors.transparent,
                  border: Border.all(
                    color: isCompleted
                        ? const Color(0xFF2DC653)
                        : AppDesignSystem.getInputBorderColor(context),
                    width: 2,
                  ),
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 14, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            // Task info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorPrimary(context),
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  if (task.deadline != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      app_utils.formatDate(task.deadline!),
                      style: TextStyle(
                        fontSize: 11,
                        color: AppDesignSystem.getTextColorSecondary(context),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Priority badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: task.priority.color(isDark).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                task.priority.label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: task.priority.color(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────
// _CalendarPopup — popup calendar
// ─────────────────────────────────────────────────────

/// Popup calendar cho phép user chọn ngày.
///
/// Hiển thị:
/// - Tháng/năm hiện tại
/// - Navigation arrows (prev/next month)
/// - Grid 7 ngày (T2→CN)
/// - Ngày có task → chấm tròn
/// - Ngày hôm nay → highlight
///
/// Callback:
/// - `onDateSelected(date)`: được gọi khi user bấm chọn ngày
class _CalendarPopup extends StatefulWidget {
  final DateTime initialDate;
  final List<TaskModel> tasks;
  final Function(DateTime) onDateSelected;

  const _CalendarPopup({
    required this.initialDate,
    required this.tasks,
    required this.onDateSelected,
  });

  @override
  State<_CalendarPopup> createState() => _CalendarPopupState();
}

class _CalendarPopupState extends State<_CalendarPopup> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    // Bắt đầu từ tháng của ngày được chọn ban đầu
    _currentMonth = DateTime(widget.initialDate.year, widget.initialDate.month);
  }

  /// Các ngày có task (để hiển thị chấm tròn).
  Set<DateTime> get _datesWithTasks {
    return widget.tasks
        .where((t) => t.deadline != null)
        .map((t) => DateTime(t.deadline!.year, t.deadline!.month, t.deadline!.day))
        .toSet();
  }

  /// Tất cả ngày cần hiển thị trong tháng (bao gồm padding ngày từ tháng trước/sau).
  List<DateTime?> get _calendarDays {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    // weekday: 1=Mon, 7=Sun → offset = weekday - 1
    final startOffset = firstDay.weekday - 1;

    final days = <DateTime?>[
      for (int i = 0; i < startOffset; i++) null,
      for (int i = 1; i <= lastDay.day; i++)
        DateTime(_currentMonth.year, _currentMonth.month, i),
    ];
    // Padding thêm cell trống cho đủ bội số của 7
    while (days.length % 7 != 0) {
      days.add(null);
    }
    return days;
  }

  void _prevMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    final datesWithTasks = _datesWithTasks;
    final weekDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppDesignSystem.getInputBorderColor(context),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(icon: const Icon(Icons.chevron_left), onPressed: _prevMonth),
              Text(
                '${_monthName(_currentMonth.month)} ${_currentMonth.year}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppDesignSystem.getTextColorPrimary(context),
                ),
              ),
              IconButton(icon: const Icon(Icons.chevron_right), onPressed: _nextMonth),
            ],
          ),
          const SizedBox(height: 8),

          // Week day headers
          Row(
            children: weekDays.map((d) {
              return Expanded(
                child: Center(
                  child: Text(
                    d,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorSecondary(context),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 8),

          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1,
            ),
            itemCount: _calendarDays.length,
            itemBuilder: (ctx, i) {
              final date = _calendarDays[i];
              if (date == null) {
                return const SizedBox();
              }

              final isToday = date == today;
              final isSelected = date == selectedDate;
              final hasTask = datesWithTasks.contains(date);

              return InkWell(
                onTap: () => widget.onDateSelected(date),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? primaryColor
                        : isToday
                            ? primaryColor.withValues(alpha: 0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isToday || isSelected ? FontWeight.bold : FontWeight.w500,
                          color: isSelected
                              ? Colors.white
                              : isToday
                                  ? primaryColor
                                  : AppDesignSystem.getTextColorPrimary(context),
                        ),
                      ),
                      if (hasTask)
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : isToday
                                    ? primaryColor
                                    : const Color(0xFF6366F1),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month - 1];
  }
}
