// ============================================================
// File: empty_state.dart
// Mô tả: Widget hiển thị "trạng thái rỗng" - khi list rỗng.
//
// Style: e-commerce pro với icon gradient tròn + title đậm +
// message phụ + button CTA (optional).
// ============================================================

import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class EmptyState extends StatelessWidget {
  /// icon: icon hiển thị trong vòng tròn gradient.
  final IconData icon;

  /// title: tiêu đề chính.
  final String title;

  /// message: mô tả chi tiết bên dưới (alias cho subtitle).
  final String message;

  /// subtitle: alias cho message - một số màn hình dùng tên này.
  final String? subtitle;

  /// actionLabel: nhãn nút hành động (optional).
  final String? actionLabel;

  /// onAction: callback khi nhấn nút.
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.icon = Icons.inbox_outlined,
    this.title = 'Chưa có dữ liệu',
    this.message = 'Hiện tại chưa có dữ liệu để hiển thị.',
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon trong vòng tròn gradient.
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.secondary, AppColors.primaryLight],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 56,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            // Tiêu đề.
            Text(
              title,
              style: AppTextStyles.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            // Mô tả.
            Text(
              subtitle ?? message,
              style: AppTextStyles.subtitle.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            // Nút action (chỉ hiện nếu có).
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 28),
              ElevatedButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.add, size: 20),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}