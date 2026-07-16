// ============================================================
// File: product_detail_screen.dart
// Mô tả: Màn hình chi tiết sản phẩm.
//
// Style e-commerce pro:
//   - Hero image full-width 320px với gradient overlay phía dưới.
//   - AppBar transparent trên ảnh (back button trắng).
//   - Info card borderRadius 24 top, padding 20 (overlap lên ảnh).
//   - Giá lớn (priceLarge) + giá cũ strikethrough nếu có.
//   - Rating chip (star + số).
//   - Quantity selector: -/+ buttons với primary color.
//   - Bottom: 2 buttons - "Thêm giỏ" (outlined) và "Mua ngay" (filled gradient).
//
// Product được truyền vào qua constructor (từ ProductListScreen
// -> GoRouter state.extra).
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/compare_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_snackbar.dart';
import '../../widgets/review_section.dart';

class ProductDetailScreen extends StatefulWidget {
  /// product: sản phẩm cần hiển thị.
  /// Dùng `dynamic` vì state.extra có thể là ProductModel hoặc Map (từ route).
  final dynamic product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;

  /// Trả về ProductModel từ ProductProvider (luôn lấy bản mới nhất).
  ///
  /// Chiến lược:
  ///   - Ưu tiên sản phẩm trong ProductProvider.products (đã được loadProducts()
  ///     refresh sau khi edit).
  ///   - Nếu chưa có trong list (vd: mở trực tiếp từ route) -> fallback
  ///     dùng widget.product được truyền vào.
  ProductModel _toProductModel(ProductProvider provider) {
    final id = widget.product is ProductModel
        ? (widget.product as ProductModel).id
        : widget.product.id.toString();

    // Tìm trong provider trước (Single Source of Truth).
    final fromProvider = provider.products
        .cast<ProductModel?>()
        .firstWhere(
          (p) => p?.id == id,
          orElse: () => null,
        );
    if (fromProvider != null) return fromProvider;

    // Fallback: dùng widget.product.
    if (widget.product is ProductModel) {
      return widget.product as ProductModel;
    }
    return ProductModel(
      id: widget.product.id,
      name: widget.product.name,
      description: widget.product.description,
      price: widget.product.price,
      imageUrl: widget.product.imageUrl,
      category: widget.product.category ?? 'Chung',
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final product = _toProductModel(context.read<ProductProvider>());
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Xóa sản phẩm'),
        content: const Text('Bạn có chắc chắn muốn xóa sản phẩm này?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await context.read<ProductProvider>().deleteProduct(
                      product.id,
                    );
                if (!context.mounted) return;
                AppSnackBar.success(context, 'Đã xóa sản phẩm');
                context.pop();
              } catch (e) {
                if (!context.mounted) return;
                AppSnackBar.error(context, 'Lỗi: $e');
              }
            },
            child: const Text(
              'Xóa',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // watch để tự động rebuild khi ProductProvider load lại list sau update.
    final product = _toProductModel(context.watch<ProductProvider>());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // ============================================================
          // Body cuộn: ảnh + info card.
          // ============================================================
          CustomScrollView(
            slivers: [
              // Hero image sliver.
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  // Nút yêu thích.
                  Consumer<FavoriteProvider>(
                    builder: (context, fp, _) {
                      final isFav = fp.isFavorite(product.id);
                      return IconButton(
                        icon: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          color: isFav ? Colors.redAccent : Colors.white,
                        ),
                        tooltip: isFav ? 'Bỏ yêu thích' : 'Yêu thích',
                        onPressed: () async {
                          await fp.toggleFavorite(product);
                          if (!context.mounted) return;
                          AppSnackBar.info(
                            context,
                            isFav
                                ? 'Đã bỏ khỏi yêu thích'
                                : 'Đã thêm vào yêu thích',
                          );
                        },
                      );
                    },
                  ),
                  // Nút so sánh.
                  Consumer<CompareProvider>(
                    builder: (context, cp, _) {
                      final selected = cp.contains(product.id);
                      return IconButton(
                        icon: Icon(
                          selected
                              ? Icons.compare_arrows
                              : Icons.compare_arrows_outlined,
                          color: selected ? Colors.amber : Colors.white,
                        ),
                        tooltip: 'So sánh',
                        onPressed: () {
                          cp.toggle(product);
                          if (cp.canCompare) {
                            GoRouter.of(context).push(AppRoutes.compare);
                          }
                        },
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit),
                    tooltip: 'Sửa',
                    onPressed: () {
                      context.push(AppRoutes.editProduct, extra: product);
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Xóa',
                    onPressed: () => _showDeleteDialog(context),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: product.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: AppColors.shimmerBase,
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppColors.shimmerBase,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            size: 80,
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                      // Gradient overlay phía dưới.
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.1),
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.3),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Info card (overlap với ảnh).
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -24),
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category chip.
                        if (product.category.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              product.category,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        const SizedBox(height: 12),
                        // Tên sản phẩm.
                        Text(
                          product.name,
                          style: AppTextStyles.h1,
                        ),
                        const SizedBox(height: 12),
                        // Rating chip (từ dữ liệu thật của sản phẩm).
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.divider),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: AppColors.accent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                product.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '| Đã bán ${product.soldCount > 0 ? product.soldCount : 0}+',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Giá.
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              AppFormatters.formatPrice(product.price),
                              style: AppTextStyles.priceLarge,
                            ),
                            const SizedBox(width: 10),
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                'Giá đã bao gồm VAT',
                                style: AppTextStyles.caption,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Divider.
                        Container(
                          height: 1,
                          color: AppColors.divider,
                        ),
                        const SizedBox(height: 20),
                        // Quantity selector.
                        Row(
                          children: [
                            const Text(
                              'Số lượng:',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Spacer(),
                            _QuantitySelector(
                              quantity: _quantity,
                              onChanged: (v) {
                                setState(() {
                                  _quantity = v;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Mô tả.
                        const Text(
                          'Mô tả sản phẩm',
                          style: AppTextStyles.h3,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description.isNotEmpty
                              ? product.description
                              : 'Chưa có mô tả cho sản phẩm này.',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        // ============================================================
                        // Phần đánh giá sản phẩm (reviews).
                        // ============================================================
                        const Text(
                          'Đánh giá sản phẩm',
                          style: AppTextStyles.h3,
                        ),
                        const SizedBox(height: 12),
                        ReviewSection(productId: product.id),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // ============================================================
          // Bottom bar: 2 buttons.
          // ============================================================
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                12 + MediaQuery.of(context).padding.bottom,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Nút thêm giỏ (outlined).
                  Expanded(
                    flex: 2,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final cart = context.read<CartProvider>();
                        for (var i = 0; i < _quantity; i++) {
                          cart.addToCart(product);
                        }
                        AppSnackBar.success(
                          context,
                          'Đã thêm "$_quantity x ${product.name}" vào giỏ',
                        );
                      },
                      icon: const Icon(
                        Icons.add_shopping_cart_outlined,
                        size: 20,
                      ),
                      label: const Text('Thêm giỏ'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Nút mua ngay (gradient).
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: () {
                          final cart = context.read<CartProvider>();
                          for (var i = 0; i < _quantity; i++) {
                            cart.addToCart(product);
                          }
                          AppSnackBar.success(
                            context,
                            'Đã thêm "$_quantity x ${product.name}" vào giỏ',
                          );
                        },
                        icon: const Icon(
                          Icons.flash_on_rounded,
                          size: 20,
                        ),
                        label: const Text('Mua ngay'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuantitySelector extends StatelessWidget {
  final int quantity;
  final ValueChanged<int> onChanged;

  const _QuantitySelector({
    required this.quantity,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _qtyButton(
            icon: Icons.remove,
            onTap: () {
              if (quantity > 1) onChanged(quantity - 1);
            },
          ),
          Container(
            constraints: const BoxConstraints(minWidth: 40),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _qtyButton(
            icon: Icons.add,
            onTap: () => onChanged(quantity + 1),
            isPrimary: true,
          ),
        ],
      ),
    );
  }

  Widget _qtyButton({
    required IconData icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return Material(
      color: isPrimary ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            size: 18,
            color: isPrimary ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
