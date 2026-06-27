/// app_design_system.dart — Design tokens và helper methods dùng chung.
///
/// Chứa các hằng số spacing, radius, màu sắc, typography
/// giúp UI nhất quán trên toàn app.
///
/// Ví dụ sử dụng:
/// ```dart
/// Container(
///   padding: const EdgeInsets.all(AppDesignSystem.lg),
///   decoration: BoxDecoration(
///     color: AppDesignSystem.getCardBackground(context),
///     borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
///   ),
/// )
/// ```
import 'package:flutter/material.dart';

/// Lớp chứa design tokens tĩnh.
///
/// Tất cả giá trị được định nghĩa ở đây thay vì hard-code trong UI code,
/// giúp thay đổi design system ở một nơi duy nhất.
class AppDesignSystem {
  AppDesignSystem._();

  // ── Spacing Scale (tương tự Tailwind spacing) ────────────────

  /// 4px
  static const double xs = 4.0;
  /// 8px
  static const double sm = 8.0;
  /// 12px
  static const double md = 12.0;
  /// 16px
  static const double lg = 16.0;
  /// 24px
  static const double xl = 24.0;
  /// 32px
  static const double xxl = 32.0;

  // ── Border Radius Scale ───────────────────────────────────

  /// 8px — badge, chip nhỏ
  static const double radiusSm = 8.0;
  /// 12px — input, button, card nhỏ
  static const double radiusMd = 12.0;
  /// 16px — card, dialog
  static const double radiusLg = 16.0;
  /// 24px — modal lớn
  static const double radiusXl = 24.0;

  // ── Màu nền theo theme ───────────────────────────────────

  /// Trả về màu nền card theo theme hiện tại.
  /// Light: trắng | Dark: #1E293B
  static Color getCardBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF1E293B) : Colors.white;
  }

  /// Trả về màu viền card theo theme.
  /// Light: mint nhạt | Dark: xanh đậm
  static Color getCardBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF1E3A3A) : const Color(0xFFCCFBF1);
  }

  /// Trả về màu nền scaffold theo theme.
  /// Light: mint rất nhạt | Dark: navy đậm
  static Color getScaffoldBackground(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF0F172A) : const Color(0xFFF0FDF9);
  }

  // ── Màu text theo theme ──────────────────────────────────

  /// Màu text chính.
  /// Light: đen đậm | Dark: trắng
  static Color getTextColorPrimary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white : const Color(0xFF0F172A);
  }

  /// Màu text phụ / mờ hơn.
  /// Light: xám | Dark: xám nhạt
  static Color getTextColorSecondary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
  }

  // ── Màu input theo theme ────────────────────────────────

  /// Viền input field.
  /// Light: xám nhạt | Dark: xám đậm
  static Color getInputBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
  }

  /// Nền input field.
  /// Light: trắng nhạt | Dark: navy nhạt
  static Color getInputFillColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
  }

  // ── Typography helpers ──────────────────────────────────

  /// Heading lớn — dùng cho title của screen.
  static TextStyle headingLarge(BuildContext context) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: getTextColorPrimary(context),
    letterSpacing: -0.5,
  );

  /// Heading trung — dùng cho section headers.
  static TextStyle headingMedium(BuildContext context) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.bold,
    color: getTextColorPrimary(context),
  );

  /// Body text chính.
  static TextStyle bodyMedium(BuildContext context) => TextStyle(
    fontSize: 14,
    color: getTextColorPrimary(context),
  );

  /// Body text phụ / mô tả.
  static TextStyle bodySecondary(BuildContext context) => TextStyle(
    fontSize: 13,
    color: getTextColorSecondary(context),
  );

  /// Caption / ghi chú nhỏ.
  static TextStyle caption(BuildContext context) => TextStyle(
    fontSize: 11,
    color: getTextColorSecondary(context),
  );

  // ── UI decoration helpers ────────────────────────────────

  /// Trả về BoxDecoration chuẩn cho card.
  /// Tự động dùng màu theme, bo góc, viền, shadow.
  static BoxDecoration cardDecoration(BuildContext context, {bool isSelected = false}) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return BoxDecoration(
      color: getCardBackground(context),
      borderRadius: BorderRadius.circular(radiusLg),
      border: Border.all(
        color: isSelected ? primaryColor : getCardBorderColor(context),
        width: isSelected ? 2.0 : 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 4),
        )
      ],
    );
  }
}
