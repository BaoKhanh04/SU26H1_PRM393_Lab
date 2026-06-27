import 'package:flutter/material.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/utils/date_utils.dart' as app_utils;
import 'package:todo_app/widgets/ai_task_dialog.dart';
import 'package:todo_app/widgets/task_detail_dialog.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/widgets/app_text_field.dart';
import 'package:todo_app/widgets/task_card.dart';


/*
 * Màn hình Task Manager - Quản lý công việc toàn diện
 * 
 * Mục đích: Cung cấp giao diện quản lý công việc đầy đủ tính năng với:
 * - 2 tab con: Task Manager và Task Deadlines
 * - Bộ lọc đa dạng: theo trạng thái, danh mục, mức ưu tiên
 * - Tìm kiếm công việc
 * - Tạo công việc thủ công hoặc bằng AI
 * - Chế độ chọn nhiều (bulk selection) để thao tác hàng loạt
 * - Sắp xếp theo ưu tiên và deadline
 * - Xem deadline: công việc sắp đến hạn và đã quá hạn
 * - Vuốt để xóa công việc
 * 
 * Các widget nội bộ:
 * - _TaskManagerScreenState: State chính của màn hình
 * - _CreateTaskSection: Form tạo công việc mới (có thể mở rộng)
 * - _AnimatedCheckIcon: Icon check với animation
 */


/*
 * Widget TaskManagerScreen - Widget Stateful chính của màn hình quản lý công việc
 * 
 * Sử dụng StatefulWidget vì cần quản lý:
 * - Trạng thái filter (bộ lọc)
 * - Từ khóa tìm kiếm
 * - Chế độ chọn nhiều (selection mode)
 * - Tab con đang active
 * - Form tạo công việc (mở rộng/thu gọn)
 */
class TaskManagerScreen extends StatefulWidget {
  // Danh sách công việc cần hiển thị/quản lý
  final List<TaskModel> tasks;
  
  // Callback khi toggle hoàn thành công việc
  final void Function(TaskModel) onToggle;
  
  // Callback khi xóa công việc
  final void Function(TaskModel) onDelete;
  
  // Callback khi sửa công việc
  final void Function(TaskModel) onEdit;
  
  // Callback khi thay đổi trạng thái công việc
  final void Function(TaskModel, TaskStatus) onStatusChanged;
  
  // Callback khi xóa nhiều công việc cùng lúc
  final void Function(List<TaskModel>) onBulkDelete;
  
  // Callback khi thay đổi trạng thái nhiều công việc
  final void Function(List<TaskModel>, TaskStatus) onBulkStatusChange;
  
  // Callback khi thêm công việc mới
  final void Function(TaskModel) onAddTask;
  
  // Callback khi thêm nhiều công việc (từ AI)
  final void Function(List<TaskModel>) onAddTasks;
  
  // Callback khi nhấn nút menu (nếu có)
  final VoidCallback? onMenuPressed;
  
  // Tab con khởi tạo (0: Task Manager, 1: Task Deadlines)
  final int? initialSubTab;
  
  // Bộ lọc deadline khởi tạo
  final int? initialDeadlineFilter;
  
  // Callback khi tab con thay đổi
  final ValueChanged<int>? onSubTabChanged;
  
  // Callback khi bộ lọc deadline thay đổi
  final ValueChanged<int>? onDeadlineFilterChanged;

  const TaskManagerScreen({
    super.key,
    required this.tasks,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    required this.onStatusChanged,
    required this.onBulkDelete,
    required this.onBulkStatusChange,
    required this.onAddTask,
    required this.onAddTasks,
    this.onMenuPressed,
    this.initialSubTab,
    this.initialDeadlineFilter,
    this.onSubTabChanged,
    this.onDeadlineFilterChanged,
  });

  @override
  State<TaskManagerScreen> createState() => _TaskManagerScreenState();
}


/*
 * State class cho TaskManagerScreen
 * Quản lý toàn bộ trạng thái của màn hình quản lý công việc
 */
class _TaskManagerScreenState extends State<TaskManagerScreen> {
  // Từ khóa tìm kiếm công việc
  String _searchQuery = '';
  
  // Bộ lọc theo trạng thái: 'All', 'Todo', 'Done'
  String _statusFilter = 'All';
  
  // Bộ lọc theo danh mục (null = không lọc)
  TaskCategory? _categoryFilter;
  
  // Bộ lọc theo mức ưu tiên (null = không lọc)
  TaskPriority? _priorityFilter;
  
  // Controller cho ô tìm kiếm
  final _searchController = TextEditingController();

  // Tập hợp các ID của công việc đang được chọn (trong chế độ bulk selection)
  final Set<String> _selectedIds = {};
  
  // Cờ bật/tắt chế độ chọn nhiều
  bool _isSelectionMode = false;

  // Tab con đang active (0: Task Manager, 1: Task Deadlines)
  late int _activeSubTab;

  @override
  void initState() {
    super.initState();
    // Khởi tạo tab con từ tham số hoặc mặc định là 0 (Task Manager)
    _activeSubTab = widget.initialSubTab ?? 0;
  }

  @override
  void didUpdateWidget(TaskManagerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Cập nhật tab con nếu có thay đổi từ bên ngoài
    if (widget.initialSubTab != null && widget.initialSubTab != _activeSubTab) {
      _activeSubTab = widget.initialSubTab!;
    }
  }

  // Chuyển đổi tab con
  void _changeSubTab(int tab) {
    setState(() {
      _activeSubTab = tab;
    });
    // Thông báo cho parent widget
    widget.onSubTabChanged?.call(tab);
  }

  @override
  void dispose() {
    // Giải phóng controller khi widget bị hủy
    _searchController.dispose();
    super.dispose();
  }

  /*
   * Toggle chọn/bỏ chọn một công việc trong chế độ bulk selection
   * Nếu bỏ chọn hết thì thoát khỏi chế độ chọn nhiều
   */
  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
        // Nếu không còn công việc nào được chọn, thoát chế độ chọn nhiều
        if (_selectedIds.isEmpty) _isSelectionMode = false;
      } else {
        _selectedIds.add(id);
      }
    });
  }

  /*
   * Bắt đầu chế độ chọn nhiều với một công việc được chọn
   * Được gọi khi user long press trên một công việc
   */
  void _startSelection(String id) {
    setState(() {
      _isSelectionMode = true;
      _selectedIds.add(id);
    });
  }

  // Thoát khỏi chế độ chọn nhiều và xóa tất cả lựa chọn
  void _exitSelection() {
    setState(() {
      _isSelectionMode = false;
      _selectedIds.clear();
    });
  }

  // Hiển thị dialog tạo công việc bằng AI
  void _showAiDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AiTaskDialog(
        onAccept: widget.onAddTasks,
      ),
    );
  }

  // Chọn tất cả công việc đang hiển thị (sau khi lọc)
  void _selectAll() {
    setState(() {
      _selectedIds.addAll(_filteredTasks.map((t) => t.id));
    });
  }

  // Xóa tất cả công việc đang được chọn
  void _deleteSelected() {
    final selected = widget.tasks.where((t) => _selectedIds.contains(t.id)).toList();
    widget.onBulkDelete(selected);
    _exitSelection();
  }

  // Thay đổi trạng thái tất cả công việc đang được chọn
  void _changeSelectedStatus(TaskStatus status) {
    final selected = widget.tasks.where((t) => _selectedIds.contains(t.id)).toList();
    widget.onBulkStatusChange(selected, status);
    _exitSelection();
  }

  /*
   * Hiển thị bottom sheet để chọn trạng thái mới cho các công việc đã chọn
   * Bottom sheet hiển thị 2 tùy chọn: To Do và Done
   */
  void _showBulkStatusSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Thanh kéo (drag handle)
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Text('Change Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : const Color(0xFF0F172A))),
            const SizedBox(height: 16),
            // Danh sách các trạng thái có thể chọn
            for (final status in TaskStatus.values)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    Navigator.pop(ctx);
                    _changeSelectedStatus(status);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withValues(alpha: isDark ? 0.1 : 0.07),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _statusColor(status).withValues(alpha: 0.3)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10, height: 10,
                          decoration: BoxDecoration(color: _statusColor(status), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 12),
                        Text(_statusLabel(status), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: isDark ? Colors.white : const Color(0xFF0F172A))),
                        const Spacer(),
                        Icon(Icons.chevron_right, color: _statusColor(status)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /*
   * Lấy danh sách công việc đã được lọc theo các tiêu chí:
   * - Từ khóa tìm kiếm (tìm trong tên, mô tả, danh mục, ưu tiên)
   * - Trạng thái (All, Todo, Done)
   * - Danh mục (null = tất cả)
   * - Mức ưu tiên (null = tất cả)
   * 
   * Sau khi lọc, danh sách được sắp xếp theo:
   * 1. Công việc chưa hoàn thành luôn ở trên
   * 2. Theo điểm ưu tiên (cao hơn = ưu tiên hơn)
   * 3. Theo deadline (quá hạn và sắp đến hạn được ưu tiên)
   * 4. Theo thời gian tạo (mới hơn = ưu tiên hơn)
   */
  List<TaskModel> get _filteredTasks {
    return widget.tasks.where((task) {
      // Lọc theo từ khóa tìm kiếm
      final query = _searchQuery.toLowerCase();
      final matchesSearch = query.isEmpty ||
          task.name.toLowerCase().contains(query) ||
          task.category.label.toLowerCase().contains(query) ||
          task.priority.label.toLowerCase().contains(query) ||
          task.description.toLowerCase().contains(query);

      // Lọc theo trạng thái
      final matchesStatus = _statusFilter == 'All' ||
          (_statusFilter == 'Completed' && task.isCompleted) ||
          (_statusFilter == 'Incomplete' && !task.isCompleted) ||
          (_statusFilter == 'Todo' && task.status == TaskStatus.todo) ||
          (_statusFilter == 'Done' && task.status == TaskStatus.done);

      // Lọc theo danh mục
      final matchesCategory = _categoryFilter == null || task.category == _categoryFilter;
      
      // Lọc theo mức ưu tiên
      final matchesPriority = _priorityFilter == null || task.priority == _priorityFilter;

      // Trả về true nếu thỏa mãn tất cả các điều kiện lọc
      return matchesSearch && matchesStatus && matchesCategory && matchesPriority;
    }).toList()
      // Sắp xếp danh sách đã lọc
      ..sort((a, b) {
        // Công việc chưa hoàn thành luôn ở trên
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }

        // Tính điểm ưu tiên cho mỗi công việc
        double score(TaskModel task) {
          double s = 0;
          // Điểm theo mức ưu tiên
          if (task.priority == TaskPriority.high) s += 3000;
          if (task.priority == TaskPriority.medium) s += 2000;
          if (task.priority == TaskPriority.low) s += 1000;
          
          // Điểm theo deadline
          if (task.deadline != null) {
            final diffHours = task.deadline!.difference(DateTime.now()).inHours;
            if (diffHours < 0) {
              // Quá hạn: cộng nhiều điểm ưu tiên nhất
              s += 1000;
            } else if (diffHours < 24) {
              // Đến hạn trong 24 giờ
              s += 800;
            } else if (diffHours < 72) {
              // Đến hạn trong 3 ngày
              s += 500;
            } else if (diffHours < 168) {
              // Đến hạn trong 1 tuần
              s += 200;
            }
          }
          return s;
        }

        // So sánh theo điểm ưu tiên
        final cmp = score(b).compareTo(score(a));
        if (cmp != 0) return cmp;
        
        // Nếu cùng điểm, so sánh theo thời gian tạo (mới hơn ưu tiên hơn)
        return b.createdAt.compareTo(a.createdAt);
      });
  }

  // Xóa tất cả các bộ lọc, đặt về trạng thái mặc định
  void _clearFilters() {
    setState(() {
      _searchQuery = '';
      _statusFilter = 'All';
      _categoryFilter = null;
      _priorityFilter = null;
      _searchController.clear();
    });
  }

  // Kiểm tra xem có bộ lọc nào đang active không
  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _statusFilter != 'All' ||
      _categoryFilter != null ||
      _priorityFilter != null;

  /*
   * Xây dựng header của màn hình
   * Bao gồm: nút menu, tiêu đề, badge hiển thị số công việc đã lọc
   */
  Widget _buildHeader(bool isDark, Color primaryColor) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      leading: widget.onMenuPressed != null
          ? IconButton(
              icon: const Icon(Icons.menu),
              onPressed: widget.onMenuPressed,
            )
          : Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(Icons.list_alt_outlined, size: 22, color: primaryColor),
            ),
      title: Text(
        'Task Manager',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white : const Color(0xFF0F172A),
        ),
      ),
      actions: [
        // Badge hiển thị số công việc đã lọc / tổng số
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primaryColor.withAlpha(38),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_filteredTasks.length} / ${widget.tasks.length}',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: primaryColor),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Column(
      children: [
        // Header của màn hình
        _buildHeader(isDark, primaryColor),
        
        // Thanh tab con (Task Manager / Task Deadlines)
        _buildSubTabBar(isDark, primaryColor),
        
        // Thanh chọn nhiều (hiển thị khi đang ở chế độ bulk selection)
        if (_isSelectionMode) _buildSelectionBar(isDark, primaryColor),
        
        // Nội dung chính của màn hình
        Expanded(
          child: SafeArea(
            top: false,
            child: _activeSubTab == 0
                // Tab Task Manager
                ? (_isSelectionMode
                    // Chế độ chọn nhiều
                    ? _buildSelectionTaskList(isDark, primaryColor)
                    // Chế độ bình thường
                    : _buildBody(isDark, primaryColor))
                // Tab Task Deadlines
                : _buildDeadlinesView(isDark, primaryColor),
          ),
        ),
      ],
    );
  }

  /*
   * Thanh công cụ cho chế độ chọn nhiều
   * Hiển thị: nút đóng, số công việc đã chọn, nút chọn tất cả, nút xóa, nút đổi trạng thái
   */
  Widget _buildSelectionBar(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: isDark ? 0.2 : 0.1),
        border: Border(
          bottom: BorderSide(color: primaryColor.withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          // Nút đóng (thoát chế độ chọn nhiều)
          IconButton(
            icon: Icon(Icons.close, color: primaryColor),
            onPressed: _exitSelection,
          ),
          // Số công việc đã chọn
          Text(
            '${_selectedIds.length} selected',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: primaryColor),
          ),
          const Spacer(),
          // Nút chọn tất cả
          IconButton(
            icon: Icon(Icons.select_all, color: primaryColor),
            tooltip: 'Select All',
            onPressed: _selectAll,
          ),
          // Nút xóa các công việc đã chọn
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Color(0xFFFF6B6B)),
            tooltip: 'Delete',
            onPressed: _selectedIds.isNotEmpty ? _deleteSelected : null,
          ),
          // Nút thay đổi trạng thái
          IconButton(
            icon: Icon(Icons.swap_horiz, color: primaryColor),
            tooltip: 'Change Status',
            onPressed: _selectedIds.isNotEmpty ? _showBulkStatusSheet : null,
          ),
        ],
      ),
    );
  }

  // Danh sách công việc trong chế độ chọn nhiều
  Widget _buildSelectionTaskList(bool isDark, Color primaryColor) {
    return CustomScrollView(
      slivers: [
        // Hiển thị thông báo nếu không có công việc nào
        if (_filteredTasks.isEmpty)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off, size: 64, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                  const SizedBox(height: 12),
                  Text('No tasks selected', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8))),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = _filteredTasks[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildTaskItem(task, isDark, primaryColor),
                  );
                },
                childCount: _filteredTasks.length,
              ),
            ),
          ),
      ],
    );
  }

  /*
   * Xây dựng nội dung chính của tab Task Manager
   * Bao gồm: thanh tìm kiếm, form tạo công việc, bộ lọc, danh sách công việc
   */
  Widget _buildBody(bool isDark, Color primaryColor) {
    return CustomScrollView(
      slivers: [
        // Phần đầu: tìm kiếm, tạo công việc, bộ lọc
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ô tìm kiếm công việc
                AppTextField(
                  controller: _searchController,
                  hintText: 'Search tasks...',
                  labelText: 'Search tasks...',
                  prefixIcon: Icon(Icons.search, color: primaryColor, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, size: 18, color: AppDesignSystem.getTextColorSecondary(context)),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  onChanged: (v) => setState(() => _searchQuery = v),
                ),
                const SizedBox(height: 12),
                
                // Form tạo công việc (thủ công + AI)
                _CreateTaskSection(
                  isDark: isDark,
                  primaryColor: primaryColor,
                  onManualAdd: widget.onAddTask,
                  onAiGenerate: _showAiDialog,
                ),
                const SizedBox(height: 16),
                
                // Hàng filter chips: Trạng thái (All, Todo, Done)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Nút xóa tất cả bộ lọc (chỉ hiển thị khi có filter active)
                      if (_hasActiveFilters)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: _clearFilters,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(color: const Color(0xFFFF6B6B).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFFF6B6B))),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.clear, size: 14, color: Color(0xFFFF6B6B)),
                                const SizedBox(width: 4),
                                Text('Clear', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFFF6B6B))),
                              ]),
                            ),
                          ),
                        ),
                      // Các chip lọc theo trạng thái
                      ...['All', 'Todo', 'Done'].map(
                        (f) => Padding(padding: const EdgeInsets.only(right: 8), child: _buildFilterChip(f, primaryColor, isDark)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                // Hàng filter chips: Danh mục + Ưu tiên
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Chip "All Categories"
                      _buildCategoryChip(null, 'All Categories', isDark),
                      // Các chip lọc theo danh mục
                      ...TaskCategory.values.map((c) => Padding(padding: const EdgeInsets.only(right: 8), child: _buildCategoryChip(c, c.label, isDark))),
                      // Divider ngăn cách giữa categories và priorities
                      Container(width: 1, height: 24, margin: const EdgeInsets.symmetric(horizontal: 8), color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                      // Chip "All Priorities"
                      _buildPriorityChip(null, isDark),
                      const SizedBox(width: 8),
                      // Các chip lọc theo mức ưu tiên
                      ...TaskPriority.values.map((p) => Padding(padding: const EdgeInsets.only(right: 8), child: _buildPriorityChip(p, isDark))),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        
        // Hiển thị thông báo trống nếu không có công việc
        if (_filteredTasks.isEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(32),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: widget.tasks.isEmpty
                    // Không có công việc nào trong hệ thống
                    ? Column(
                        children: [
                          const Text('📝', style: TextStyle(fontSize: 48)),
                          const SizedBox(height: 12),
                          Text(
                            'No tasks yet',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Create your first task above',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
                            ),
                          ),
                        ],
                      )
                    // Không có công việc nào thỏa mãn bộ lọc
                    : Column(
                        children: [
                          Icon(Icons.search_off, size: 64, color: isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
                          const SizedBox(height: 12),
                          Text(
                            'No tasks match your filters',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: isDark ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: _clearFilters,
                            child: const Text('Clear filters'),
                          ),
                        ],
                      ),
              ),
            ),
          )
        else
          // Danh sách công việc đã lọc
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final task = _filteredTasks[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildTaskItem(task, isDark, primaryColor),
                  );
                },
                childCount: _filteredTasks.length,
              ),
            ),
          ),
      ],
    );
  }

  // Hiển thị dialog chi tiết công việc
  void _showTaskDetailDialog(TaskModel task) {
    showDialog(
      context: context,
      builder: (ctx) => TaskDetailDialog(
        task: task,
        onToggle: () => widget.onToggle(task),
        onEdit: () => widget.onEdit(task),
        onDelete: () => widget.onDelete(task),
        onStatusChanged: (s) => widget.onStatusChanged(task, s),
        onSubtasksChanged: (subtasks) {
          setState(() => task.subtasks = subtasks);
        },
      ),
    );
  }

  /*
   * Tạo chip lọc theo trạng thái
   * Chip được highlight khi được chọn
   */
  Widget _buildFilterChip(String filter, Color primaryColor, bool isDark) {
    final isSelected = _statusFilter == filter;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _statusFilter = filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : AppDesignSystem.getCardBackground(context),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? primaryColor : AppDesignSystem.getCardBorderColor(context)),
        ),
        child: Text(_displayName(filter), style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? (isDark ? const Color(0xFF0F172A) : Colors.white) : AppDesignSystem.getTextColorSecondary(context))),
      ),
    );
  }

  /*
   * Tạo chip lọc theo danh mục
   * Hiển thị icon và tên danh mục với màu tương ứng
   */
  Widget _buildCategoryChip(TaskCategory? cat, String label, bool isDark) {
    final isSelected = _categoryFilter == cat;
    final color = cat?.color ?? Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _categoryFilter = cat),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : AppDesignSystem.getCardBorderColor(context)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (cat != null) ...[Icon(cat.icon, size: 14, color: isSelected ? color : AppDesignSystem.getTextColorSecondary(context)), const SizedBox(width: 5)],
          Text(label, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400, color: isSelected ? color : AppDesignSystem.getTextColorSecondary(context))),
        ]),
      ),
    );
  }

  /*
   * Tạo chip lọc theo mức ưu tiên
   * Hiển thị chấm tròn màu và tên mức ưu tiên
   */
  Widget _buildPriorityChip(TaskPriority? p, bool isDark) {
    final isSelected = _priorityFilter == p;
    final color = p != null ? p.color(isDark) : Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _priorityFilter = p),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : AppDesignSystem.getCardBorderColor(context)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (p != null) ...[
              Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 5),
            ],
            Text(
              p?.label ?? 'All Priorities',
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : AppDesignSystem.getTextColorSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
   * Xây dựng item công việc trong danh sách
   * Hỗ trợ:
   * - Vuốt để xóa (từ phải sang trái)
   * - Long press để bắt đầu chế độ chọn nhiều
   * - Tap để xem chi tiết hoặc toggle chọn (tùy chế độ)
   */
  Widget _buildTaskItem(TaskModel task, bool isDark, Color primaryColor, {TaskModel? displayTask}) {
    final cardTask = displayTask ?? task;
    final isSelected = _selectedIds.contains(task.id);
    return Dismissible(
      key: Key(task.id),
      // Chỉ cho vuốt từ phải sang trái (xóa)
      direction: DismissDirection.endToStart,
      // Background màu đỏ khi vuốt
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      // Xử lý khi vuốt xong
      onDismissed: (_) {
        widget.onDelete(task);
      },
      child: GestureDetector(
        // Long press để bắt đầu chọn nhiều (chỉ ở tab Task Manager và không trong chế độ chọn)
        onLongPress: () {
          if (_activeSubTab == 0 && !_isSelectionMode) {
            _startSelection(task.id);
          }
        },
        // Tap: toggle chọn (nếu đang chọn nhiều) hoặc xem chi tiết
        onTap: () {
          if (_isSelectionMode) {
            _toggleSelection(task.id);
          } else {
            _showTaskDetailDialog(task);
          }
        },
        child: TaskCard(
          task: cardTask,
          isSelected: isSelected,
          onSelect: _isSelectionMode ? () => _toggleSelection(task.id) : null,
          onToggle: _isSelectionMode ? null : () => widget.onToggle(task),
          onEdit: _isSelectionMode ? null : () => widget.onEdit(task),
          onDelete: _isSelectionMode ? null : () => widget.onDelete(task),
          onStatusChanged: (status) => widget.onStatusChanged(task, status),
          onDetail: () => _showTaskDetailDialog(task),
          showStatusRow: true,
        ),
      ),
    );
  }

  // Chuyển đổi tên filter sang tên hiển thị
  String _displayName(String filter) {
    switch (filter) {
      case 'All': return 'All Status';
      case 'Todo': return 'To Do';
      case 'Done': return 'Done';
      default: return filter;
    }
  }

  // Lấy màu theo trạng thái
  Color _statusColor(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo: return const Color(0xFF0D9488);
      case TaskStatus.done: return const Color(0xFF2DC653);
    }
  }

  // Lấy nhãn theo trạng thái
  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo: return 'To Do';
      case TaskStatus.done: return 'Done';
    }
  }

  /*
   * Xây dựng thanh tab con
   * 2 tabs: Task Manager và Task Deadlines
   */
  Widget _buildSubTabBar(bool isDark, Color primaryColor) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(
          color: AppDesignSystem.getCardBorderColor(context),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildSubTabItem('Task Manager', 0, isDark, primaryColor),
          ),
          Expanded(
            child: _buildSubTabItem('Task Deadlines', 1, isDark, primaryColor),
          ),
        ],
      ),
    );
  }

  // Xây dựng một tab con đơn lẻ
  Widget _buildSubTabItem(String label, int index, bool isDark, Color primaryColor) {
    final isSelected = _activeSubTab == index;
    return InkWell(
      onTap: () => _changeSubTab(index),
      borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          // Nền trắng khi được chọn (trong chế độ sáng)
          // Hoặc màu primary khi được chọn (trong chế độ tối)
          color: isSelected 
              ? (isDark ? primaryColor : Colors.white) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
          boxShadow: isSelected && !isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected
                  ? (isDark ? Colors.white : primaryColor)
                  : AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
        ),
      ),
    );
  }

  /*
   * Xây dựng header cho một section trong tab Deadlines
   * Header gồm: icon, tiêu đề, badge số lượng
   */
  Widget _buildSectionHeader(String title, int count, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: [
          // Icon trong vòng tròn màu
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          // Tiêu đề section
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppDesignSystem.getTextColorPrimary(context),
            ),
          ),
          const SizedBox(width: 8),
          // Badge số lượng
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget hiển thị khi không có công việc trong section
  Widget _buildEmptyPlaceholder(String message, IconData icon, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 36, color: color.withValues(alpha: 0.5)),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(
              fontSize: 13,
              color: AppDesignSystem.getTextColorSecondary(context),
            ),
          ),
        ],
      ),
    );
  }

  /*
   * Xây dựng tab Task Deadlines
   * Hiển thị 2 phần:
   * - Upcoming: Công việc đến hạn trong 3 ngày tới
   * - Overdue: Công việc đã quá hạn
   */
  Widget _buildDeadlinesView(bool isDark, Color primaryColor) {
    final now = DateTime.now();
    
    // Lọc công việc quá hạn (deadline đã qua, chưa hoàn thành)
    final overdueList = widget.tasks.where((t) => t.deadline != null && !t.isCompleted && now.isAfter(t.deadline!)).toList();
    
    // Lọc công việc sắp đến hạn (trong 3 ngày tới, chưa hoàn thành)
    final upcomingList = widget.tasks.where((t) => t.deadline != null && !t.isCompleted && t.deadline!.isAfter(now) && t.deadline!.isBefore(now.add(const Duration(days: 3)))).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        // ===== SECTION UPCOMING (Sắp đến hạn) =====
        _buildSectionHeader('Upcoming', upcomingList.length, const Color(0xFFFFC857), Icons.event_outlined),
        const SizedBox(height: 4),
        if (upcomingList.isEmpty)
          // Hiển thị placeholder nếu không có công việc sắp đến hạn
          _buildEmptyPlaceholder('No upcoming tasks due soon.', Icons.event_available_outlined, const Color(0xFFFFC857))
        else
          // Danh sách công việc sắp đến hạn với thông tin thời gian còn lại
          ...upcomingList.map((task) {
            final diff = task.deadline!.difference(now);
            String text;
            // Tính toán thời gian còn lại (ngày, giờ, phút)
            if (diff.inDays > 0) {
              text = '${diff.inDays} days';
            } else if (diff.inHours > 0) {
              text = '${diff.inHours} hours';
            } else if (diff.inMinutes > 0) {
              text = '${diff.inMinutes} minutes';
            } else {
              text = 'a few seconds';
            }
            // Tạo bản sao công việc với tên thêm thông tin thời gian
            final displayTask = task.copyWith(name: '${task.name} ($text)');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildTaskItem(task, isDark, primaryColor, displayTask: displayTask),
            );
          }),
        
        // Divider giữa 2 section
        const SizedBox(height: AppDesignSystem.lg),
        const Divider(height: 1),
        const SizedBox(height: AppDesignSystem.md),

        // ===== SECTION OVERDUE (Đã quá hạn) =====
        _buildSectionHeader('Overdue', overdueList.length, const Color(0xFFFF6B6B), Icons.warning_amber_rounded),
        const SizedBox(height: 4),
        if (overdueList.isEmpty)
          // Hiển thị placeholder nếu không có công việc quá hạn
          _buildEmptyPlaceholder('No overdue tasks!', Icons.check_circle_outline, const Color(0xFF2DC653))
        else
          // Danh sách công việc quá hạn với thông tin thời gian đã quá
          ...overdueList.map((task) {
            final diff = now.difference(task.deadline!);
            String text;
            // Tính toán thời gian đã quá (ngày, giờ, phút)
            if (diff.inDays > 0) {
              text = '${diff.inDays} days';
            } else if (diff.inHours > 0) {
              text = '${diff.inHours} hours';
            } else if (diff.inMinutes > 0) {
              text = '${diff.inMinutes} minutes';
            } else {
              text = 'a few seconds';
            }
            // Tạo bản sao công việc với tên thêm thông tin thời gian
            final displayTask = task.copyWith(name: '${task.name} ($text)');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildTaskItem(task, isDark, primaryColor, displayTask: displayTask),
            );
          }),
        
        // Khoảng trống cuối để tránh bị che bởi bottom navigation
        const SizedBox(height: 60),
      ],
    );
  }
}


/*
 * Widget _CreateTaskSection - Form tạo công việc mới
 * 
 * Cung cấp 2 cách tạo công việc:
 * 1. Tạo thủ công: Click vào nút để mở rộng form, điền thông tin
 * 2. Tạo bằng AI: Click nút AI để mở dialog tạo công việc thông minh
 * 
 * Form thủ công bao gồm:
 * - Tên công việc (bắt buộc, tối thiểu 3 ký tự)
 * - Mô tả (tùy chọn)
 * - Danh mục (dropdown)
 * - Mức ưu tiên (dropdown)
 * - Deadline (date picker)
 */
class _CreateTaskSection extends StatefulWidget {
  // Theme của ứng dụng
  final bool isDark;
  
  // Màu primary
  final Color primaryColor;
  
  // Callback khi thêm công việc thủ công
  final void Function(TaskModel) onManualAdd;
  
  // Callback khi mở dialog tạo bằng AI
  final VoidCallback onAiGenerate;

  const _CreateTaskSection({
    required this.isDark,
    required this.primaryColor,
    required this.onManualAdd,
    required this.onAiGenerate,
  });

  @override
  State<_CreateTaskSection> createState() => _CreateTaskSectionState();
}

class _CreateTaskSectionState extends State<_CreateTaskSection> {
  // Controller cho ô tên công việc
  final _nameCtrl = TextEditingController();
  
  // Controller cho ô mô tả
  final _descCtrl = TextEditingController();
  
  // Danh mục được chọn (mặc định: work)
  TaskCategory _cat = TaskCategory.work;
  
  // Mức ưu tiên được chọn (mặc định: medium)
  TaskPriority _pri = TaskPriority.medium;
  
  // Deadline được chọn (null = không có deadline)
  DateTime? _deadline;
  
  // Cờ mở rộng/thu gọn form
  bool _expanded = false;
  
  // Số phút nhắc nhở trước deadline (mặc định: 0 = không nhắc)
  int _reminderMinutes = 0;

  @override
  void dispose() {
    // Giải phóng controllers khi widget bị hủy
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  // Xử lý submit form tạo công việc
  void _submit() {
    final name = _nameCtrl.text.trim();
    // Validate: tên công việc phải có ít nhất 3 ký tự
    if (name.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task name must be at least 3 characters')));
      return;
    }
    
    // Tạo công việc mới với các thông tin đã nhập
    widget.onManualAdd(TaskModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      description: _descCtrl.text.trim(),
      category: _cat,
      priority: _pri,
      deadline: _deadline,
      reminderMinutes: _deadline != null ? _reminderMinutes : 0,
    ));
    
    // Reset form
    _nameCtrl.clear();
    _descCtrl.clear();
    setState(() { 
      _expanded = false; 
      _deadline = null; 
      _cat = TaskCategory.work; 
      _pri = TaskPriority.medium; 
      _reminderMinutes = 0; 
    });
  }

  // Mở date picker để chọn deadline
  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    // Chỉ cho phép chọn ngày trong tương lai (tối đa 5 năm)
    final picked = await showDatePicker(
      context: context, 
      initialDate: _deadline ?? now, 
      firstDate: now, 
      lastDate: now.add(const Duration(days: 365 * 5))
    );
    if (picked == null || !mounted) return;
    
    // Sau khi chọn ngày, mở time picker để chọn giờ
    final pickedTime = await showTimePicker(
      context: context, 
      initialTime: _deadline != null ? TimeOfDay.fromDateTime(_deadline!) : TimeOfDay.now()
    );
    if (pickedTime == null || !mounted) return;
    
    // Cập nhật deadline với ngày và giờ đã chọn
    setState(() { 
      _deadline = DateTime(picked.year, picked.month, picked.day, pickedTime.hour, pickedTime.minute); 
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final primaryColor = widget.primaryColor;
    return Column(
      children: [
        // ===== HÀNG HEADER: Nút tạo công việc + Nút AI =====
        Row(
          children: [
            // Nút mở rộng form tạo công việc thủ công
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                onTap: () => setState(() => _expanded = !_expanded),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppDesignSystem.getCardBackground(context),
                    borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                    border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
                  ),
                  child: Row(
                    children: [
                      // Icon dấu cộng trong vòng tròn
                      Container(
                        padding: const EdgeInsets.all(AppDesignSystem.sm),
                        decoration: BoxDecoration(color: primaryColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm)),
                        child: Icon(Icons.add, color: primaryColor, size: 20),
                      ),
                      const SizedBox(width: 12),
                      // Text hiển thị trạng thái của form
                      Expanded(child: Text(_expanded ? 'Create Task' : 'Create a new task...', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppDesignSystem.getTextColorPrimary(context)))),
                      // Icon mở rộng/thu gọn
                      Icon(_expanded ? Icons.expand_less : Icons.expand_more, color: AppDesignSystem.getTextColorSecondary(context)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            
            // Nút tạo công việc bằng AI
            InkWell(
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
              onTap: widget.onAiGenerate,
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.15 : 0.1),
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                  border: Border.all(color: const Color(0xFF6366F1).withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, color: Color(0xFF6366F1), size: 20),
                    const SizedBox(width: 8),
                    const Text('by AI', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6366F1))),
                  ],
                ),
              ),
            ),
          ],
        ),
        
        // ===== FORM MỞ RỘNG (khi _expanded = true) =====
        if (_expanded) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppDesignSystem.getCardBackground(context),
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
              border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              // Ô nhập tên công việc
              AppTextField(
                controller: _nameCtrl,
                hintText: 'Task name (min 3 characters)',
                labelText: 'Task Name',
                validator: (v) => v == null || v.trim().length < 3 ? 'Task name must be at least 3 characters' : null,
              ),
              const SizedBox(height: 10),
              
              // Ô nhập mô tả
              AppTextField(
                controller: _descCtrl,
                maxLines: 2,
                hintText: 'Description (optional)',
                labelText: 'Description',
                prefixIcon: Icon(Icons.notes, size: 18, color: primaryColor.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 12),
              
              // Hàng chứa 2 dropdown: Danh mục và Ưu tiên
              Row(children: [
                Expanded(child: _buildCategoryDropdown(isDark)),
                const SizedBox(width: 8),
                Expanded(child: _buildPriorityDropdown(isDark)),
              ]),
              const SizedBox(height: 8),
              
              // Nút chọn deadline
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
                  child: Row(children: [
                    Icon(Icons.calendar_month_outlined, size: 18, color: primaryColor),
                    const SizedBox(width: 8),
                    Expanded(child: Text(
                      _deadline != null 
                        ? app_utils.formatDateTime(_deadline) 
                        : 'Set deadline (optional)', 
                      style: TextStyle(
                        fontSize: 13, 
                        color: _deadline != null 
                          ? AppDesignSystem.getTextColorPrimary(context) 
                          : AppDesignSystem.getTextColorSecondary(context)
                      )
                    )),
                    // Nút xóa deadline nếu đã chọn
                    if (_deadline != null) InkWell(
                      onTap: () => setState(() => _deadline = null), 
                      child: Icon(Icons.close, size: 16, color: AppDesignSystem.getTextColorSecondary(context))
                    ),
                  ]),
                ),
              ),
              
              const SizedBox(height: 12),
              
              // Nút tạo công việc
              AppButton(
                onPressed: _submit,
                text: 'Create Task',
                style: AppButtonStyle.primary,
              ),
            ]),
          ),
        ],
      ],
    );
  }

  // Dropdown chọn danh mục công việc
  Widget _buildCategoryDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppDesignSystem.getInputFillColor(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: AppDesignSystem.getInputBorderColor(context)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskCategory>(
          value: _cat,
          isExpanded: true,
          dropdownColor: AppDesignSystem.getCardBackground(context),
          style: TextStyle(fontSize: 13, color: AppDesignSystem.getTextColorPrimary(context)),
          items: TaskCategory.values.map((c) => DropdownMenuItem(
            value: c, 
            child: Row(
              children: [
                Icon(c.icon, size: 15, color: c.color), 
                const SizedBox(width: 6), 
                Expanded(child: Text(c.label, overflow: TextOverflow.ellipsis))
              ]
            )
          )).toList(),
          onChanged: (v) { if (v != null) setState(() => _cat = v); },
        ),
      ),
    );
  }

  // Dropdown chọn mức ưu tiên công việc
  Widget _buildPriorityDropdown(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: AppDesignSystem.getInputFillColor(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: AppDesignSystem.getInputBorderColor(context)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<TaskPriority>(
          value: _pri,
          isExpanded: true,
          dropdownColor: AppDesignSystem.getCardBackground(context),
          style: TextStyle(fontSize: 13, color: AppDesignSystem.getTextColorPrimary(context)),
          items: TaskPriority.values.map((p) => DropdownMenuItem(
            value: p, 
            child: Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: p.color(isDark), shape: BoxShape.circle)), 
                const SizedBox(width: 6), 
                Expanded(child: Text(p.label, overflow: TextOverflow.ellipsis))
              ]
            )
          )).toList(),
          onChanged: (v) { if (v != null) setState(() => _pri = v); },
        ),
      ),
    );
  }
}


/*
 * Widget _AnimatedCheckIcon - Icon check với animation
 * 
 * Hiệu ứng animation scale khi icon xuất hiện:
 * - Scale từ 0 lên 1.2 (70% animation)
 * - Scale từ 1.2 về 1.0 (30% animation)
 * 
 * Được sử dụng để tạo hiệu ứng feedback khi hoàn thành công việc
 */
class _AnimatedCheckIcon extends StatefulWidget {
  const _AnimatedCheckIcon();

  @override
  State<_AnimatedCheckIcon> createState() => _AnimatedCheckIconState();
}

class _AnimatedCheckIconState extends State<_AnimatedCheckIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    // Khởi tạo animation controller với thời gian 400ms
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    // Animation scale với easing
    _scaleAnimation = TweenSequence<double>([
      // Phần 1: scale từ 0 lên 1.2 (70% thời gian)
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.2), weight: 70),
      // Phần 2: scale từ 1.2 về 1.0 với ease out (30% thời gian)
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 30),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    // Bắt đầu animation
    _controller.forward();
  }

  @override
  void dispose() {
    // Giải phóng controller khi widget bị hủy
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: const Icon(Icons.check, size: 14, color: Color(0xFF2DC653)),
    );
  }
}
