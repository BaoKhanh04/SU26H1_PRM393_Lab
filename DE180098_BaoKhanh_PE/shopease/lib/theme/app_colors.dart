// ============================================================
// File: app_colors.dart
// Mô tả: Centralized color palette cho toàn bộ ứng dụng.
// Style: E-commerce pro (Shopee/Tiki) - tông cam-đỏ làm chủ đạo.
//
// Toàn bộ UI nên dùng màu từ file này để đảm bảo nhất quán.
// ============================================================

import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary palette (cam Shopee).
  static const Color primary = Color(0xFFEE4D2D);
  static const Color primaryDark = Color(0xFFD73211);
  static const Color primaryLight = Color(0xFFFF7A5A);

  // Background variants.
  static const Color secondary = Color(0xFFFBE9E5);
  static const Color background = Color(0xFFF5F5F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFFAFAFA);

  // Accent / semantic colors.
  static const Color accent = Color(0xFFFFC107);
  static const Color success = Color(0xFF26A65B);
  static const Color danger = Color(0xFFE74C3C);
  static const Color warning = Color(0xFFFFA000);
  static const Color info = Color(0xFF2196F3);

  // Text colors.
  static const Color textPrimary = Color(0xFF222222);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textHint = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Borders & dividers.
  static const Color divider = Color(0xFFEEEEEE);
  static const Color border = Color(0xFFE0E0E0);

  // Overlay (dùng cho shimmer/loading).
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);

  // Gradient combos.
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primary, primaryDark],
  );
}