import 'package:flutter/material.dart';
import 'dart:async';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/services/gemini_service.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/widgets/app_text_field.dart';
import 'package:todo_app/widgets/task_card.dart';

/// Dialog chính để người dùng nhập prompt tạo công việc bằng AI.
class AiTaskDialog extends StatefulWidget {
  /// Callback khi người dùng xác nhận các công việc được tạo từ AI.
  final void Function(List<TaskModel>) onAccept;

  const AiTaskDialog({super.key, required this.onAccept});

  @override
  State<AiTaskDialog> createState() => _AiTaskDialogState();
}

class _AiTaskDialogState extends State<AiTaskDialog> {
  final _promptController = TextEditingController();
  final _quantityController = TextEditingController(text: '3');
  bool _isGenerating = false;
  String? _error;
  bool _isRetry = false;
  int _retryCountdown = 0;
  bool _isServerError = false;
  Timer? _countdownTimer;

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _promptController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  /// Bắt đầu đếm ngược để tự động thử lại khi gọi API thất bại.
  void _startRetryCountdown() {
    _countdownTimer?.cancel();
    _retryCountdown = 5;
    setState(() {});

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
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

  /// Gọi API tạo các công việc từ prompt đã nhập.
  void _generate() {
    final prompt = _promptController.text.trim();
    final qText = _quantityController.text.trim();
    final quantity = int.tryParse(qText) ?? 3;

    if (prompt.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a prompt')),
      );
      return;
    }

    if (quantity < 1 || quantity > 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity must be between 1 and 10')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
      _error = null;
      _isRetry = false;
    });

    final service = GeminiService.instance;
    service.generateTasks(prompt, quantity).then((tasks) {
      if (!mounted) return;
      Navigator.pop(context);
      _showPreviewDialog(tasks, prompt);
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
      if (isServer) {
        _startRetryCountdown();
      }
      debugPrint(message);
    });
  }

  /// Thực hiện gọi lại API tạo công việc.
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

  /// Hiển thị dialog xem trước danh sách công việc.
  void _showPreviewDialog(List<TaskModel> tasks, String prompt) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AiTaskPreviewDialog(
        tasks: tasks,
        prompt: prompt,
        onAccept: widget.onAccept,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Dialog(
        backgroundColor: AppDesignSystem.getCardBackground(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(AppDesignSystem.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(AppDesignSystem.sm),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                        ),
                        child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 22),
                      ),
                      const SizedBox(width: AppDesignSystem.md),
                      Expanded(
                        child: Text(
                          'Create Task by AI',
                          style: AppDesignSystem.headingLarge(context),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        onPressed: _isGenerating ? null : () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close,
                          color: AppDesignSystem.getTextColorSecondary(context),
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDesignSystem.xl),
                  Text(
                    'Prompt',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorSecondary(context),
                    ),
                  ),
                  const SizedBox(height: AppDesignSystem.xs * 1.5),
                  AppTextField(
                    controller: _promptController,
                    hintText: 'e.g., study math, do homework, go to gym...',
                    labelText: 'Prompt',
                    maxLines: 3,
                    readOnly: _isGenerating,
                  ),
                  const SizedBox(height: AppDesignSystem.lg),
                  Text(
                    'Number of Tasks',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorSecondary(context),
                    ),
                  ),
                  const SizedBox(height: AppDesignSystem.xs * 1.5),
                  Row(
                    children: [
                      SizedBox(
                        width: 80,
                        child: AppTextField(
                          controller: _quantityController,
                          hintText: '3',
                          keyboardType: TextInputType.number,
                          readOnly: _isGenerating,
                        ),
                      ),
                      const SizedBox(width: AppDesignSystem.md),
                      Text(
                        '(1 - 10 tasks)',
                        style: AppDesignSystem.bodySecondary(context),
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: AppDesignSystem.md),
                    Container(
                      padding: const EdgeInsets.all(AppDesignSystem.md),
                      decoration: BoxDecoration(
                        color: _isServerError
                            ? const Color(0xFFFFC857).withValues(alpha: 0.1)
                            : const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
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
                              const SizedBox(width: AppDesignSystem.xs * 1.5),
                              Expanded(
                                child: Text(
                                  _isServerError ? 'Server temporarily unavailable' : 'Generation failed',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: _isServerError ? const Color(0xFFFFC857) : const Color(0xFFFF6B6B),
                                  ),
                                ),
                              ),
                              if (_isServerError && _retryCountdown > 0)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFC857).withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Retry in ${_retryCountdown}s',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFFFFC857),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppDesignSystem.xs),
                          Text(
                            _error!,
                            style: TextStyle(
                              fontSize: 11,
                              color: _isServerError
                                  ? const Color(0xFFFFC857).withValues(alpha: 0.8)
                                  : const Color(0xFFFF6B6B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppDesignSystem.lg),
                  Container(
                    padding: const EdgeInsets.all(AppDesignSystem.md),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb_outline, color: Color(0xFF6366F1), size: 16),
                        const SizedBox(width: AppDesignSystem.sm),
                        Expanded(
                          child: Text(
                            'Tip: Include keywords like "study", "work", "gym", "urgent" to help AI assign categories and priorities.',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppDesignSystem.getTextColorSecondary(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDesignSystem.xl),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          onPressed: _isGenerating ? null : () => Navigator.pop(context),
                          text: 'Cancel',
                          style: AppButtonStyle.ghost,
                        ),
                      ),
                      const SizedBox(width: AppDesignSystem.md),
                      Expanded(
                        flex: 2,
                        child: _isRetry && _error != null && _isServerError
                            ? AppButton(
                                onPressed: _retry,
                                text: 'Retry',
                                icon: const Icon(Icons.refresh, size: 16),
                                style: AppButtonStyle.primary,
                              )
                            : AppButton(
                                onPressed: _generate,
                                text: 'Generate',
                                isLoading: _isGenerating,
                                icon: const Icon(Icons.auto_awesome, size: 16),
                                style: AppButtonStyle.primary,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog xem trước và chọn lọc các công việc được tạo từ AI.
class AiTaskPreviewDialog extends StatefulWidget {
  final List<TaskModel> tasks;
  final String prompt;
  final void Function(List<TaskModel>) onAccept;

  const AiTaskPreviewDialog({
    super.key,
    required this.tasks,
    required this.prompt,
    required this.onAccept,
  });

  @override
  State<AiTaskPreviewDialog> createState() => _AiTaskPreviewDialogState();
}

class _AiTaskPreviewDialogState extends State<AiTaskPreviewDialog> {
  late List<TaskModel> _tasks;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _tasks = widget.tasks.map((t) => t.copyWith(
      id: '${t.id}_preview',
    )).toList();
    _selectedIds.addAll(_tasks.map((t) => t.id));
  }

  /// Chuyển đổi trạng thái chọn của một công việc.
  void _toggleSelect(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  /// Chọn tất cả công việc trong danh sách.
  void _selectAll() {
    setState(() => _selectedIds.addAll(_tasks.map((t) => t.id)));
  }

  /// Bỏ chọn tất cả công việc trong danh sách.
  void _deselectAll() {
    setState(() => _selectedIds.clear());
  }

  /// Hiển thị dialog chỉnh sửa chi tiết một công việc.
  void _editTask(int index) {
    showDialog(
      context: context,
      builder: (ctx) => _AiTaskEditDialog(
        task: _tasks[index],
        onSave: (updated) {
          setState(() => _tasks[index] = updated);
        },
      ),
    );
  }

  /// Xác nhận tạo các công việc đã chọn.
  void _accept() {
    final selected = _tasks.where((t) => _selectedIds.contains(t.id)).toList();
    final accepted = selected.asMap().entries.map((e) {
      final t = e.value;
      final newTaskId = '${DateTime.now().millisecondsSinceEpoch}_${e.key}';
      return TaskModel(
        id: newTaskId,
        name: t.name,
        description: t.description,
        category: t.category,
        priority: t.priority,
        deadline: t.deadline,
        subtasks: t.subtasks.map((s) => SubTaskModel(
          id: '${newTaskId}_${s.id}',
          name: s.name,
          isCompleted: s.isCompleted,
        )).toList(),
      );
    }).toList();

    Navigator.pop(context);
    widget.onAccept(accepted);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${accepted.length} tasks created!'),
        backgroundColor: const Color(0xFF2DC653),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Dialog(
        backgroundColor: AppDesignSystem.getCardBackground(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppDesignSystem.xl, AppDesignSystem.xl, AppDesignSystem.lg, AppDesignSystem.md),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppDesignSystem.sm),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                      ),
                      child: const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 22),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preview AI Tasks',
                            style: AppDesignSystem.headingLarge(context),
                          ),
                          Text(
                            '${_selectedIds.length} of ${_tasks.length} selected',
                            style: AppDesignSystem.bodySecondary(context),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: AppDesignSystem.getTextColorSecondary(context)),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.md),
                child: Row(
                  children: [
                    TextButton.icon(
                      onPressed: _selectAll,
                      icon: const Icon(Icons.select_all, size: 16),
                      label: const Text('Select All'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _deselectAll,
                      icon: const Icon(Icons.deselect, size: 16),
                      label: const Text('Deselect All'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppDesignSystem.getTextColorSecondary(context),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(AppDesignSystem.md),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    final isSelected = _selectedIds.contains(task.id);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppDesignSystem.sm),
                      child: TaskCard(
                        task: task,
                        isSelected: isSelected,
                        onSelect: () => _toggleSelect(task.id),
                        onEdit: () => _editTask(index),
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.all(AppDesignSystem.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        onPressed: () => Navigator.pop(context),
                        text: 'Cancel',
                        style: AppButtonStyle.ghost,
                      ),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Expanded(
                      flex: 2,
                      child: AppButton(
                        onPressed: _selectedIds.isEmpty ? null : _accept,
                        text: 'Accept (${_selectedIds.length})',
                        icon: const Icon(Icons.check, size: 16),
                        style: AppButtonStyle.primary,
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

/// Dialog chỉnh sửa thông tin chi tiết của một công việc trước khi lưu.
class _AiTaskEditDialog extends StatefulWidget {
  final TaskModel task;
  final void Function(TaskModel) onSave;

  const _AiTaskEditDialog({required this.task, required this.onSave});

  @override
  State<_AiTaskEditDialog> createState() => _AiTaskEditDialogState();
}

class _AiTaskEditDialogState extends State<_AiTaskEditDialog> {
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TaskCategory _category;
  late TaskPriority _priority;
  DateTime? _deadline;
  late List<SubTaskModel> _subtasks;
  final _newSubtaskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.task.name);
    _descController = TextEditingController(text: widget.task.description);
    _category = widget.task.category;
    _priority = widget.task.priority;
    _deadline = widget.task.deadline;
    _subtasks = List<SubTaskModel>.from(widget.task.subtasks);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _newSubtaskController.dispose();
    super.dispose();
  }

  /// Lưu các thay đổi đã chỉnh sửa của công việc.
  void _save() {
    if (_nameController.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task name must be at least 3 characters')),
      );
      return;
    }
    final updated = widget.task.copyWith(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      category: _category,
      priority: _priority,
      deadline: _deadline,
      subtasks: _subtasks,
    );
    widget.onSave(updated);
    Navigator.pop(context);
  }

  /// Chọn ngày và giờ làm thời hạn (deadline) cho công việc.
  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _deadline != null ? TimeOfDay.fromDateTime(_deadline!) : TimeOfDay.now(),
    );
    if (pickedTime == null || !mounted) return;

    setState(() {
      _deadline = DateTime(picked.year, picked.month, picked.day, pickedTime.hour, pickedTime.minute);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return SafeArea(
      child: Dialog(
        backgroundColor: AppDesignSystem.getCardBackground(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDesignSystem.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note, color: primaryColor, size: 24),
                        const SizedBox(width: AppDesignSystem.sm),
                        Text(
                          'Edit Task',
                          style: AppDesignSystem.headingLarge(context),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close, color: AppDesignSystem.getTextColorSecondary(context)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: AppDesignSystem.xl),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Task name',
                  labelText: 'Task Name',
                ),
                const SizedBox(height: AppDesignSystem.md),
                AppTextField(
                  controller: _descController,
                  hintText: 'Description (optional)',
                  labelText: 'Description',
                  maxLines: 2,
                ),
                const SizedBox(height: AppDesignSystem.md),
                Text(
                  'Category',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                Wrap(
                  spacing: AppDesignSystem.xs * 1.5,
                  runSpacing: AppDesignSystem.xs * 1.5,
                  children: TaskCategory.values.map((c) {
                    final sel = _category == c;
                    return InkWell(
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
                      onTap: () => setState(() => _category = c),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: sel ? c.color.withValues(alpha: 0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
                          border: Border.all(
                            color: sel ? c.color : AppDesignSystem.getCardBorderColor(context),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(c.icon, size: 12, color: c.color),
                            const SizedBox(width: 4),
                            Text(
                              c.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                color: sel ? c.color : AppDesignSystem.getTextColorSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppDesignSystem.md),
                Text(
                  'Priority',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                Wrap(
                  spacing: AppDesignSystem.xs * 1.5,
                  runSpacing: AppDesignSystem.xs * 1.5,
                  children: TaskPriority.values.map((p) {
                    final sel = _priority == p;
                    final color = p.color(isDark);
                    return InkWell(
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
                      onTap: () => setState(() => _priority = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: sel ? color.withValues(alpha: 0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
                          border: Border.all(
                            color: sel ? color : AppDesignSystem.getCardBorderColor(context),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(width: 6, height: 6, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                            const SizedBox(width: 4),
                            Text(
                              p.label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
                                color: sel ? color : AppDesignSystem.getTextColorSecondary(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppDesignSystem.md),
                Text(
                  'Deadline',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                InkWell(
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                  onTap: _pickDeadline,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppDesignSystem.getInputFillColor(context),
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                      border: Border.all(color: AppDesignSystem.getInputBorderColor(context)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_month_outlined, size: 16, color: primaryColor),
                        const SizedBox(width: AppDesignSystem.sm),
                        Expanded(
                          child: Text(
                            _deadline != null
                                ? app_utils.formatDateTime(_deadline)
                                : 'No deadline',
                            style: TextStyle(
                              fontSize: 13,
                              color: _deadline != null
                                  ? AppDesignSystem.getTextColorPrimary(context)
                                  : AppDesignSystem.getTextColorSecondary(context),
                            ),
                          ),
                        ),
                        if (_deadline != null)
                          GestureDetector(
                            onTap: () => setState(() => _deadline = null),
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: AppDesignSystem.getTextColorSecondary(context),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.md),
                Text(
                  'Subtasks',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _newSubtaskController,
                        hintText: 'Add a subtask...',
                        labelText: 'New Subtask',
                      ),
                    ),
                    const SizedBox(width: AppDesignSystem.sm),
                    IconButton(
                      onPressed: () {
                        final text = _newSubtaskController.text.trim();
                        if (text.isNotEmpty) {
                          setState(() {
                            _subtasks.add(SubTaskModel(
                              id: DateTime.now().millisecondsSinceEpoch.toString(),
                              name: text,
                              isCompleted: false,
                            ));
                            _newSubtaskController.clear();
                          });
                        }
                      },
                      icon: Icon(Icons.add_circle, color: primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: AppDesignSystem.sm),
                if (_subtasks.isNotEmpty)
                  Container(
                    constraints: const BoxConstraints(maxHeight: 150),
                    decoration: BoxDecoration(
                      color: AppDesignSystem.getInputFillColor(context),
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                      border: Border.all(color: AppDesignSystem.getInputBorderColor(context)),
                    ),
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.sm, vertical: AppDesignSystem.xs),
                      itemCount: _subtasks.length,
                      itemBuilder: (context, idx) {
                        final sub = _subtasks[idx];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2.0),
                          child: Row(
                            children: [
                              Icon(Icons.subdirectory_arrow_right, size: 16, color: AppDesignSystem.getTextColorSecondary(context)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextFormField(
                                  initialValue: sub.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppDesignSystem.getTextColorPrimary(context),
                                  ),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(vertical: 8),
                                    border: InputBorder.none,
                                  ),
                                  onChanged: (newVal) {
                                    _subtasks[idx] = sub.copyWith(name: newVal.trim());
                                  },
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                                onPressed: () {
                                  setState(() {
                                    _subtasks.removeAt(idx);
                                  });
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: AppDesignSystem.xl),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        onPressed: () => Navigator.pop(context),
                        text: 'Cancel',
                        style: AppButtonStyle.ghost,
                      ),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Expanded(
                      child: AppButton(
                        onPressed: _save,
                        text: 'Save',
                        style: AppButtonStyle.primary,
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
