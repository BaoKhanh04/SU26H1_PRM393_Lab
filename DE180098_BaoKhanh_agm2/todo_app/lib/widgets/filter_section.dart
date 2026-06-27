import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';

/// Widget hiển thị bộ lọc cho danh sách công việc
/// Bao gồm bộ lọc theo trạng thái (Tất cả, Cần làm, Đang làm, Hoàn thành, Chưa hoàn thành)
/// Và bộ lọc theo danh mục công việc
/// Người dùng có thể chọn một bộ lọc trạng thái và một bộ lọc danh mục cùng lúc
class FilterSection extends StatelessWidget {
  /// Trạng thái lọc hiện tại
  final String selectedStatusFilter;
  /// Danh mục lọc hiện tại (null = tất cả)
  final TaskCategory? selectedCategoryFilter;
  /// Callback khi người dùng thay đổi bộ lọc trạng thái
  final ValueChanged<String> onStatusChanged;
  /// Callback khi người dùng thay đổi bộ lọc danh mục
  final ValueChanged<TaskCategory?> onCategoryChanged;

  const FilterSection({
    super.key,
    required this.selectedStatusFilter,
    required this.selectedCategoryFilter,
    required this.onStatusChanged,
    required this.onCategoryChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Hàng đầu tiên: các chip lọc theo trạng thái
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildStatusChip(context, 'All', isDark),
              const SizedBox(width: 8),
              _buildStatusChip(context, 'Todo', isDark),
              const SizedBox(width: 8),
              _buildStatusChip(context, 'InProgress', isDark),
              const SizedBox(width: 8),
              _buildStatusChip(context, 'Completed', isDark),
              const SizedBox(width: 8),
              _buildStatusChip(context, 'Incomplete', isDark),
            ],
          ),
        ),
        const SizedBox(height: 10),

        /// Hàng thứ hai: các chip lọc theo danh mục
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              /// Chip "Tất cả" cho danh mục
              _buildCategoryChip(context, null, 'Tất cả', isDark),
              const SizedBox(width: 8),
              /// Các chip cho từng danh mục có sẵn
              ...TaskCategory.values.map((cat) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _buildCategoryChip(context, cat, cat.label, isDark),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  /// Xây dựng chip lọc theo trạng thái
  /// Chip được highlight khi được chọn với màu chủ đạo của ứng dụng
  Widget _buildStatusChip(BuildContext context, String filter, bool isDark) {
    final isSelected = selectedStatusFilter == filter;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onStatusChanged(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : (isDark ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Text(
          _displayName(filter),
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            color: isSelected
                ? Colors.white
                : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
          ),
        ),
      ),
    );
  }

  /// Xây dựng chip lọc theo danh mục
  /// Hiển thị icon và tên danh mục, được highlight khi được chọn
  Widget _buildCategoryChip(BuildContext context, TaskCategory? cat, String label, bool isDark) {
    final isSelected = selectedCategoryFilter == cat;
    /// Màu của chip = màu danh mục hoặc màu chủ đạo nếu là "Tất cả"
    final color = cat?.color ?? Theme.of(context).colorScheme.primary;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onCategoryChanged(cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            /// Icon danh mục (không hiển thị cho "Tất cả")
            if (cat != null) ...[
              Icon(cat.icon, size: 14, color: isSelected ? color : (isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : (isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Chuyển đổi mã trạng thái sang tên hiển thị tiếng Việt
  String _displayName(String filter) {
    switch (filter) {
      case 'All':
        return 'Tất cả';
      case 'Todo':
        return 'Cần làm';
      case 'InProgress':
        return 'Đang làm';
      case 'Completed':
        return 'Hoàn thành';
      case 'Incomplete':
        return 'Chưa hoàn thành';
      default:
        return filter;
    }
  }
}
