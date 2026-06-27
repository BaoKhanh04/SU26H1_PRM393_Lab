import 'package:flutter/material.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// =============================================================================
/// APPCARD - Wrapper widget cho thẻ card tiêu chuẩn
/// =============================================================================
/// Widget wrapper cung cấp decoration chuẩn cho các thẻ card trong ứng dụng.
/// Sử dụng [AppDesignSystem.cardDecoration] để áp dụng style đồng nhất.
///
/// Props:
/// - [child]: Nội dung bên trong card
/// - [padding]: Padding bên trong card (mặc định: all AppDesignSystem.lg)
/// - [margin]: Margin bên ngoài card (mặc định: null)
/// - [onTap]: Callback khi tap vào card (tùy chọn)
/// - [isSelected]: Trạng thái được chọn (thêm border đậm)
/// - [width]: Chiều rộng cố định (tùy chọn)
/// - [height]: Chiều cao cố định (tùy chọn)
///
/// Cách sử dụng:
/// ```dart
/// AppCard(
///   child: Text('Nội dung'),
///   onTap: () => print('Tap!'),
/// )
/// ```
/// =============================================================================
class AppCard extends StatelessWidget {
  /// Nội dung widget bên trong card.
  /// Có thể là bất kỳ widget nào: Text, Column, ListView, v.v.
  final Widget child;

  /// Padding (khoảng cách bên trong) giữa viền card và nội dung.
  /// Mặc định là EdgeInsets.all(AppDesignSystem.lg) = 16px.
  /// Set null để không có padding.
  final EdgeInsetsGeometry? padding;

  /// Margin (khoảng cách bên ngoài) giữa card và các thành phần khác.
  /// Mặc định là null (không có margin).
  final EdgeInsetsGeometry? margin;

  /// Callback khi người dùng tap vào card.
  /// Nếu null, card sẽ không có InkWell (không ripple effect).
  /// Thường dùng để navigate hoặc mở dialog.
  final VoidCallback? onTap;

  /// Trạng thái được chọn của card.
  /// Khi true, border sẽ đậm hơn với màu primary.
  /// Thường dùng trong chế độ chọn nhiều (multi-select).
  final bool isSelected;

  /// Chiều rộng cố định của card (tùy chọn).
  /// Nếu null, card sẽ co giãn theo constraints của cha.
  final double? width;

  /// Chiều cao cố định của card (tùy chọn).
  /// Nếu null, card sẽ co giãn theo nội dung.
  final double? height;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppDesignSystem.lg),
    this.margin,
    this.onTap,
    this.isSelected = false,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    // =========================================================================
    // LẤY DECORATION TỪ DESIGN SYSTEM
    // =========================================================================
    // AppDesignSystem.cardDecoration cung cấp:
    // - Border radius chuẩn
    // - Shadow nhẹ
    // - Màu nền theo theme (light/dark)
    // - Border tùy theo trạng thái selected
    final decoration = AppDesignSystem.cardDecoration(context, isSelected: isSelected);

    // =========================================================================
    // TẠO BODY CỦA CARD
    // =========================================================================
    // Container chứa decoration và padding chuẩn
    Widget cardBody = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: decoration,
      child: child,
    );

    // =========================================================================
    // THÊM INKWELL NẾU CÓ ONTAP
    // =========================================================================
    // InkWell tạo ripple effect khi tap
    // Chỉ thêm khi có onTap callback
    if (onTap != null) {
      cardBody = Material(
        color: Colors.transparent,
        // Border radius phải khớp với Container decoration
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
          onTap: onTap,
          child: cardBody,
        ),
      );
    }

    // =========================================================================
    // THÊM PADDING NGOÀI NẾU CÓ MARGIN
    // =========================================================================
    // Nếu có margin, bọc cardBody trong Padding
    return margin != null
        ? Padding(padding: margin!, child: cardBody)
        : cardBody;
  }
}
