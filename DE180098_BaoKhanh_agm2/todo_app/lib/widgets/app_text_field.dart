import 'package:flutter/material.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// =============================================================================
/// APPTEXTFIELD - TextField được style theo design system
/// =============================================================================
/// Widget TextFormField được style theo design system của ứng dụng.
/// Hỗ trợ đầy đủ các tính năng của TextFormField:
/// - Controller để quản lý text
/// - Validator cho form validation
/// - Prefix/Suffix icons
/// - Keyboard type
/// - Read-only mode
/// - OnChanged callback
///
/// Props:
/// - [controller]: Controller quản lý text (bắt buộc)
/// - [hintText]: Placeholder text hiển thị khi trống
/// - [labelText]: Label hiển thị phía trên field
/// - [obscureText]: Ẩn text (cho password)
/// - [prefixIcon]: Icon phía trước input
/// - [suffixIcon]: Icon phía sau input
/// - [keyboardType]: Loại keyboard (text, number, email, v.v.)
/// - [validator]: Hàm validate giá trị
/// - [onChanged]: Callback khi giá trị thay đổi
/// - [maxLines]: Số dòng tối đa (mặc định 1)
/// - [readOnly]: Chế độ chỉ đọc
/// - [onTap]: Callback khi tap vào field
/// =============================================================================
class AppTextField extends StatelessWidget {
  /// Controller quản lý nội dung text.
  /// Bắt buộc phải có để đọc/ghi giá trị.
  final TextEditingController controller;

  /// Hint text (placeholder) hiển thị khi field trống.
  /// Giúp user biết cần nhập gì.
  final String hintText;

  /// Label text hiển thị phía trên field.
  /// Null nếu không cần label.
  final String? labelText;

  /// Ẩn text nhập vào (dùng cho password).
  /// Mặc định false.
  final bool obscureText;

  /// Icon hiển thị phía trước input field.
  /// Thường dùng để biểu thị loại input (VD: email icon).
  final Widget? prefixIcon;

  /// Icon hiển thị phía sau input field.
  /// Thường dùng cho nút clear hoặc toggle password.
  final Widget? suffixIcon;

  /// Loại keyboard hiển thị.
  /// VD: TextInputType.number, TextInputType.emailAddress
  final TextInputType keyboardType;

  /// Hàm validate giá trị.
  /// Nhận vào string và trả về error message hoặc null nếu hợp lệ.
  /// VD:
  /// ```dart
  /// validator: (value) {
  ///   if (value == null || value.isEmpty) {
  ///     return 'Vui lòng nhập tên';
  ///   }
  ///   return null;
  /// }
  /// ```
  final String? Function(String?)? validator;

  /// Callback được gọi khi giá trị thay đổi.
  /// Nhận vào string mới.
  final void Function(String)? onChanged;

  /// Số dòng tối đa hiển thị.
  /// Mặc định 1 (single line).
  /// > 1 cho phép multi-line input.
  final int maxLines;

  /// Chế độ chỉ đọc (read-only).
  /// Khi true, user không thể nhập text.
  final bool readOnly;

  /// Callback khi tap vào field.
  /// Dùng kết hợp với readOnly để mở picker dialog.
  final VoidCallback? onTap;

  const AppTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    // =========================================================================
    // TEXTFORMFIELD VỚI DECORATION THEO DESIGN SYSTEM
    // =========================================================================
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: onChanged,
      maxLines: maxLines,
      readOnly: readOnly,
      onTap: onTap,
      // Style cho text nhập vào
      style: TextStyle(
        fontSize: 14,
        color: AppDesignSystem.getTextColorPrimary(context),
      ),
      // Decoration để style input field
      decoration: InputDecoration(
        // Label phía trên
        labelText: labelText,
        labelStyle: TextStyle(
          color: AppDesignSystem.getTextColorSecondary(context),
          fontSize: 13,
        ),
        // Placeholder
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppDesignSystem.getTextColorSecondary(context),
          fontSize: 14,
        ),
        // Icons
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        // Nền field
        filled: true,
        fillColor: AppDesignSystem.getInputFillColor(context),
        // Padding bên trong
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDesignSystem.lg,
          vertical: AppDesignSystem.md,
        ),
        // Border styles
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          borderSide: BorderSide(color: AppDesignSystem.getInputBorderColor(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          borderSide: BorderSide(color: AppDesignSystem.getInputBorderColor(context)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          borderSide: BorderSide(color: primaryColor, width: 1.5),  // Border đậm khi focus
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 1.5),
        ),
      ),
    );
  }
}
