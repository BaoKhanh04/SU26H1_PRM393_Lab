// =============================================================================
// SETTINGS SCREEN - MÀN HÌNH CÀI ĐẶT
// =============================================================================
// 
// Mô tả:
//   SettingsScreen cho phép user tùy chỉnh các cài đặt của ứng dụng,
//   bao gồm giao diện (theme) và các giá trị mặc định cho tasks.
//
// Các tính năng chính:
//   1. Theme Mode Selector - Chọn chế độ giao diện (System/Light/Dark)
//   2. Default Priority - Chọn mức ưu tiên mặc định cho task mới
//   3. Default Category - Chọn danh mục mặc định cho task mới
//   4. About Section - Thông tin về ứng dụng
//
// Props:
//   - themeMode: Chế độ theme hiện tại
//   - onThemeChanged: Callback khi user chọn theme mới
//
// Data Persistence:
//   - Theme mode được lưu ở parent (HomeScreen)
//   - Priority/Category defaults được lưu trong SharedPreferences
// =============================================================================

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/models/task_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

// =============================================================================
// CLASS: SettingsScreen
// =============================================================================
//
// Widget Stateful vì:
//   - Quản lý default priority và category state
//   - Quản lý loading state khi load settings
//   - Cần load settings từ SharedPreferences trong initState
// =============================================================================

/// SettingsScreen - Màn hình cài đặt ứng dụng
/// 
/// Các cài đặt có sẵn:
///   - Theme Mode: System, Light, Dark
///   - Default Priority: Low, Medium, High
///   - Default Category: Personal, Work, Study, Health, Finance, Shopping
class SettingsScreen extends StatefulWidget {
  /// Chế độ theme hiện tại
  /// 
  /// Được truyền từ parent (HomeScreen)
  /// và hiển thị như selected option trong theme selector
  final ThemeMode themeMode;
  
  /// Callback khi user chọn theme mới
  /// 
  /// Được gọi khi user tap vào một theme option
  /// Parent sẽ update themeMode và rebuild UI
  final void Function(ThemeMode) onThemeChanged;

  /// Constructor
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

// =============================================================================
// STATE CLASS: _SettingsScreenState
// =============================================================================
//
// Quản lý:
//   - _defaultPriority: Mức ưu tiên mặc định cho task mới
//   - _defaultCategory: Danh mục mặc định cho task mới
//   - _isLoading: Loading state khi đang load settings
// =============================================================================

class _SettingsScreenState extends State<SettingsScreen> {
  // =========================================================================
  // DEFAULT SETTINGS
  // =========================================================================

  /// Mức ưu tiên mặc định cho task mới
  /// 
  /// Giá trị mặc định: TaskPriority.medium
  /// Được lưu trong SharedPreferences với key 'settings_default_priority'
  TaskPriority _defaultPriority = TaskPriority.medium;
  
  /// Danh mục mặc định cho task mới
  /// 
  /// Giá trị mặc định: TaskCategory.personal
  /// Được lưu trong SharedPreferences với key 'settings_default_category'
  TaskCategory _defaultCategory = TaskCategory.personal;

  /// Loading state khi đang load settings từ SharedPreferences
  bool _isLoading = true;

  // =========================================================================
  // LIFECYCLE: initState
  // =========================================================================
  //
  // Load settings từ SharedPreferences khi widget được mount
  // =========================================================================

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  // =========================================================================
  // METHOD: _loadSettings
  // =========================================================================
  //
  // Load các cài đặt từ SharedPreferences
  //
  // Keys:
  //   - 'settings_default_priority': int (TaskPriority index)
  //   - 'settings_default_category': int (TaskCategory index)
  //
  // Nếu không có data, sử dụng giá trị mặc định:
  //   - Priority: medium
  //   - Category: personal
  // =========================================================================

  /// Load các cài đặt từ SharedPreferences
  /// 
  /// Đọc:
  ///   - 'settings_default_priority': TaskPriority index (mặc định: medium.index)
  ///   - 'settings_default_category': TaskCategory index (mặc định: personal.index)
  /// 
  /// Cập nhật:
  ///   - _defaultPriority
  ///   - _defaultCategory
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Đọc priority index, mặc định là medium.index
      final priorityIndex = prefs.getInt('settings_default_priority') 
          ?? TaskPriority.medium.index;
      
      // Đọc category index, mặc định là personal.index
      final categoryIndex = prefs.getInt('settings_default_category') 
          ?? TaskCategory.personal.index;
      
      setState(() {
        // Chuyển index thành enum value
        _defaultPriority = TaskPriority.values[priorityIndex];
        _defaultCategory = TaskCategory.values[categoryIndex];
        _isLoading = false;
      });
    } catch (_) {
      // Nếu có lỗi, vẫn hiển thị với giá trị mặc định
      setState(() => _isLoading = false);
    }
  }

  // =========================================================================
  // METHOD: _savePriority
  // =========================================================================
  //
  // Lưu default priority vào SharedPreferences
  //
  // @param priority: TaskPriority enum value
  // 
  // Storage:
  //   Key: 'settings_default_priority'
  //   Value: priority.index (int)
  // =========================================================================

  /// Lưu default priority vào SharedPreferences
  /// 
  /// @param priority: TaskPriority cần lưu
  /// 
  /// Cập nhật:
  ///   1. Local state _defaultPriority
  ///   2. SharedPreferences với key 'settings_default_priority'
  Future<void> _savePriority(TaskPriority priority) async {
    setState(() => _defaultPriority = priority);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('settings_default_priority', priority.index);
  }

  // =========================================================================
  // METHOD: _saveCategory
  // =========================================================================
  //
  // Lưu default category vào SharedPreferences
  //
  // @param category: TaskCategory enum value
  // 
  // Storage:
  //   Key: 'settings_default_category'
  //   Value: category.index (int)
  // =========================================================================

  /// Lưu default category vào SharedPreferences
  /// 
  /// @param category: TaskCategory cần lưu
  /// 
  /// Cập nhật:
  ///   1. Local state _defaultCategory
  ///   2. SharedPreferences với key 'settings_default_category'
  Future<void> _saveCategory(TaskCategory category) async {
    setState(() => _defaultCategory = category);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('settings_default_category', category.index);
  }

  // =========================================================================
  // BUILD METHOD
  // =========================================================================
  //
  // Cấu trúc UI:
  //   1. Loading state (CircularProgressIndicator)
  //   2. SingleChildScrollView với các sections:
  //      - Appearance (Theme selector)
  //      - Task Preferences (Default Priority, Default Category)
  //      - About (App info)
  // =========================================================================

  @override
  Widget build(BuildContext context) {
    // Theme detection
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    // Loading state
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // =================================================================
          // APPEARANCE SECTION
          // =================================================================
          // 
          // Theme Mode Selector:
          //   - System: Theo system settings
          //   - Light: Luôn sáng
          //   - Dark: Luôn tối
          // =================================================================
          _buildSectionTitle('Appearance', isDark, Icons.palette_outlined),
          const SizedBox(height: 12),
          _buildThemeSelector(context, isDark, primaryColor),
          const SizedBox(height: 24),

          // =================================================================
          // TASK PREFERENCES SECTION
          // =================================================================
          // 
          // Default settings cho task mới:
          //   - Default Priority (dropdown)
          //   - Default Category (dropdown)
          // =================================================================
          _buildSectionTitle('Task Preferences', isDark, Icons.settings_outlined),
          const SizedBox(height: 12),
          _buildTaskDefaultsWidget(isDark, primaryColor),
          const SizedBox(height: 24),

          // =================================================================
          // ABOUT SECTION
          // =================================================================
          // 
          // Thông tin về ứng dụng
          // =================================================================
          _buildSectionTitle('About', isDark, Icons.info_outline),
          const SizedBox(height: 12),
          _buildInfoCard(
            'AI Task Manager',
            'A productivity app built with Flutter.\nSQLite Database + Persistent Session.\nMultiple User isolated data.',
            Icons.task_alt,
            primaryColor,
            isDark,
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // METHOD: _buildSectionTitle
  // =========================================================================
  //
  // Xây dựng section title với icon
  // =========================================================================

  /// Xây dựng section title với icon
  /// 
  /// @param title: Text hiển thị
  /// @param icon: Icon phía trước text
  Widget _buildSectionTitle(String title, bool isDark, IconData icon) {
    return Row(
      children: [
        Icon(
          icon, 
          size: 20, 
          color: AppDesignSystem.getTextColorSecondary(context)
        ),
        const SizedBox(width: AppDesignSystem.sm),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppDesignSystem.getTextColorSecondary(context),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // =========================================================================
  // METHOD: _buildThemeSelector
  // =========================================================================
  //
  // Xây dựng theme mode selector
  //
  // UI:
  //   Container với:
  //     - Header với icon và title "Theme Mode"
  //     - 3 buttons ngang: System, Light, Dark
  //     - Mỗi button có icon và label
  //     - Button được chọn có highlight border và background
  //
  // Theme Options:
  //   - ThemeMode.system: Theo system settings
  //   - ThemeMode.light: Luôn sáng
  //   - ThemeMode.dark: Luôn tối
  // =========================================================================

  /// Xây dựng theme mode selector
  /// 
  /// Hiển thị 3 options ngang:
  ///   - System: Theo cài đặt hệ thống
  ///   - Light: Giao diện sáng
  ///   - Dark: Giao diện tối
  /// 
  /// Selected state:
  ///   - Primary color border (2px)
  ///   - Primary color background (opacity)
  Widget _buildThemeSelector(BuildContext context, bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.lg),
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDesignSystem.sm),
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
                ),
                child: Icon(
                  Icons.brightness_6, 
                  color: primaryColor, 
                  size: 18
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Theme Mode',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppDesignSystem.getTextColorPrimary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDesignSystem.lg),
          
          // Theme options row
          Row(
            children: [
              // System option
              _buildThemeOption(
                context, 
                ThemeMode.system, 
                'System', 
                Icons.settings_suggest_outlined, 
                isDark, 
                primaryColor
              ),
              const SizedBox(width: AppDesignSystem.sm),
              
              // Light option
              _buildThemeOption(
                context, 
                ThemeMode.light, 
                'Light', 
                Icons.light_mode_outlined, 
                isDark, 
                primaryColor
              ),
              const SizedBox(width: AppDesignSystem.sm),
              
              // Dark option
              _buildThemeOption(
                context, 
                ThemeMode.dark, 
                'Dark', 
                Icons.dark_mode_outlined, 
                isDark, 
                primaryColor
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // METHOD: _buildThemeOption
  // =========================================================================
  //
  // Xây dựng một theme option button
  //
  // Props:
  //   - mode: ThemeMode value
  //   - label: Display text
  //   - icon: IconData
  //   - isDark: Current theme
  //   - primaryColor: Primary color
  //
  // State:
  //   - isSelected: mode == widget.themeMode
  //
  // Animation:
  //   - AnimatedContainer với duration 200ms
  //   - Thay đổi border, background khi selected
  // =========================================================================

  /// Xây dựng một theme option button
  /// 
  /// @param mode: ThemeMode value
  /// @param label: Text hiển thị
  /// @param icon: Icon hiển thị
  /// 
  /// Trạng thái:
  ///   - Selected: Primary color border, primary color background (opacity)
  ///   - Unselected: Default border, no background
  /// 
  /// Animation: AnimatedContainer với 200ms duration
  Widget _buildThemeOption(
    BuildContext context, 
    ThemeMode mode, 
    String label, 
    IconData icon, 
    bool isDark, 
    Color primaryColor
  ) {
    // Kiểm tra option này có được chọn không
    final isSelected = widget.themeMode == mode;
    
    // Màu của icon và text
    final color = isSelected 
        ? primaryColor 
        : AppDesignSystem.getTextColorSecondary(context);
    
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        
        // Gọi callback khi tap
        onTap: () => widget.onThemeChanged(mode),
        
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            // Background color khi selected
            color: isSelected 
                ? primaryColor.withValues(alpha: isDark ? 0.2 : 0.1) 
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
            border: Border.all(
              color: isSelected 
                  ? primaryColor 
                  : AppDesignSystem.getInputBorderColor(context),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              // Icon
              Icon(icon, color: color, size: 18),
              const SizedBox(height: 4),
              
              // Label
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // METHOD: _buildTaskDefaultsWidget
  // =========================================================================
  //
  // Xây dựng widget cài đặt task mặc định
  //
  // UI:
  //   Container với 2 rows:
  //     - Default Priority: Row với label + DropdownButton
  //     - Divider
  //     - Default Category: Row với label + DropdownButton
  // =========================================================================

  /// Xây dựng widget cài đặt task mặc định
  /// 
  /// Gồm 2 dropdowns:
  ///   1. Default Priority (Low, Medium, High)
  ///   2. Default Category (Personal, Work, Study, Health, Finance, Shopping)
  Widget _buildTaskDefaultsWidget(bool isDark, Color primaryColor) {
    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.lg),
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Column(
        children: [
          // =================================================================
          // DEFAULT PRIORITY ROW
          // =================================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label
              Row(
                children: [
                  Icon(
                    Icons.priority_high, 
                    size: 18, 
                    color: AppDesignSystem.getTextColorSecondary(context)
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Default Priority',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppDesignSystem.getTextColorPrimary(context),
                    ),
                  ),
                ],
              ),
              
              // Dropdown
              DropdownButton<TaskPriority>(
                value: _defaultPriority,
                dropdownColor: AppDesignSystem.getCardBackground(context),
                underline: const SizedBox(),
                style: TextStyle(
                  color: primaryColor, 
                  fontWeight: FontWeight.w600, 
                  fontSize: 14
                ),
                onChanged: (TaskPriority? value) {
                  if (value != null) _savePriority(value);
                },
                // Tạo menu items từ TaskPriority.values
                items: TaskPriority.values.map((TaskPriority p) {
                  return DropdownMenuItem<TaskPriority>(
                    value: p,
                    child: Text(p.label),
                  );
                }).toList(),
              ),
            ],
          ),
          
          // Divider
          const Divider(height: 20),
          
          // =================================================================
          // DEFAULT CATEGORY ROW
          // =================================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Label
              Row(
                children: [
                  Icon(
                    Icons.category_outlined, 
                    size: 18, 
                    color: AppDesignSystem.getTextColorSecondary(context)
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Default Category',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppDesignSystem.getTextColorPrimary(context),
                    ),
                  ),
                ],
              ),
              
              // Dropdown
              DropdownButton<TaskCategory>(
                value: _defaultCategory,
                dropdownColor: AppDesignSystem.getCardBackground(context),
                underline: const SizedBox(),
                style: TextStyle(
                  color: primaryColor, 
                  fontWeight: FontWeight.w600, 
                  fontSize: 14
                ),
                onChanged: (TaskCategory? value) {
                  if (value != null) _saveCategory(value);
                },
                // Tạo menu items từ TaskCategory.values
                items: TaskCategory.values.map((TaskCategory c) {
                  return DropdownMenuItem<TaskCategory>(
                    value: c,
                    child: Text(c.label),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // METHOD: _buildInfoCard
  // =========================================================================
  //
  // Xây dựng info card hiển thị thông tin ứng dụng
  //
  // UI:
  //   Container với Row:
  //     - Icon container (colored background)
  //     - Expanded column: Title + Subtitle
  // =========================================================================

  /// Xây dựng info card hiển thị thông tin ứng dụng
  /// 
  /// @param title: Tiêu đề app
  /// @param subtitle: Mô tả ngắn về app
  /// @param icon: Icon hiển thị
  /// @param color: Màu của icon
  Widget _buildInfoCard(
    String title, 
    String subtitle, 
    IconData icon, 
    Color color, 
    bool isDark
  ) {
    return Container(
      padding: const EdgeInsets.all(AppDesignSystem.lg),
      decoration: BoxDecoration(
        color: AppDesignSystem.getCardBackground(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
      ),
      child: Row(
        children: [
          // Icon container
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppDesignSystem.radiusSm),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          
          // Title và Subtitle
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorPrimary(context),
                  ),
                ),
                const SizedBox(height: 2),
                
                // Subtitle (multi-line)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppDesignSystem.getTextColorSecondary(context),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
