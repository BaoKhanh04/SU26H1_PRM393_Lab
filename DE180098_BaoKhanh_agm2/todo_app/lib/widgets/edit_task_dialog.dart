import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/widgets/app_text_field.dart';

/// Dialog chỉnh sửa công việc - cho phép người dùng thay đổi các trường thông tin của công việc
/// Bao gồm: tên, mô tả, danh mục, mức ưu tiên, thời hạn và nhắc nhở
/// Widget này sử dụng Form để validate dữ liệu đầu vào trước khi lưu
class EditTaskDialog extends StatefulWidget {
  /// Công việc cần chỉnh sửa
  final TaskModel task;
  /// Callback được gọi khi người dùng lưu thay đổi
  final void Function(TaskModel) onSave;

  const EditTaskDialog({
    super.key,
    required this.task,
    required this.onSave,
  });

  @override
  State<EditTaskDialog> createState() => _EditTaskDialogState();
}

/// State của EditTaskDialog - quản lý trạng thái form và các trường dữ liệu
class _EditTaskDialogState extends State<EditTaskDialog> {
  /// Khóa form để validate dữ liệu
  final _formKey = GlobalKey<FormState>();
  /// Controller cho trường tên công việc
  late TextEditingController _nameController;
  /// Controller cho trường mô tả công việc
  late TextEditingController _descController;
  /// Danh mục được chọn
  late TaskCategory _selectedCategory;
  /// Mức ưu tiên được chọn
  late TaskPriority _selectedPriority;
  /// Thời hạn công việc (null nếu không có)
  DateTime? _deadline;
  /// Số phút trước deadline để nhắc nhở
  late int _reminderMinutes;
  /// Thông báo lỗi cho trường deadline
  String? _deadlineError;

  /// Khởi tạo state - điền sẵn dữ liệu từ công việc cần chỉnh sửa
  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.task.name);
    _descController = TextEditingController(text: widget.task.description);
    _selectedCategory = widget.task.category;
    _selectedPriority = widget.task.priority;
    _deadline = widget.task.deadline;
    _reminderMinutes = widget.task.reminderMinutes;
  }

  /// Giải phóng bộ nhớ khi widget bị hủy
  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  /// Validate deadline - phải là thời điểm trong tương lai
  /// Trả về true nếu hợp lệ, false nếu deadline đã qua
  bool _validateDeadline() {
    if (_deadline != null && _deadline!.isBefore(DateTime.now())) {
      setState(() => _deadlineError = 'Deadline must be in the future');
      return false;
    }
    setState(() => _deadlineError = null);
    return true;
  }

  /// Xử lý khi người dùng nhấn nút Lưu
  /// Validate form và deadline, tạo công việc mới với dữ liệu đã chỉnh sửa
  void _save() {
    final deadlineOk = _validateDeadline();
    if (!_formKey.currentState!.validate() || !deadlineOk) return;

    /// Tạo bản sao công việc với các trường đã cập nhật
    final updatedTask = widget.task.copyWith(
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      category: _selectedCategory,
      priority: _selectedPriority,
      deadline: _deadline,
      reminderMinutes: _deadline != null ? _reminderMinutes : 0,
    );
    widget.onSave(updatedTask);
    Navigator.pop(context);
  }

  /// Mở date picker và time picker để chọn deadline
  /// Cho phép chọn ngày trong vòng 5 năm tới
  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    /// Mở dialog chọn ngày
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (pickedDate == null) return;
    if (!mounted) return;

    /// Mở dialog chọn giờ
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _deadline != null
          ? TimeOfDay.fromDateTime(_deadline!)
          : TimeOfDay.now(),
    );
    if (pickedTime == null) return;
    if (!mounted) return;

    /// Cập nhật deadline với ngày và giờ đã chọn
    setState(() {
      _deadline = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      _deadlineError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Dialog(
      backgroundColor: AppDesignSystem.getCardBackground(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesignSystem.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Header của dialog với icon và tiêu đề
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note, color: primaryColor, size: 24),
                        const SizedBox(width: AppDesignSystem.sm),
                        Text(
                          'Chỉnh sửa công việc',
                          style: AppDesignSystem.headingLarge(context),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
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

                /// Trường tên công việc với validation
                Text(
                  'Tên công việc',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                AppTextField(
                  controller: _nameController,
                  hintText: 'Tên công việc (ít nhất 3 ký tự)',
                  labelText: 'Tên công việc',
                  prefixIcon: Icon(Icons.edit_note, color: primaryColor, size: 20),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Vui lòng nhập tên công việc';
                    }
                    if (val.trim().length < 3) {
                      return 'Tên công việc phải có ít nhất 3 ký tự';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppDesignSystem.lg),

                /// Trường mô tả công việc
                Text(
                  'Mô tả',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xs * 1.5),
                AppTextField(
                  controller: _descController,
                  hintText: 'Thêm mô tả (không bắt buộc)',
                  labelText: 'Mô tả',
                  maxLines: 3,
                  prefixIcon: Icon(Icons.notes, color: primaryColor, size: 20),
                ),
                const SizedBox(height: AppDesignSystem.lg),

                /// Bộ chọn danh mục công việc
                Text(
                  'Danh mục',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.sm),
                _buildCategorySelector(isDark, primaryColor),
                const SizedBox(height: AppDesignSystem.lg),

                /// Bộ chọn mức ưu tiên
                Text(
                  'Mức ưu tiên',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.sm),
                _buildPrioritySelector(isDark),
                const SizedBox(height: AppDesignSystem.lg),

                /// Bộ chọn thời hạn
                Text(
                  'Thời hạn',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                const SizedBox(height: AppDesignSystem.sm),
                _buildDeadlinePicker(isDark, primaryColor),

                /// Hiển thị lỗi deadline nếu có
                if (_deadlineError != null) ...[
                  const SizedBox(height: AppDesignSystem.xs * 1.5),
                  Text(
                    _deadlineError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFFFF6B6B),
                    ),
                  ),
                ],

                /// Bộ chọn thời gian nhắc nhở (chỉ hiển thị khi có deadline)
                if (_deadline != null) ...[
                  const SizedBox(height: AppDesignSystem.lg),
                  Text(
                    'Nhắc nhở',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppDesignSystem.getTextColorSecondary(context),
                    ),
                  ),
                  const SizedBox(height: AppDesignSystem.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.md),
                    decoration: BoxDecoration(
                      color: AppDesignSystem.getInputFillColor(context),
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                      border: Border.all(
                        color: AppDesignSystem.getInputBorderColor(context),
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _reminderMinutes,
                        isExpanded: true,
                        dropdownColor: AppDesignSystem.getCardBackground(context),
                        style: TextStyle(
                          color: AppDesignSystem.getTextColorPrimary(context),
                          fontSize: 14,
                        ),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('Không nhắc nhở')),
                          DropdownMenuItem(value: 5, child: Text('5 phút trước')),
                          DropdownMenuItem(value: 10, child: Text('10 phút trước')),
                          DropdownMenuItem(value: 15, child: Text('15 phút trước')),
                          DropdownMenuItem(value: 30, child: Text('30 phút trước')),
                          DropdownMenuItem(value: 60, child: Text('1 giờ trước')),
                          DropdownMenuItem(value: 120, child: Text('2 giờ trước')),
                          DropdownMenuItem(value: 1440, child: Text('1 ngày trước')),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _reminderMinutes = val);
                          }
                        },
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppDesignSystem.xl),

                /// Nút Hủy và Lưu
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        onPressed: () => Navigator.pop(context),
                        text: 'Hủy',
                        style: AppButtonStyle.ghost,
                      ),
                    ),
                    const SizedBox(width: AppDesignSystem.md),
                    Expanded(
                      child: AppButton(
                        onPressed: _save,
                        text: 'Lưu thay đổi',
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

  /// Xây dựng bộ chọn danh mục dạng chip có thể chọn nhiều
  Widget _buildCategorySelector(bool isDark, Color primaryColor) {
    return Wrap(
      spacing: AppDesignSystem.sm,
      runSpacing: AppDesignSystem.sm,
      children: TaskCategory.values.map((cat) {
        final isSelected = _selectedCategory == cat;
        return InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
          onTap: () => setState(() => _selectedCategory = cat),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignSystem.md,
              vertical: AppDesignSystem.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? cat.color.withValues(alpha: 0.15)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
              border: Border.all(
                color: isSelected
                    ? cat.color
                    : AppDesignSystem.getCardBorderColor(context),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(cat.icon, size: 16, color: cat.color),
                const SizedBox(width: AppDesignSystem.xs * 1.5),
                Text(
                  cat.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? cat.color : AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Xây dựng bộ chọn mức ưu tiên dạng chip có thể chọn nhiều
  Widget _buildPrioritySelector(bool isDark) {
    return Wrap(
      spacing: AppDesignSystem.sm,
      runSpacing: AppDesignSystem.sm,
      children: TaskPriority.values.map((p) {
        final isSelected = _selectedPriority == p;
        final color = p.color(isDark);
        return InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
          onTap: () => setState(() => _selectedPriority = p),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDesignSystem.md,
              vertical: AppDesignSystem.sm,
            ),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusXl),
              border: Border.all(
                color: isSelected
                    ? color
                    : AppDesignSystem.getCardBorderColor(context),
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                ),
                const SizedBox(width: AppDesignSystem.xs * 1.5),
                Text(
                  p.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isSelected ? color : AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Xây dựng bộ chọn thời hạn - hiển thị ngày giờ đã chọn hoặc placeholder
  Widget _buildDeadlinePicker(bool isDark, Color primaryColor) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
      onTap: _pickDeadline,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDesignSystem.md,
          vertical: AppDesignSystem.md,
        ),
        decoration: BoxDecoration(
          color: AppDesignSystem.getInputFillColor(context),
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          border: Border.all(
            color: AppDesignSystem.getInputBorderColor(context),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_month_outlined, size: 18, color: primaryColor),
            const SizedBox(width: AppDesignSystem.sm),
            Expanded(
              child: Text(
                _deadline != null
                    ? app_utils.formatDateTime(_deadline)
                    : 'Đặt thời hạn (không bắt buộc)',
                style: TextStyle(
                  fontSize: 14,
                  color: _deadline != null
                      ? AppDesignSystem.getTextColorPrimary(context)
                      : AppDesignSystem.getTextColorSecondary(context),
                ),
              ),
            ),
            /// Nút xóa deadline nếu đã chọn
            if (_deadline != null)
              InkWell(
                onTap: () => setState(() {
                  _deadline = null;
                  _deadlineError = null;
                }),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: AppDesignSystem.getTextColorSecondary(context),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
