import 'package:flutter/material.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// =============================================================================
/// ENUM: AppButtonStyle - Các kiểu hiển thị của nút bấm
/// =============================================================================
/// Định nghĩa 3 kiểu button chính trong ứng dụng:
///
/// - **primary**: Nút chính, nổi bật nhất
///   - Nền màu primary (teal)
///   - Chữ màu trắng/đen tùy theme
///   - Dùng cho hành động quan trọng nhất
///
/// - **secondary**: Nút phụ, ít nổi bật hơn
///   - Nền nhạt màu primary
///   - Viền màu primary
///   - Chữ màu primary
///   - Dùng cho hành động phụ trợ
///
/// - **ghost**: Nút dạng text, không nền
///   - Không có nền, không có viền
///   - Chữ màu xám
///   - Dùng cho hành động ít quan trọng hoặc trong danh sách
/// =============================================================================
enum AppButtonStyle { primary, secondary, ghost }

/// =============================================================================
/// APPBUTTON - Widget nút bấm tiêu chuẩn
/// =============================================================================
/// Widget nút bấm được style theo design system của ứng dụng.
/// Hỗ trợ:
/// - 3 kiểu hiển thị (primary, secondary, ghost)
/// - Trạng thái loading với CircularProgressIndicator
/// - Icon tùy chọn phía trước text
/// - Width tùy chỉnh
///
/// Props:
/// - [onPressed]: Callback khi nhấn nút. Null = disabled.
/// - [text]: Text hiển thị trên nút.
/// - [icon]: Icon (tùy chọn) hiển thị trước text.
/// - [isLoading]: Trạng thái loading, disable nút và hiện spinner.
/// - [style]: Kiểu button (primary/secondary/ghost).
/// - [width]: Chiều rộng cố định (tùy chọn).
/// =============================================================================
class AppButton extends StatelessWidget {
  /// Callback khi nhấn nút.
  /// Nếu null, nút sẽ ở trạng thái disabled (mờ, không nhấn được).
  final VoidCallback? onPressed;

  /// Text hiển thị trên nút.
  final String text;

  /// Icon hiển thị phía trước text (tùy chọn).
  /// Nếu [isLoading] = true, icon sẽ bị ẩn và thay bằng CircularProgressIndicator.
  final Widget? icon;

  /// Trạng thái đang xử lý (loading).
  /// Khi true:
  /// - Nút bị disabled
  /// - Hiển thị CircularProgressIndicator thay cho icon
  /// - Text vẫn hiển thị
  final bool isLoading;

  /// Kiểu hiển thị của button.
  /// Xem [AppButtonStyle] để biết chi tiết:
  /// - primary: Nút chính, nổi bật
  /// - secondary: Nút phụ, có viền
  /// - ghost: Nút text, không nền
  final AppButtonStyle style;

  /// Chiều rộng cố định của button (tùy chọn).
  /// Nếu null, button sẽ co giãn theo nội dung.
  final double? width;

  const AppButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.icon,
    this.isLoading = false,
    this.style = AppButtonStyle.primary,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    // =========================================================================
    // XÁC ĐỊNH MÀU SẮC THEO KIỂU BUTTON
    // =========================================================================
    // Màu nền (background)
    Color bg;
    // Màu chữ/icon (foreground)
    Color fg;
    // Viền (chỉ dùng cho secondary)
    BorderSide border = BorderSide.none;

    switch (style) {
      case AppButtonStyle.primary:
        // Nút chính: nền màu primary, chữ trắng/đen tùy theme
        bg = primaryColor;
        fg = isDark ? const Color(0xFF0F172A) : Colors.white;
        break;
      case AppButtonStyle.secondary:
        // Nút phụ: nền nhạt, viền primary
        bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF0FDF9);
        fg = primaryColor;
        border = BorderSide(color: isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1));
        break;
      case AppButtonStyle.ghost:
        // Nút ghost: trong suốt, chữ xám
        bg = Colors.transparent;
        fg = isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
        break;
    }

    // =========================================================================
    // NỘI DUNG BUTTON
    // =========================================================================
    // Nội dung button bao gồm: icon/spinner + text
    // - Nếu isLoading: hiện CircularProgressIndicator
    // - Nếu có icon và không loading: hiện icon
    // - Luôn hiện text
    final buttonContent = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Spinner (khi loading) hoặc Icon (khi có và không loading)
        if (isLoading) ...[
          // CircularProgressIndicator thu nhỏ
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: AppDesignSystem.sm),
        ] else if (icon != null) ...[
          // Icon (nếu có)
          icon!,
          const SizedBox(width: AppDesignSystem.sm),
        ],
        // Text - luôn hiển thị
        Flexible(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: fg,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );

    // =========================================================================
    // STYLE CHO ELEVATEDBUTTON
    // =========================================================================
    // Dùng cho primary và secondary
    final widgetStyle = ElevatedButton.styleFrom(
      backgroundColor: bg,
      foregroundColor: fg,
      elevation: 0,              // Không có shadow
      shadowColor: Colors.transparent,
      side: border,             // Viền (chỉ secondary)
      // Padding: giãn cách 2 bên ngang nhiều hơn trên dưới
      padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.lg, vertical: AppDesignSystem.md),
      // Bo góc tròn
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
      ),
    );

    // =========================================================================
    // CHỌN LOẠI BUTTON
    // =========================================================================
    // Ghost dùng TextButton, các kiểu khác dùng ElevatedButton
    final childWidget = style == AppButtonStyle.ghost
        ? TextButton(
            // TextButton: không nền, chỉ có text và icon
            onPressed: isLoading ? null : onPressed,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppDesignSystem.lg, vertical: AppDesignSystem.md),
              foregroundColor: fg,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
              ),
            ),
            child: buttonContent,
          )
        : ElevatedButton(
            // ElevatedButton: có nền, có thể có viền
            onPressed: isLoading ? null : onPressed,
            style: widgetStyle,
            child: buttonContent,
          );

    // =========================================================================
    // BỌC TRONG SIZEDBOX NẾU CÓ WIDTH CỐ ĐỊNH
    // =========================================================================
    // Nếu có width, bọc button trong SizedBox để giới hạn chiều rộng
    return width != null
        ? SizedBox(width: width, child: childWidget)
        : childWidget;
  }
}
