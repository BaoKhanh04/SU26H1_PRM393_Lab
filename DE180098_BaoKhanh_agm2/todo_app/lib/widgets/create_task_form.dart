import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;

/// =============================================================================
/// CREATETASKFORM - Form tạo công việc mới
/// =============================================================================
/// Widget form dùng trong BottomSheet để tạo công việc mới.
/// Form bao gồm các trường:
/// - Tên công việc (bắt buộc, tối thiểu 3 ký tự)
/// - Mô tả (tùy chọn)
/// - Danh mục (Category dropdown)
/// - Độ ưu tiên (Priority dropdown)
/// - Deadline (DateTime picker)
/// - Nút tạo công việc
///
/// Props:
/// - [onAdd]: Callback khi submit form thành công, nhận TaskModel đã tạo
///
/// Cách sử dụng:
/// ```dart
/// showModalBottomSheet(
///   context: context,
///   builder: (context) => Padding(
///     padding: EdgeInsets.all(16),
///     child: CreateTaskForm(
///       onAdd: (task) => print('Created: ${task.name}'),
///     ),
///   ),
/// );
/// ```
/// =============================================================================
class CreateTaskForm extends StatefulWidget {
  /// Callback được gọi khi form submit thành công.
  /// Nhận vào TaskModel đã được tạo với ID mới.
  /// Dùng để thêm công việc vào database hoặc state management.
  final void Function(TaskModel) onAdd;

  const CreateTaskForm({super.key, required this.onAdd});

  @override
  State<CreateTaskForm> createState() => _CreateTaskFormState();
}

class _CreateTaskFormState extends State<CreateTaskForm> {
  /// Key của form để validate.
  /// Dùng GlobalKey<FormState> để gọi formKey.currentState.validate()
  final _formKey = GlobalKey<FormState>();

  /// Controller cho TextField tên công việc.
  final _nameController = TextEditingController();

  /// Controller cho TextField mô tả.
  final _descController = TextEditingController();

  /// Danh mục đang được chọn.
  /// Mặc định là TaskCategory.work (Công việc).
  TaskCategory _selectedCategory = TaskCategory.work;

  /// Độ ưu tiên đang được chọn.
  /// Mặc định là TaskPriority.medium (Trung bình).
  TaskPriority _selectedPriority = TaskPriority.medium;

  /// Deadline đang được chọn.
  /// Null nếu chưa chọn hoặc không có deadline.
  DateTime? _deadline;

  /// Clean up controllers khi widget bị dispose.
  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    super.dispose();
  }

  /// Xử lý submit form.
  /// Được gọi khi nhấn nút "Create Task".
  ///
  /// Quy trình:
  /// 1. Validate form (tên ít nhất 3 ký tự)
  /// 2. Tạo TaskModel với ID duy nhất
  /// 3. Gọi callback onAdd
  /// 4. Reset form về trạng thái ban đầu
  /// 5. Unfocus keyboard
  void _submit() {
    if (_formKey.currentState!.validate()) {
      // Tạo TaskModel với ID timestamp
      final task = TaskModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        description: _descController.text.trim(),
        category: _selectedCategory,
        priority: _selectedPriority,
        deadline: _deadline,
      );

      // Gọi callback để thêm công việc
      widget.onAdd(task);

      // Reset form
      _nameController.clear();
      _descController.clear();
      setState(() {
        _selectedCategory = TaskCategory.work;
        _selectedPriority = TaskPriority.medium;
        _deadline = null;
      });

      // Ẩn keyboard
      FocusScope.of(context).unfocus();
    }
  }

  /// Mở DatePicker để chọn deadline.
  ///
  /// Gồm 2 bước:
  /// 1. Chọn ngày (showDatePicker)
  /// 2. Chọn giờ (showTimePicker)
  ///
  /// Ngày cho phép: từ hôm nay đến 5 năm sau.
  Future<void> _pickDeadline() async {
    final now = DateTime.now();

    // Bước 1: Chọn ngày
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    // User hủy
    if (picked == null) return;
    if (!mounted) return;

    // Bước 2: Chọn giờ
    final pickedTime = await showTimePicker(
      context: context,
      // Giữ giờ cũ nếu đã chọn deadline trước đó
      initialTime: _deadline != null
          ? TimeOfDay.fromDateTime(_deadline!)
          : TimeOfDay.now(),
    );

    // User hủy
    if (pickedTime == null) return;
    if (!mounted) return;

    // Cập nhật state với datetime mới
    setState(() {
      _deadline = DateTime(
        picked.year,
        picked.month,
        picked.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // =========================================================================
          // TIÊU ĐỀ FORM
          // =========================================================================
          Text(
            'Create Task',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),

          // =========================================================================
          // TRƯỜNG TÊN CÔNG VIỆC
          // =========================================================================
          // Bắt buộc, tối thiểu 3 ký tự
          TextFormField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'Task name (min 3 characters)',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              ),
              prefixIcon: Icon(
                Icons.edit_note,
                color: primaryColor,
              ),
            ),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            // Validator: không được rỗng, ít nhất 3 ký tự
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Task name is required';
              }
              if (value.trim().length < 3) {
                return 'Task name must be at least 3 characters';
              }
              return null;
            },
            // Submit khi nhấn Enter
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 10),

          // =========================================================================
          // TRƯỜNG MÔ TẢ
          // =========================================================================
          // Tùy chọn, cho phép 2 dòng
          TextFormField(
            controller: _descController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Description (optional)',
              hintStyle: TextStyle(
                color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              ),
              prefixIcon: Icon(Icons.notes, color: primaryColor, size: 20),
            ),
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),

          // =========================================================================
          // HÀNG DROPDOWNS: DANH MỤC + ĐỘ ƯU TIÊN
          // =========================================================================
          Row(
            children: [
              // Dropdown Danh mục (nửa trái)
              Expanded(child: _buildCategoryDropdown(isDark)),
              const SizedBox(width: 10),
              // Dropdown Độ ưu tiên (nửa phải)
              Expanded(child: _buildPriorityDropdown(isDark)),
            ],
          ),
          const SizedBox(height: 10),

          // =========================================================================
          // DEADLINE PICKER
          // =========================================================================
          // Tap để mở DatePicker + TimePicker
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: _pickDeadline,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_month_outlined, size: 20, color: primaryColor),
                  const SizedBox(width: 10),
                  // Hiển thị deadline hoặc placeholder
                  Expanded(
                    child: Text(
                      _deadline != null
                          ? app_utils.formatDateTime(_deadline)  // Định dạng ngày giờ
                          : 'Set deadline (optional)',              // Placeholder
                      style: TextStyle(
                        fontSize: 14,
                        color: _deadline != null
                            ? (isDark ? Colors.white : const Color(0xFF0F172A))
                            : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8)),
                      ),
                    ),
                  ),
                  // Nút xóa deadline (chỉ hiện khi có deadline)
                  if (_deadline != null)
                    InkWell(
                      onTap: () => setState(() => _deadline = null),
                      child: Icon(
                        Icons.close,
                        size: 18,
                        color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // =========================================================================
          // NÚT TẠO CÔNG VIỆC
          // =========================================================================
          ElevatedButton(
            onPressed: _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_task, size: 20),
                SizedBox(width: 8),
                Text('Create Task'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng Dropdown cho Danh mục (Category).
  ///
  /// Các danh mục có sẵn:
  /// - Work (Công việc) - màu tím
  /// - Personal (Cá nhân) - màu xanh dương
  /// - Study (Học tập) - màu cam
  /// - Health (Sức khỏe) - màu hồng
  ///
  /// [isDark]: Theme hiện tại
  Widget _buildCategoryDropdown(bool isDark) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskCategory>(
          value: _selectedCategory,
          isExpanded: true,
          // Màu dropdown menu
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: primaryColor),
          // Items với icon và label
          items: TaskCategory.values.map((cat) {
            return DropdownMenuItem(
              value: cat,
              child: Row(
                children: [
                  Icon(cat.icon, size: 16, color: cat.color),
                  const SizedBox(width: 8),
                  Text(cat.label),
                ],
              ),
            );
          }).toList(),
          // Cập nhật state khi chọn
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedCategory = value);
            }
          },
        ),
      ),
    );
  }

  /// Xây dựng Dropdown cho Độ ưu tiên (Priority).
  ///
  /// Các mức độ ưu tiên:
  /// - High (Cao) - màu đỏ
  /// - Medium (Trung bình) - màu vàng
  /// - Low (Thấp) - màu xanh lá
  ///
  /// [isDark]: Theme hiện tại
  Widget _buildPriorityDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : const Color(0xFFE0F2FE),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskPriority>(
          value: _selectedPriority,
          isExpanded: true,
          // Màu dropdown menu
          dropdownColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
          // Items với chấm tròn màu và label
          items: TaskPriority.values.map((p) {
            return DropdownMenuItem(
              value: p,
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: p.color(isDark),  // Màu theo priority
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(p.label),
                ],
              ),
            );
          }).toList(),
          // Cập nhật state khi chọn
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedPriority = value);
            }
          },
        ),
      ),
    );
  }
}
