// ============================================================
// File: compare_screen.dart
// Mô tả: So sánh 2 sản phẩm cùng lúc.
//
// Layout kiểu bảng 3 cột, xoay dọc:
//   ┌──────────┬──────────┬──────────┐
//   │  Tên TT  │   SP 1   │   SP 2   │
//   ├──────────┼──────────┼──────────┤
//   │  Giá     │   xđ     │   xđ     │
//   │  Rating  │   ★ 4.5  │   ★ 4.8  │
//   │  ...     │   ...    │   ...    │
//   └──────────┴──────────┴──────────┘
//
// So với bản cũ (label trên, 2 ô giá trị dưới) thì bản này:
//   - Mắt KHÔNG phải nhảy xuống dòng để so sánh.
//   - Icon × ở góc phải header từng SP -> gỡ 1 SP để chọn SP khác nhanh hơn.
//   - Highlight cột có giá trị "tốt hơn" (giá rẻ hơn / rating cao hơn /
//     bán được nhiều hơn / còn hàng).
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_model.dart';
import '../../providers/compare_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/empty_state.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cp = context.watch<CompareProvider>();
    final list = cp.selected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('So sánh sản phẩm'),
        actions: [
          // Xoá tất cả chỉ hiện khi có >= 1 sp.
          if (list.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text(
                'Xoá tất cả',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
        ],
      ),
      body: list.isEmpty
          ? const EmptyState(
              icon: Icons.compare_arrows_outlined,
              title: 'Chưa có sản phẩm để so sánh',
              subtitle:
                  'Bấm biểu tượng "so sánh" trên sản phẩm để thêm vào đây (tối đa 2).',
            )
          : _CompareTable(slots: _buildSlots(list)),
    );
  }

  /// _buildSlots: chuẩn hoá danh sách sản phẩm thành danh sách 2 phần tử
  /// (slot có thể là null). Layout bảng cố định 2 cột, kể cả khi chỉ có
  /// 1 SP — ô trống sẽ hiển thị dấu + để user chọn SP khác.
  static List<ProductModel?> _buildSlots(List<ProductModel> list) {
    return [
      list.isNotEmpty ? list[0] : null,
      list.length >= 2 ? list[1] : null,
    ];
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá so sánh?'),
        content: const Text('Bỏ cả 2 sản phẩm khỏi danh sách so sánh?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<CompareProvider>().clear();
    }
  }
}

/// Widget hiển thị 1 ô trống trong bảng so sánh — cho phép user nhấn vào
/// để chọn sản phẩm khác (quay về danh sách sản phẩm).
class _EmptySlot extends StatelessWidget {
  final VoidCallback onTap;
  final bool tall;
  const _EmptySlot({required this.onTap, this.tall = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: tall ? 168 : null,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.35),
            style: BorderStyle.solid,
            width: 1.2,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_circle_outline,
                size: 36, color: AppColors.primary),
            SizedBox(height: 6),
            Text(
              'Chọn sản phẩm',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bảng so sánh 2 cột chính.
///
/// Nhận `slots` (length 2). Slot null -> ô trống với dấu + để chọn SP.
/// Slot có giá trị -> hiển thị thông tin SP. Các hàng thuộc tính so sánh
/// giữa 2 SP; nếu 1 slot trống thì highlight cột có giá trị (còn lại) là
/// "tốt hơn" để UI vẫn hữu ích khi chưa có đủ 2 SP.
class _CompareTable extends StatelessWidget {
  final List<ProductModel?> slots;
  const _CompareTable({required this.slots});

  // ============ Hàm tiện ích: chỉ tính trên các slot không null ============

  /// Lấy danh sách ProductModel thực sự có giá trị (bỏ slot null).
  List<ProductModel> get _filled =>
      slots.whereType<ProductModel>().toList();

  /// index của phần tử trong `slots` (giữ index gốc 0/1), hoặc null.
  int? _slotIndexOfMin(double Function(ProductModel) get) {
    final filled = _filled;
    if (filled.isEmpty) return null;
    int idx = 0;
    double min = get(filled[0]);
    for (int i = 1; i < filled.length; i++) {
      final v = get(filled[i]);
      if (v < min) {
        min = v;
        idx = i;
      }
    }
    return slots.indexOf(filled[idx]);
  }

  int? _slotIndexOfMax(double Function(ProductModel) get) {
    final filled = _filled;
    if (filled.isEmpty) return null;
    int idx = 0;
    double max = get(filled[0]);
    for (int i = 1; i < filled.length; i++) {
      final v = get(filled[i]);
      if (v > max) {
        max = v;
        idx = i;
      }
    }
    return slots.indexOf(filled[idx]);
  }

  /// Lấy giá trị của slot i, hoặc '-' nếu rỗng.
  String _valueAt(int i, String Function(ProductModel) get) {
    final p = slots[i];
    return p == null ? '-' : get(p);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        // ---- Hàng tiêu đề: ảnh + tên + giá từng SP (hoặc ô trống) ----
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cột trống phía trái để thẳng cột với nhãn bên dưới.
              const SizedBox(width: 110),
              for (int i = 0; i < 2; i++)
                Expanded(
                  child: slots[i] == null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _EmptySlot(
                            onTap: () => GoRouter.of(context)
                                .go(AppRoutes.home),
                            tall: true,
                          ),
                        )
                      : _ProductHeader(
                          product: slots[i]!,
                          onRemove: () => context
                              .read<CompareProvider>()
                              .toggle(slots[i]!),
                        ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ---- Bảng so sánh thuộc tính ----
        // Nếu cả 2 slot đều rỗng (không xảy ra vì CompareScreen xử lý),
        // hoặc chỉ có 1 slot, ta vẫn hiển thị 2 ô để layout cố định.
        _CompareRow(
          label: 'Giá bán',
          values: [
            _valueAt(0, (p) => AppFormatters.formatPrice(p.finalPrice)),
            _valueAt(1, (p) => AppFormatters.formatPrice(p.finalPrice)),
          ],
          betterIndex: _slotIndexOfMin((p) => p.finalPrice),
        ),
        _CompareRow(
          label: 'Giá gốc',
          values: [
            _valueAt(0, (p) => AppFormatters.formatPrice(p.price)),
            _valueAt(1, (p) => AppFormatters.formatPrice(p.price)),
          ],
        ),
        _CompareRow(
          label: 'Đang giảm giá?',
          values: [
            _valueAt(0, (p) => p.hasDiscount ? 'Có' : 'Không'),
            _valueAt(1, (p) => p.hasDiscount ? 'Có' : 'Không'),
          ],
        ),
        _CompareRow(
          label: 'Thương hiệu',
          values: [
            _valueAt(0, (p) => p.brand.isEmpty ? '-' : p.brand),
            _valueAt(1, (p) => p.brand.isEmpty ? '-' : p.brand),
          ],
        ),
        _CompareRow(
          label: 'Danh mục',
          values: [
            _valueAt(0, (p) => p.category.isEmpty ? '-' : p.category),
            _valueAt(1, (p) => p.category.isEmpty ? '-' : p.category),
          ],
        ),
        _CompareRow(
          label: 'Đánh giá',
          values: [
            _valueAt(0, (p) => '★ ${p.rating.toStringAsFixed(1)} '
                '(${p.reviewCount})'),
            _valueAt(1, (p) => '★ ${p.rating.toStringAsFixed(1)} '
                '(${p.reviewCount})'),
          ],
          betterIndex: _slotIndexOfMax((p) => p.rating),
        ),
        _CompareRow(
          label: 'Đã bán',
          values: [
            _valueAt(0, (p) => '${p.soldCount}'),
            _valueAt(1, (p) => '${p.soldCount}'),
          ],
          betterIndex: _slotIndexOfMax((p) => p.soldCount.toDouble()),
        ),
        _CompareRow(
          label: 'Tình trạng',
          values: [
            _valueAt(0, (p) => p.inStock ? 'Còn hàng' : 'Hết hàng'),
            _valueAt(1, (p) => p.inStock ? 'Còn hàng' : 'Hết hàng'),
          ],
        ),
        _CompareRow(
          label: 'Mô tả',
          values: [
            _valueAt(0, (p) => p.description.isEmpty ? '-' : p.description),
            _valueAt(1, (p) => p.description.isEmpty ? '-' : p.description),
          ],
        ),

        const SizedBox(height: 16),
        // ---- Hàng nút hành động nhanh ----
        Row(
          children: [
            const SizedBox(width: 110),
            for (int i = 0; i < 2; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: slots[i] == null
                      ? OutlinedButton.icon(
                          onPressed: () =>
                              GoRouter.of(context).go(AppRoutes.home),
                          icon: const Icon(Icons.add, size: 16),
                          label: const Text('Chọn SP'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.5),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        )
                      : ElevatedButton.icon(
                          onPressed: () => GoRouter.of(context).push(
                            AppRoutes.productDetail,
                            extra: slots[i],
                          ),
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: const Text('Xem chi tiết'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding:
                                const EdgeInsets.symmetric(vertical: 10),
                            textStyle: const TextStyle(fontSize: 12),
                          ),
                        ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

// ============================================================
// Widget phụ
// ============================================================

/// Header cho 1 cột SP: ảnh, tên, giá, nút × để gỡ nhanh.
class _ProductHeader extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onRemove;

  const _ProductHeader({
    required this.product,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: product.imageUrl,
                    height: 100,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorWidget: (_, _, _) => Container(
                      height: 100,
                      color: AppColors.shimmerBase,
                      child: const Icon(Icons.image_outlined,
                          color: AppColors.textHint),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h4.copyWith(fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormatters.formatPrice(product.finalPrice),
                  style: AppTextStyles.price.copyWith(fontSize: 14),
                ),
              ],
            ),
          ),
          // Nút × góc trên phải để gỡ nhanh SP này khỏi danh sách so sánh.
          Positioned(
            top: -4,
            right: -4,
            child: Material(
              color: Colors.white,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onRemove,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child:
                      Icon(Icons.close, size: 16, color: AppColors.danger),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 1 hàng của bảng so sánh: [label | value0 | value1].
/// Nếu `betterIndex` không null -> cột đó được highlight + check xanh.
class _CompareRow extends StatelessWidget {
  final String label;
  final List<String> values;
  final int? betterIndex;

  const _CompareRow({
    required this.label,
    required this.values,
    this.betterIndex,
  });

  @override
  Widget build(BuildContext context) {
    // Quấn IntrinsicHeight để các _Cell (Expanded) cao bằng nhau,
    // vì nội dung có thể 1-3 dòng tuỳ SP.
    // Trước đó dùng CrossAxisAlignment.stretch trực tiếp trong Row ->
    // BoxConstraints forces an infinite height (Expanded bên trong có text
    // đa dòng trong Row vô hạn chiều dọc).
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 110,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            for (int i = 0; i < values.length; i++)
              Expanded(
                child: _Cell(
                  value: values[i],
                  highlight: betterIndex != null && betterIndex == i,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 1 ô giá trị trong bảng so sánh.
class _Cell extends StatelessWidget {
  final String value;
  final bool highlight;

  const _Cell({required this.value, required this.highlight});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: highlight
            ? AppColors.success.withValues(alpha: 0.10)
            : AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: highlight
            ? Border.all(color: AppColors.success.withValues(alpha: 0.4))
            : null,
      ),
      child: Center(
        child: Text(
          value,
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: highlight ? FontWeight.bold : FontWeight.w500,
            color:
                highlight ? AppColors.success : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
