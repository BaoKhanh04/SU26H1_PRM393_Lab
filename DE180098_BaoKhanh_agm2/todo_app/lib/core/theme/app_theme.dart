/// app_theme.dart — Định nghĩa Material ThemeData cho toàn bộ ứng dụng.
///
/// Cung cấp 2 theme hoàn chỉnh: light và dark.
/// Được sử dụng trong MyApp.material ở main.dart.
///
/// Bảng màu chính (seed color): Teal (#0D9488) / Mint
/// Font mặc định: hệ thống (Roboto trên Android).
///
/// Các thành phần được custom:
/// - Scaffold background: xanh mint nhạt
/// - AppBar: trong suốt (elevation: 0)
/// - Card: bo góc 14px, viền mỏng
/// - Input: bo góc 12px, nền trắng/dark
/// - NavigationBar: không viền, indicator màu teal
/// - FAB: hình tròn, màu teal (light) / mint (dark)
import 'package:flutter/material.dart';

/// Lớp chứa định nghĩa theme tĩnh.
///
/// Sử dụng factory pattern — không tạo instance,
/// chỉ truy cập qua `AppTheme.lightTheme` / `AppTheme.darkTheme`.
class AppTheme {
  AppTheme._();

  // ── Màu ưu tiên ──────────────────────────────────────────

  /// Màu ưu tiên dùng làm seed cho ColorScheme.
  /// Light mode: Teal đậm (#0D9488)
  static const Color _seedColor = Color(0xFF0D9488);
  /// Dark mode: Mint sáng (#5EEAD4)
  static const Color _seedColorDark = Color(0xFF5EEAD4);

  // ── Màu priority (dùng ở nhiều nơi) ──────────────────

  static const Color priorityHigh = Color(0xFFFF6B6B);   // Đỏ — ưu tiên cao
  static const Color priorityMedium = Color(0xFFFFC857); // Vàng cam — trung bình
  static const Color priorityLow = Color(0xFF2DC653);   // Xanh lá — thấp

  // ── Light Theme ─────────────────────────────────────────

  /// Theme sáng cho toàn app.
  /// Background: xanh mint nhạt (#F0FDF9)
  /// Primary: teal (#0D9488)
  /// Text: đen đậm (#0F172A)
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: const Color(0xFFF0FDF9),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFFCCFBF1)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _seedColor,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0F2FE)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE0F2FE)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _seedColor, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      indicatorColor: _seedColor.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _seedColor);
        }
        return const TextStyle(fontSize: 11, color: Color(0xFF94A3B8));
      }),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );

  // ── Dark Theme ──────────────────────────────────────────

  /// Theme tối cho toàn app.
  /// Background: xanh navy đậm (#0F172A)
  /// Primary: mint sáng (#5EEAD4)
  /// Text: trắng
  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: const Color(0xFF0F172A),
    appBarTheme: const AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xFF1E3A3A)),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _seedColorDark,
      foregroundColor: const Color(0xFF0F172A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF1E293B),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF334155)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _seedColorDark, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      elevation: 0,
      indicatorColor: _seedColorDark.withValues(alpha: 0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: _seedColorDark);
        }
        return const TextStyle(fontSize: 11, color: Color(0xFF64748B));
      }),
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
