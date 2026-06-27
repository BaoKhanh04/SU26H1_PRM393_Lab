// =============================================================================
// PROFILE SCREEN - MÀN HÌNH HỒ SƠ NGƯỜI DÙNG
// =============================================================================
// 
// Mô tả:
//   ProfileScreen là màn hình hiển thị và chỉnh sửa thông tin cá nhân của user,
//   bao gồm username, email, avatar và mật khẩu.
//
// Các tính năng chính:
//   1. Hiển thị thông tin profile (username, email, avatar)
//   2. Avatar selector - Chọn avatar từ danh sách có sẵn
//   3. Change password - Đổi mật khẩu với xác thực mật khẩu cũ
//   4. Read-only fields cho username và email (không cho phép sửa trực tiếp)
//
// Cấu trúc UI:
//   1. Profile Card - Avatar, username, email
//   2. Account Details Section - Read-only username và email
//   3. Change Password Section - Form đổi mật khẩu
//
// Props:
//   - onMenuPressed: Callback để mở menu (drawer)
//   - onProfileUpdated: Callback khi profile được cập nhật (để parent rebuild)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:todo_app/models/user_model.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/core/theme/app_design_system.dart';
import 'package:todo_app/widgets/app_button.dart';
import 'package:todo_app/widgets/app_card.dart';
import 'package:todo_app/widgets/app_text_field.dart';

// =============================================================================
// CLASS: ProfileScreen
// =============================================================================
//
// Widget Stateful vì:
//   - Quản lý form state cho change password
//   - Quản lý current user data
//   - Quản lý loading state khi đổi password
//
// Data flow:
//   - User data được lấy từ AuthService.currentUser
//   - Khi profile update, gọi AuthService methods và callback
// =============================================================================

/// ProfileScreen - Màn hình hồ sơ người dùng
/// 
/// Hiển thị và cho phép chỉnh sửa:
///   - Avatar (chọn từ 6 options)
///   - Username (read-only)
///   - Email (read-only)
///   - Password (đổi với xác thực)
class ProfileScreen extends StatefulWidget {
  /// Callback để mở menu (drawer)
  final VoidCallback? onMenuPressed;
  
  /// Callback khi profile được cập nhật
  /// 
  /// Được gọi sau khi:
  ///   - Avatar được thay đổi thành công
  ///   - Password được đổi thành công
  /// 
  /// Parent (HomeScreen) sẽ rebuild để hiển thị thông tin mới
  final VoidCallback onProfileUpdated;

  /// Constructor
  const ProfileScreen({
    super.key,
    this.onMenuPressed,
    required this.onProfileUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

// =============================================================================
// STATE CLASS: _ProfileScreenState
// =============================================================================
//
// Quản lý:
//   - _formKey: GlobalKey cho password change form
//   - _currentPasswordController: Controller cho current password field
//   - _newPasswordController: Controller cho new password field
//   - _confirmPasswordController: Controller cho confirm password field
//   - _currentUser: UserModel của user hiện tại
//   - _isLoading: Loading state khi đang đổi password
// =============================================================================

class _ProfileScreenState extends State<ProfileScreen> {
  // =========================================================================
  // FORM STATE
  // =========================================================================

  /// GlobalKey cho password change form
  final _formKey = GlobalKey<FormState>();
  
  /// Controller cho current password field
  final _currentPasswordController = TextEditingController();
  
  /// Controller cho new password field
  final _newPasswordController = TextEditingController();
  
  /// Controller cho confirm password field
  final _confirmPasswordController = TextEditingController();
  
  /// User hiện tại - được lấy từ AuthService.currentUser
  UserModel? _currentUser;
  
  /// Loading state khi đang xử lý đổi password
  bool _isLoading = false;

  // =========================================================================
  // LIFECYCLE: initState
  // =========================================================================
  //
  // Khởi tạo user data khi widget được mount
  //
  // AuthService.currentUser:
  //   - Static property lưu trữ user đang đăng nhập
  //   - Được set khi user đăng nhập thành công
  // =========================================================================

  @override
  void initState() {
    super.initState();
    // Lấy current user từ AuthService
    _currentUser = AuthService.currentUser;
  }

  // =========================================================================
  // LIFECYCLE: dispose
  // =========================================================================
  //
  // Giải phóng controllers khi widget dispose
  // =========================================================================

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // =========================================================================
  // METHOD: _getAvatarData
  // =========================================================================
  //
  // Lấy thông tin avatar dựa trên avatar ID
  //
  // Avatar mapping:
  //   avatar_1: Blue (0xFF6366F1), school icon
  //   avatar_2: Teal (0xFF0D9488), work icon
  //   avatar_3: Pink (0xFFEC4899), favorite icon
  //   avatar_4: Yellow (0xFFFFC857), coffee icon
  //   avatar_5: Green (0xFF2DC653), code icon
  //   avatar_6: Red (0xFFFF6B6B), flight icon
  // =========================================================================

  /// Lấy thông tin avatar (color và icon) dựa trên avatar ID
  /// 
  /// @param avatarId: Avatar ID (avatar_1 đến avatar_6)
  /// @return Map với 'color' và 'icon'
  /// 
  /// Mỗi avatar có:
  ///   - Color: Màu nền của avatar circle
  ///   - Icon: Icon hiển thị bên trong
  Map<String, dynamic> _getAvatarData(String? avatarId) {
    switch (avatarId) {
      case 'avatar_2':
        return {'color': const Color(0xFF0D9488), 'icon': Icons.work_outline};
      case 'avatar_3':
        return {'color': const Color(0xFFEC4899), 'icon': Icons.favorite_outline};
      case 'avatar_4':
        return {'color': const Color(0xFFFFC857), 'icon': Icons.coffee_outlined};
      case 'avatar_5':
        return {'color': const Color(0xFF2DC653), 'icon': Icons.code};
      case 'avatar_6':
        return {'color': const Color(0xFFFF6B6B), 'icon': Icons.flight_takeoff};
      case 'avatar_1':
      default:
        return {'color': const Color(0xFF6366F1), 'icon': Icons.school_outlined};
    }
  }

  // =========================================================================
  // METHOD: _showAvatarSelector
  // =========================================================================
  //
  // Hiển thị bottom sheet để chọn avatar
  //
  // Bottom sheet chứa:
  //   - Header với title "Choose Avatar"
  //   - GridView với 6 avatar options (3 columns)
  //   - Mỗi avatar là một CircleAvatar với color và icon
  //
  // Khi tap vào avatar:
  //   1. Đóng bottom sheet
  //   2. Gọi AuthService.updateAvatar()
  //   3. Cập nhật _currentUser
  //   4. Gọi onProfileUpdated callback
  //   5. Hiển thị success SnackBar
  // =========================================================================

  /// Hiển thị bottom sheet để chọn avatar
  /// 
  /// Cấu trúc:
  ///   - Header với title "Choose Avatar"
  ///   - GridView với 6 avatar options (3 columns x 2 rows)
  ///   - Mỗi avatar: CircleAvatar với color và icon
  ///   - Avatar hiện tại được highlight với border
  void _showAvatarSelector(BuildContext context, bool isDark) {
    // Danh sách avatar IDs
    final avatarIds = ['avatar_1', 'avatar_2', 'avatar_3', 'avatar_4', 'avatar_5', 'avatar_6'];
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      
      // Builder để tạo sheet content
      builder: (sheetCtx) => Container(
        decoration: BoxDecoration(
          color: AppDesignSystem.getCardBackground(context),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          border: Border.all(color: AppDesignSystem.getCardBorderColor(context)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // =================================================================
            // HANDLE BAR
            // =================================================================
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppDesignSystem.getInputBorderColor(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            
            // =================================================================
            // TITLE
            // =================================================================
            Text(
              'Choose Avatar',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppDesignSystem.getTextColorPrimary(context),
              ),
            ),
            const SizedBox(height: 20),
            
            // =================================================================
            // AVATAR GRID
            // =================================================================
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1,
              ),
              itemCount: avatarIds.length,
              itemBuilder: (context, index) {
                final avatarId = avatarIds[index];
                final avatarData = _getAvatarData(avatarId);
                // Kiểm tra avatar này có phải là avatar hiện tại không
                final isSelected = _currentUser?.avatar == avatarId;

                return InkWell(
                  onTap: () async {
                    // Đóng bottom sheet
                    Navigator.pop(sheetCtx);
                    
                    // Gọi AuthService để cập nhật avatar
                    await AuthService.updateAvatar(avatarId);
                    
                    // Kiểm tra context còn mounted không
                    if (!context.mounted) return;
                    
                    // Cập nhật local state
                    setState(() {
                      _currentUser = AuthService.currentUser;
                    });
                    
                    // Notify parent
                    widget.onProfileUpdated();
                    
                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Avatar updated successfully!'),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd)
                        ),
                        backgroundColor: const Color(0xFF2DC653),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                  child: Container(
                    decoration: BoxDecoration(
                      // Highlight avatar được chọn
                      color: isSelected 
                          ? avatarData['color'].withValues(alpha: 0.15) 
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
                      border: Border.all(
                        color: isSelected 
                            ? avatarData['color'] 
                            : AppDesignSystem.getInputBorderColor(context),
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: avatarData['color'],
                        child: Icon(
                          avatarData['icon'], 
                          color: Colors.white, 
                          size: 22
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // METHOD: _changePassword
  // =========================================================================
  //
  // Xử lý đổi mật khẩu
  //
  // Flow:
  //   1. Validate form (current password, new password, confirm password)
  //   2. Set loading state
  //   3. Gọi AuthService.changePassword()
  //   4. Xử lý kết quả:
  //      - Thành công: Clear form, show success message
  //      - Thất bại: Show error message
  //   5. Reset loading state
  //
  // Validation rules:
  //   - Current password: không được trống
  //   - New password: ít nhất 6 ký tự
  //   - Confirm password: phải khớp với new password
  // =========================================================================

  /// Xử lý đổi mật khẩu
  /// 
  /// Quy trình:
  ///   1. Validate form với các rules:
  ///      - Current password không được trống
  ///      - New password ít nhất 6 ký tự
  ///      - Confirm password phải khớp new password
  ///   2. Gọi AuthService.changePassword()
  ///   3. Xử lý kết quả:
  ///      - Success: Clear form, show green SnackBar
  ///      - Failure: Show red SnackBar với error message
  void _changePassword() async {
    // Validate form
    if (!_formKey.currentState!.validate()) return;

    // Bắt đầu loading
    setState(() => _isLoading = true);
    
    // Gọi AuthService.changePassword
    // AuthService sẽ:
    //   1. Verify current password
    //   2. Update password trong database
    //   3. Trả về Result với success/error
    final result = await AuthService.changePassword(
      _currentPasswordController.text,
      _newPasswordController.text,
    );
    
    if (!mounted) return;
    
    // Reset loading
    setState(() => _isLoading = false);

    if (result.success) {
      // =================================================================
      // SUCCESS
      // =================================================================
      // 
      // Clear form và hiển thị success message
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Password changed successfully!'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFF2DC653),
        ),
      );
    } else {
      // =================================================================
      // FAILURE
      // =================================================================
      // 
      // Hiển thị error message từ AuthService
      // VD: "Current password is incorrect"
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Failed to change password'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: const Color(0xFFFF6B6B),
        ),
      );
    }
  }

  // =========================================================================
  // BUILD METHOD
  // =========================================================================
  //
  // Cấu trúc UI:
  //   1. Scaffold với transparent background
  //   2. AppBar đơn giản với title "Profile"
  //   3. SafeArea -> SingleChildScrollView
  //   4. Column với:
  //      - Profile Card (Avatar + Username + Email)
  //      - Account Details Section (read-only fields)
  //      - Change Password Section (form)
  // =========================================================================

  @override
  Widget build(BuildContext context) {
    // Theme detection
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final avatarData = _getAvatarData(_currentUser?.avatar);

    return Scaffold(
      backgroundColor: Colors.transparent,
      
      // =====================================================================
      // APP BAR
      // =====================================================================
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        
        // Leading: Menu icon nếu có callback
        leading: widget.onMenuPressed != null
            ? IconButton(
                icon: const Icon(Icons.menu),
                onPressed: widget.onMenuPressed,
              )
            : Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(Icons.person_outline, size: 22, color: primaryColor),
              ),
        
        title: Text(
          'Profile',
          style: AppDesignSystem.headingLarge(context),
        ),
      ),
      
      // =====================================================================
      // BODY
      // =====================================================================
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDesignSystem.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_currentUser != null) ...[
                // =================================================================
                // PROFILE CARD
                // =================================================================
                // 
                // Hiển thị:
                //   - Avatar với nút edit (mở avatar selector)
                //   - Username
                //   - Email
                // =================================================================
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Avatar với edit button
                      Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          // Avatar circle
                          CircleAvatar(
                            radius: 46,
                            backgroundColor: avatarData['color'],
                            child: Icon(
                              avatarData['icon'], 
                              color: Colors.white, 
                              size: 44
                            ),
                          ),
                          
                          // Edit button
                          InkWell(
                            onTap: () => _showAvatarSelector(context, isDark),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: Color(0xFF6366F1),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.edit, 
                                color: Colors.white, 
                                size: 16
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDesignSystem.lg),
                      
                      // Username
                      Text(
                        _currentUser!.username,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppDesignSystem.getTextColorPrimary(context),
                        ),
                      ),
                      const SizedBox(height: AppDesignSystem.xs),
                      
                      // Email
                      Text(
                        _currentUser!.email,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppDesignSystem.getTextColorSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xl),

                // =================================================================
                // ACCOUNT DETAILS SECTION
                // =================================================================
                // 
                // Hiển thị username và email dưới dạng read-only fields
                // Có icon lock để indicate là không thể sửa trực tiếp
                _buildSectionTitle('Account Details', isDark, Icons.info_outline),
                const SizedBox(height: AppDesignSystem.md),
                AppCard(
                  padding: const EdgeInsets.all(AppDesignSystem.lg),
                  child: Column(
                    children: [
                      // Username field (read-only)
                      _buildReadOnlyField(
                        'Username',
                        _currentUser!.username,
                        Icons.person,
                        isDark,
                      ),
                      const SizedBox(height: AppDesignSystem.md),
                      
                      // Email field (read-only)
                      _buildReadOnlyField(
                        'Email Address',
                        _currentUser!.email,
                        Icons.email,
                        isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDesignSystem.xl),

                // =================================================================
                // CHANGE PASSWORD SECTION
                // =================================================================
                // 
                // Form đổi mật khẩu với:
                //   - Current password field
                //   - New password field
                //   - Confirm password field
                //   - Update button
                _buildSectionTitle('Change Password', isDark, Icons.lock_outline),
                const SizedBox(height: AppDesignSystem.md),
                AppCard(
                  padding: const EdgeInsets.all(AppDesignSystem.lg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Current password field
                        AppTextField(
                          controller: _currentPasswordController,
                          obscureText: true,
                          hintText: 'Current Password',
                          labelText: 'Current Password',
                          prefixIcon: Icon(
                            Icons.lock_open, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 18
                          ),
                          validator: (v) => v == null || v.isEmpty 
                              ? 'Please enter current password' 
                              : null,
                        ),
                        const SizedBox(height: AppDesignSystem.md),
                        
                        // New password field
                        AppTextField(
                          controller: _newPasswordController,
                          obscureText: true,
                          hintText: 'New Password',
                          labelText: 'New Password',
                          prefixIcon: Icon(
                            Icons.vpn_key_outlined, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 18
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Please enter new password';
                            if (v.length < 6) return 'Password must be at least 6 characters';
                            return null;
                          },
                        ),
                        const SizedBox(height: AppDesignSystem.md),
                        
                        // Confirm password field
                        AppTextField(
                          controller: _confirmPasswordController,
                          obscureText: true,
                          hintText: 'Confirm New Password',
                          labelText: 'Confirm New Password',
                          prefixIcon: Icon(
                            Icons.vpn_key, 
                            color: AppDesignSystem.getTextColorSecondary(context), 
                            size: 18
                          ),
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Please confirm your new password';
                            if (v != _newPasswordController.text) return 'Passwords do not match';
                            return null;
                          },
                        ),
                        const SizedBox(height: AppDesignSystem.xl),
                        
                        // Update button
                        AppButton(
                          onPressed: _isLoading ? null : _changePassword,
                          text: 'Update Password',
                          isLoading: _isLoading,
                          style: AppButtonStyle.primary,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================================
  // METHOD: _buildSectionTitle
  // =========================================================================
  //
  // Xây dựng section title với icon
  //
  // Ví dụ:
  //   [icon] Account Details
  //   [icon] Change Password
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
  // METHOD: _buildReadOnlyField
  // =========================================================================
  //
  // Xây dựng read-only field để hiển thị thông tin
  //
  // Cấu trúc:
  //   [icon] [label]
  //           [value] [lock icon]
  // =========================================================================

  /// Xây dựng read-only field hiển thị thông tin
  /// 
  /// @param label: Label (VD: "Username", "Email Address")
  /// @param value: Giá trị hiển thị
  /// @param icon: Icon bên trái
  /// @param isDark: Dark mode flag
  /// 
  /// Thiết kế:
  ///   - Container với background color
  ///   - Icon bên trái
  ///   - Label nhỏ phía trên value
  ///   - Lock icon bên phải để indicate read-only
  Widget _buildReadOnlyField(String label, String value, IconData icon, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppDesignSystem.getInputFillColor(context),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(
          color: AppDesignSystem.getInputBorderColor(context),
        ),
      ),
      child: Row(
        children: [
          // Icon
          Icon(
            icon, 
            size: 18, 
            color: AppDesignSystem.getTextColorSecondary(context)
          ),
          const SizedBox(width: 12),
          
          // Label và Value
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Label (small text)
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
                // Value (larger text)
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppDesignSystem.getTextColorPrimary(context),
                  ),
                ),
              ],
            ),
          ),
          
          // Lock icon indicate read-only
          Icon(
            Icons.lock_outline, 
            size: 16, 
            color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1)
          ),
        ],
      ),
    );
  }
}
