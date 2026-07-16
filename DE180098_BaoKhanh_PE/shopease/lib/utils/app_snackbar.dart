// ============================================================
// File: app_snackbar.dart
// Mô tả: Helper hiển thị SnackBar đồng bộ trên toàn ứng dụng.
//
// Thay vì mỗi màn hình tự tạo SnackBar với style riêng, dùng
// helper này để đảm bảo:
//   - Cùng borderRadius 12, padding 16/20.
//   - Behavior floating.
//   - Màu success (xanh) / error (đỏ) nhất quán.
//   - Margin auto để không che BottomNavigationBar.
// ============================================================

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppSnackBar {
  AppSnackBar._();

  /// show: hiển thị SnackBar với style e-commerce pro.
  ///
  /// [context]: BuildContext.
  /// [message]: nội dung thông báo.
  /// [isError]: true = đỏ (lỗi), false = xanh (thành công).
  /// [duration]: thời gian hiển thị (mặc định 2s).
  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 2),
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        duration: duration,
        elevation: 4,
      ),
    );
  }

  /// success: shortcut cho thông báo thành công.
  static void success(BuildContext context, String message) {
    show(context, message, isError: false);
  }

  /// error: shortcut cho thông báo lỗi.
  static void error(BuildContext context, String message) {
    show(context, message, isError: true);
  }

  /// info: shortcut cho thông báo thông tin (xanh dương).
  static void info(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.info,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        duration: const Duration(seconds: 2),
        elevation: 4,
      ),
    );
  }
}
