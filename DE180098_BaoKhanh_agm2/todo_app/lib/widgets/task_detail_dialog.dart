import 'dart:async';
import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/services/gemini_service.dart';

/// Dialog hiển thị chi tiết công việc - cho phép xem và quản lý toàn bộ thông tin công việc
/// Bao gồm: trạng thái, mức ưu tiên, danh mục, thời hạn, mô tả, danh sách công việc con
/// Hỗ trợ thêm công việc con thủ công hoặc bằng AI, chỉnh sửa và xóa công việc
class TaskDetailDialog extends StatefulWidget {
  /// Công việc cần hiển thị
  final TaskModel task;
  /// Callback khi toggle trạng thái hoàn thành công việc
  final VoidCallback onToggle;
  /// Callback khi nhấn nút chỉnh sửa
  final VoidCallback onEdit;
  /// Callback khi nhấn nút xóa
  final VoidCallback onDelete;
  /// Callback khi thay đổi trạng thái công việc
  final Function(TaskStatus) onStatusChanged;
  /// Callback khi danh sách công việc con thay đổi
  final Function(List<SubTaskModel>) onSubtasksChanged;

  const TaskDetailDialog({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    required this.onStatusChanged,
    required this.onSubtasksChanged,
  });

  @override
  State<TaskDetailDialog> createState() => _TaskDetailDialogState();
}

/// State của TaskDetailDialog - quản lý danh sách công việc con và các tương tác
class _TaskDetailDialogState extends State<TaskDetailDialog> {
  /// Danh sách công việc con (sao chép từ task để có thể chỉnh sửa)
  late List<SubTaskModel> _subtasks;
  /// Controller cho ô nhập công việc con
  final _subtaskController = TextEditingController();
  /// Cờ hiển thị ô nhập công việc con
  bool _showSubtaskInput = false;
  /// Cờ trạng thái đang tạo công việc con bằng AI
  final bool _isAiGenerating = false;
  /// Thông báo lỗi AI (nếu có)
  String? _aiError;

  /// Khởi tạo state - sao chép danh sách công việc con từ task
  @override
  void initState() {
    super.initState();
    _subtasks = List.from(widget.task.subtasks);
  }

  /// Giải phóng bộ nhớ khi widget bị hủy
  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  /// Lưu danh sách công việc con đã thay đổi
  void _saveSubtasks() {
    widget.onSubtasksChanged(_subtasks);
  }

  /// Toggle trạng thái hoàn thành của một công việc con
  void _toggleSubtask(int index) {
    setState(() {
      _subtasks[index] = _subtasks[index].copyWith(
        isCompleted: !_subtasks[index].isCompleted,
      );
    });
    _saveSubtasks();
  }

  /// Xóa một công việc con khỏi danh sách
  void _deleteSubtask(int index) {
    setState(() {
      _subtasks.removeAt(index);
    });
    _saveSubtasks();
  }

  /// Thêm một công việc con mới thủ công
  void _addSubtask() {
    final name = _subtaskController.text.trim();
    if (name.isEmpty) return;
    setState(() {
      _subtasks.add(SubTaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
      ));
      _subtaskController.clear();
      _showSubtaskInput = false;
    });
    _saveSubtasks();
  }

  /// Mở dialog tạo công việc con bằng AI
  void _showAiSubtaskDialog() {
    showDialog(
      context: context,
      builder: (ctx) => _AiSubtaskDialog(
        taskName: widget.task.name,
        taskDescription: widget.task.description,
        onAccept: (generated) {
          /// Thêm các công việc con được AI tạo vào danh sách
          setState(() {
            for (final g in generated) {
              _subtasks.add(SubTaskModel(
                id: DateTime.now().millisecondsSinceEpoch.toString() + g.hashCode.toString(),
                name: g,
              ));
            }
          });
          _saveSubtasks();
        },
      ),
    );
  }

  /// Lấy màu cho trạng thái công việc
  Color _statusColor(TaskStatus s) {
    switch (s) {
      case TaskStatus.todo: return const Color(0xFF0D9488);
      case TaskStatus.done: return const Color(0xFF2DC653);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Dialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Header với icon, tiêu đề và nút đóng
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 16, 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.task_alt, color: primaryColor, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Chi tiết công việc',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.task.name,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                              decoration: widget.task.isCompleted ? TextDecoration.lineThrough : null,
                              decorationColor: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),

              /// Phần nội dung có thể cuộn
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Hàng trạng thái công việc
                      _sectionLabel('Trạng thái', isDark),
                      const SizedBox(height: 8),
                      Row(
                        children: TaskStatus.values.map((s) {
                          final isActive = widget.task.status == s;
                          if (!isActive) return const SizedBox.shrink();
                          final color = _statusColor(s);
                          return Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: color, width: 2),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        s.label,
                                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      /// Hàng hiển thị mức ưu tiên và danh mục
                      Row(
                        children: [
                          /// Phần mức ưu tiên
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              _sectionLabel('Mức ưu tiên', isDark),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: widget.task.priority.color(isDark).withValues(alpha: isDark ? 0.15 : 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: widget.task.priority.color(isDark).withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(width: 10, height: 10, decoration: BoxDecoration(color: widget.task.priority.color(isDark), shape: BoxShape.circle)),
                                    const SizedBox(width: 8),
                                    Text(widget.task.priority.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: widget.task.priority.color(isDark))),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                          const SizedBox(width: 12),
                          /// Phần danh mục
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              _sectionLabel('Danh mục', isDark),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: widget.task.category.color.withValues(alpha: isDark ? 0.15 : 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: widget.task.category.color.withValues(alpha: 0.3)),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(widget.task.category.icon, size: 14, color: widget.task.category.color),
                                    const SizedBox(width: 8),
                                    Text(widget.task.category.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: widget.task.category.color)),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      /// Phần thời hạn
                      _sectionLabel('Thời hạn', isDark),
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              widget.task.isOverdue ? Icons.warning_amber_rounded : Icons.calendar_today_outlined,
                              size: 18,
                              color: widget.task.isOverdue ? const Color(0xFFFF6B6B) : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              widget.task.deadline != null
                                  ? '${widget.task.deadline!.day}/${widget.task.deadline!.month}/${widget.task.deadline!.year}  '
                                      '${widget.task.deadline!.hour.toString().padLeft(2, '0')}:${widget.task.deadline!.minute.toString().padLeft(2, '0')}'
                                      '${widget.task.isOverdue ? '  (Quá hạn)' : ''}'
                                  : 'Chưa đặt thời hạn',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: widget.task.isOverdue ? const Color(0xFFFF6B6B) : (isDark ? Colors.white : const Color(0xFF0F172A)),
                              ),
                            ),
                          ],
                        ),
                      ),

                      /// Phần mô tả (chỉ hiển thị nếu có)
                      if (widget.task.description.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _sectionLabel('Mô tả', isDark),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                          child: Text(
                            widget.task.description,
                            style: TextStyle(fontSize: 13, height: 1.5, color: isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569)),
                          ),
                        ),
                      ],

                      /// Phần công việc con
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _sectionLabel('Công việc con', isDark),
                          const SizedBox(width: 6),
                          /// Badge hiển thị số công việc con đã hoàn thành
                          if (_subtasks.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                '${_subtasks.where((s) => s.isCompleted).length}/${_subtasks.length}',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: primaryColor),
                              ),
                            ),
                          const Spacer(),
                          /// Nút thêm công việc con thủ công
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => setState(() => _showSubtaskInput = !_showSubtaskInput),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.add, size: 14, color: primaryColor),
                                  const SizedBox(width: 4),
                                  Text('Thêm', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: primaryColor)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          /// Nút tạo công việc con bằng AI
                          InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: _showAiSubtaskDialog,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.2 : 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _isAiGenerating
                                      ? SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: const Color(0xFF6366F1)))
                                      : Icon(Icons.auto_awesome, size: 14, color: const Color(0xFF6366F1)),
                                  const SizedBox(width: 4),
                                  Text('AI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF6366F1))),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      /// Hiển thị lỗi AI nếu có
                      if (_aiError != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFFF6B6B).withValues(alpha: 0.3)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error_outline, size: 14, color: Color(0xFFFF6B6B)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(_aiError!, style: const TextStyle(fontSize: 11, color: Color(0xFFFF6B6B))),
                              ),
                            ],
                          ),
                        ),
                      ],

                      /// Ô nhập công việc con mới
                      if (_showSubtaskInput) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _subtaskController,
                                autofocus: true,
                                decoration: InputDecoration(
                                  hintText: 'Tên công việc con...',
                                  hintStyle: TextStyle(fontSize: 13, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide(color: primaryColor, width: 2)),
                                ),
                                style: TextStyle(fontSize: 13, color: isDark ? Colors.white : const Color(0xFF0F172A)),
                                onSubmitted: (_) => _addSubtask(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: _addSubtask,
                              icon: Icon(Icons.check_circle, color: primaryColor),
                              padding: EdgeInsets.zero,
                            ),
                            IconButton(
                              onPressed: () => setState(() {
                                _showSubtaskInput = false;
                                _subtaskController.clear();
                              }),
                              icon: Icon(Icons.close, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                              padding: EdgeInsets.zero,
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 10),
                      /// Danh sách công việc con
                      if (_subtasks.isEmpty && !_showSubtaskInput)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.subdirectory_arrow_right, size: 24, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                              const SizedBox(height: 4),
                              Text('Chưa có công việc con', style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))),
                              const SizedBox(height: 2),
                              Text('Nhấn "Thêm" hoặc "AI" để tạo công việc con', style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                            ],
                          ),
                        )
                      else
                        ..._subtasks.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final sub = entry.value;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: sub.isCompleted
                                    ? (isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF4))
                                    : (isDark ? const Color(0xFF0F172A) : Colors.white),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: sub.isCompleted
                                    ? const Color(0xFF2DC653).withValues(alpha: 0.3)
                                    : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0))),
                              ),
                              child: Row(
                                children: [
                                  /// Checkbox công việc con
                                  GestureDetector(
                                    onTap: () => _toggleSubtask(idx),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      width: 20, height: 20,
                                      decoration: BoxDecoration(
                                        color: sub.isCompleted ? const Color(0xFF2DC653) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: sub.isCompleted ? const Color(0xFF2DC653) : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                          width: 2,
                                        ),
                                      ),
                                      child: sub.isCompleted ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  /// Tên công việc con
                                  Expanded(
                                    child: Text(
                                      sub.name,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: sub.isCompleted
                                            ? (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B))
                                            : (isDark ? Colors.white : const Color(0xFF0F172A)),
                                        decoration: sub.isCompleted ? TextDecoration.lineThrough : null,
                                      ),
                                    ),
                                  ),
                                  /// Nút xóa công việc con
                                  InkWell(
                                    onTap: () => _deleteSubtask(idx),
                                    borderRadius: BorderRadius.circular(4),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Icon(Icons.close, size: 16, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              /// Các nút hành động: Done, Edit, Delete
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    /// Nút Đánh dấu hoàn thành/Hoàn tác
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          widget.onToggle();
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(widget.task.isCompleted ? Icons.refresh : Icons.check_circle_outline, size: 18),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                widget.task.isCompleted ? 'Hoàn tác' : 'Xong',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    /// Nút Chỉnh sửa
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onEdit();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          foregroundColor: primaryColor,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Sửa',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    /// Nút Xóa
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onDelete();
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Color(0xFFFF6B6B)),
                          foregroundColor: const Color(0xFFFF6B6B),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.delete_outline, size: 18),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                'Xóa',
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Tạo nhãn tiêu đề phần
  Widget _sectionLabel(String text, bool isDark) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
        letterSpacing: 0.5,
      ),
    );
  }
}

/// Dialog tạo công việc con bằng AI - cho phép cấu hình số lượng và hướng dẫn tùy chỉnh
class _AiSubtaskDialog extends StatefulWidget {
  /// Tên công việc cha (để AI hiểu ngữ cảnh)
  final String taskName;
  /// Mô tả công việc cha
  final String taskDescription;
  /// Callback khi người dùng chấp nhận các công việc con được tạo
  final void Function(List<String>) onAccept;

  const _AiSubtaskDialog({
    required this.taskName,
    required this.taskDescription,
    required this.onAccept,
  });

  @override
  State<_AiSubtaskDialog> createState() => _AiSubtaskDialogState();
}

class _AiSubtaskDialogState extends State<_AiSubtaskDialog> {
  /// Controller cho trường hướng dẫn tùy chỉnh
  final _promptController = TextEditingController();
  /// Controller cho số lượng công việc con (mặc định 3)
  final _quantityController = TextEditingController(text: '3');
  /// Cờ đang tạo công việc con
  bool _isGenerating = false;
  /// Thông báo lỗi (nếu có)
  String? _error;
  /// Cờ đang trong chế độ thử lại
  bool _isRetry = false;
  /// Bộ đếm ngược trước khi tự động thử lại
  int _retryCountdown = 0;
  /// Cờ lỗi server
  bool _isServerError = false;
  /// Timer cho bộ đếm ngược
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _promptController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  /// Bắt đầu đếm ngược để tự động thử lại khi gặp lỗi server
  void _startRetryCountdown() {
    _countdownTimer?.cancel();
    _retryCountdown = 5;
    setState(() {});
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) { timer.cancel(); return; }
      if (_retryCountdown > 1) {
        setState(() => _retryCountdown--);
      } else {
        timer.cancel();
        _retryCountdown = 0;
        setState(() {});
        _retry();
      }
    });
  }

  /// Gọi AI để tạo công việc con
  void _generate() {
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 3;
    /// Validate số lượng (1-10)
    if (quantity < 1 || quantity > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Số lượng phải từ 1 đến 10')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _error = null;
      _isRetry = false;
    });

    /// Gọi Gemini service để tạo công việc con
    final service = GeminiService.instance;
    service.generateSubtasks(
      widget.taskName,
      widget.taskDescription,
      quantity,
      customPrompt: _promptController.text.trim().isNotEmpty
          ? _promptController.text.trim()
          : null,
    ).then((generated) {
      if (!mounted) return;
      Navigator.pop(context);
      _showPreviewDialog(generated);
    }).catchError((e) {
      if (!mounted) return;
      _countdownTimer?.cancel();
      final message = e.toString();
      final isServer = e is GeminiException && e.isServerError;
      setState(() {
        _isGenerating = false;
        _error = message;
        _isRetry = true;
        _isServerError = isServer;
      });
      if (isServer) _startRetryCountdown();
      debugPrint(message);
    });
  }

  /// Thử lại việc tạo công việc con
  void _retry() {
    _countdownTimer?.cancel();
    setState(() {
      _error = null;
      _isRetry = false;
      _isServerError = false;
      _retryCountdown = 0;
    });
    _generate();
  }

  /// Hiển thị dialog xem trước các công việc con trước khi thêm
  void _showPreviewDialog(List<String> items) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => _AiSubtaskPreviewDialog(
        taskName: widget.taskName,
        items: items,
        onAccept: widget.onAccept,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Dialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Header với icon AI và tiêu đề
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 22),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Tạo công việc con bằng AI',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _isGenerating ? null : () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                /// Hiển thị công việc cha
                Text(
                  'Công việc cha',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  ),
                  child: Text(
                    widget.taskName,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                /// Trường nhập số lượng công việc con
                Text(
                  'Số lượng công việc con',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: TextField(
                        controller: _quantityController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        enabled: !_isGenerating,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                          ),
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '(1 - 10 công việc con)',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                /// Trường hướng dẫn tùy chỉnh cho AI
                Text(
                  'Hướng dẫn tùy chỉnh (không bắt buộc)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _promptController,
                  maxLines: 2,
                  enabled: !_isGenerating,
                  decoration: InputDecoration(
                    hintText: 'Ví dụ: Tập trung vào các bước nghiên cứu, Bao gồm giai đoạn kiểm tra...',
                    hintStyle: TextStyle(
                      color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                    ),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),

                /// Hiển thị lỗi nếu có
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _isServerError
                          ? const Color(0xFFFFC857).withValues(alpha: 0.1)
                          : const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: _isServerError
                            ? const Color(0xFFFFC857).withValues(alpha: 0.4)
                            : const Color(0xFFFF6B6B).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              _isServerError ? Icons.cloud_off : Icons.error_outline,
                              color: _isServerError ? const Color(0xFFFFC857) : const Color(0xFFFF6B6B),
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _isServerError ? 'Máy chủ tạm thời không khả dụng' : 'Tạo thất bại',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _isServerError ? const Color(0xFFFFC857) : const Color(0xFFFF6B6B),
                                ),
                              ),
                            ),
                            /// Badge đếm ngược thử lại
                            if (_isServerError && _retryCountdown > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFC857).withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Thử lại sau ${_retryCountdown}s',
                                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFFFFC857)),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _error!,
                          style: TextStyle(
                            fontSize: 11,
                            color: _isServerError ? const Color(0xFFFFC857).withValues(alpha: 0.8) : const Color(0xFFFF6B6B),
                          ),
                        ),
                        if (_isServerError && !_isGenerating) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Đang tự động thử lại...',
                            style: TextStyle(fontSize: 10, color: const Color(0xFFFFC857).withValues(alpha: 0.7)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),

                /// Gợi ý sử dụng
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.lightbulb_outline, color: Color(0xFF6366F1), size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Các công việc con được tạo sẽ được hiển thị để bạn xem trước trước khi thêm.',
                          style: TextStyle(fontSize: 11, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                /// Các nút Hủy và Tạo
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isGenerating ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          'Hủy',
                          style: TextStyle(color: isDark ? Colors.white : const Color(0xFF0F172A)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: _isRetry && _error != null
                          /// Nút Thử lại (hiện khi có lỗi server)
                          ? ElevatedButton(
                              onPressed: _retry,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFFC857),
                                foregroundColor: const Color(0xFF0F172A),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.refresh, size: 18),
                                  SizedBox(width: 6),
                                  Text('Thử lại'),
                                ],
                              ),
                            )
                          /// Nút Tạo
                          : ElevatedButton(
                              onPressed: _isGenerating ? null : _generate,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF6366F1),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: _isGenerating
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.auto_awesome, size: 18),
                                        SizedBox(width: 6),
                                        Text('Tạo'),
                                      ],
                                    ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog xem trước và chọn công việc con trước khi thêm
class _AiSubtaskPreviewDialog extends StatefulWidget {
  final String taskName;
  final List<String> items;
  final void Function(List<String>) onAccept;

  const _AiSubtaskPreviewDialog({
    required this.taskName,
    required this.items,
    required this.onAccept,
  });

  @override
  State<_AiSubtaskPreviewDialog> createState() => _AiSubtaskPreviewDialogState();
}

class _AiSubtaskPreviewDialogState extends State<_AiSubtaskPreviewDialog> {
  /// Trạng thái chọn của từng công việc con (mặc định tất cả được chọn)
  late List<bool> _selected;

  @override
  void initState() {
    super.initState();
    _selected = List.filled(widget.items.length, true);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Dialog(
        backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 500),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// Header với số lượng đã chọn
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 16, 12),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Xem trước công việc con',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            'Đã chọn ${_selected.where((s) => s).length} trong ${_selected.length}',
                            style: TextStyle(fontSize: 12, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),

              /// Các nút Chọn tất cả / Bỏ chọn tất cả
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => setState(() => _selected = List.filled(_selected.length, true)),
                      icon: const Icon(Icons.select_all, size: 16),
                      label: const Text('Chọn tất cả'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => _selected = List.filled(_selected.length, false)),
                      icon: const Icon(Icons.deselect, size: 16),
                      label: const Text('Bỏ chọn tất cả'),
                      style: TextButton.styleFrom(
                        foregroundColor: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              /// Danh sách công việc con có thể chọn/bỏ chọn
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.items.length,
                  itemBuilder: (context, index) {
                    final item = widget.items[index];
                    final isSelected = _selected[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _selected[index] = !_selected[index]),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor.withValues(alpha: isDark ? 0.15 : 0.08)
                                : (isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9)),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              /// Checkbox tùy chỉnh
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: isSelected ? primaryColor : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: isSelected ? primaryColor : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                                    width: 2,
                                  ),
                                ),
                                child: isSelected ? const Icon(Icons.check, size: 14, color: Colors.white) : null,
                              ),
                              const SizedBox(width: 12),
                              /// Tên công việc con
                              Expanded(
                                child: Text(
                                  item,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1),

              /// Các nút Hủy và Chấp nhận
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: BorderSide(color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                        ),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _selected.contains(true)
                            ? () {
                                final accepted = <String>[];
                                for (int i = 0; i < widget.items.length; i++) {
                                  if (_selected[i]) accepted.add(widget.items[i]);
                                }
                                Navigator.pop(context);
                                widget.onAccept(accepted);
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2DC653),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check, size: 18),
                            const SizedBox(width: 6),
                            Text('Chấp nhận (${_selected.where((s) => s).length})'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
