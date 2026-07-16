// ============================================================
// File: product_card.dart
// Mô tả: Widget hiển thị 1 sản phẩm - style e-commerce pro.
//
// Layout:
//   [Ảnh lớn 180px] <- nền trắng + gradient overlay
//   [Tên + Rating]   <- h3, 2 dòng
//   [Giá bán  ] [+]  <- primary bold + button add
//
// Đặc điểm:
//   - Dùng CachedNetworkImage để cache ảnh từ network.
//   - Card bo góc 12, elevation 1, shadow nhẹ.
//   - Có thể hiển thị discount badge nếu product có salePrice.
//   - Có thể hiển thị category tag nhỏ ở góc.
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/favorite_provider.dart';
import '../providers/compare_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../utils/app_formatters.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;

  /// onTap: callback khi nhấn vào card (mở chi tiết).
  final VoidCallback? onTap;

  /// onAddToCart: callback khi nhấn nút + (thêm vào giỏ).
  final VoidCallback? onAddToCart;

  /// onToggleCompare: nếu khác null, hiển thị nút "so sánh" ở góc ảnh.
  /// Bấm vào sẽ toggle SP vào CompareProvider. Khi provider đã đầy 2 SP
  /// và SP hiện tại chưa nằm trong danh sách -> nút bị disabled + hiện
  /// snackbar nhắc.
  final VoidCallback? onToggleCompare;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.onAddToCart,
    this.onToggleCompare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ============================================================
              // Phần ảnh sản phẩm.
              // ============================================================
              _buildImage(),
              // ============================================================
              // Phần thông tin.
              // ============================================================
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tên sản phẩm.
                    Text(
                      product.name,
                      style: AppTextStyles.h4.copyWith(fontSize: 14),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // Rating (mock - rating field chưa có trong model).
                    Row(
                      children: const [
                        Icon(Icons.star, size: 14, color: AppColors.accent),
                        SizedBox(width: 2),
                        Text(
                          '4.5',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(width: 4),
                        Text(
                          '| Đã bán 100+',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Giá + nút add.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            AppFormatters.formatPrice(product.price),
                            style: AppTextStyles.price.copyWith(fontSize: 15),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Nút thêm vào giỏ.
                        _AddToCartButton(onTap: onAddToCart),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        // Ảnh chính.
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          child: AspectRatio(
            aspectRatio: 1,
            child: CachedNetworkImage(
              imageUrl: product.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.shimmerBase,
                child: const Center(
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.shimmerBase,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.textHint,
                  size: 40,
                ),
              ),
            ),
          ),
        ),
        // Category tag (góc trên-trái).
        if (product.category.isNotEmpty)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                product.category,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        // Heart icon (favorite) ở góc trên-phải.
        Positioned(
          top: 4,
          right: 4,
          child: Consumer<FavoriteProvider>(
            builder: (context, fp, _) {
              final isFav = fp.isFavorite(product.id);
              return Material(
                color: Colors.black.withValues(alpha: 0.35),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => fp.toggleFavorite(product),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: isFav ? Colors.redAccent : Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Compare icon ở dưới favorite (chỉ hiển thị nếu caller truyền
        // onToggleCompare). Khi SP đã nằm trong danh sách so sánh thì
        // icon filled + màu primary.
        if (onToggleCompare != null)
          Positioned(
            top: 38,
            right: 4,
            child: Consumer<CompareProvider>(
              builder: (context, cp, _) {
                final selected = cp.contains(product.id);
                final isFull =
                    cp.selected.length >= 2 && !selected;
                return Material(
                  color: selected
                      ? AppColors.primary
                      : Colors.black.withValues(alpha: 0.35),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: isFull ? null : onToggleCompare,
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(
                        selected
                            ? Icons.compare_arrows
                            : Icons.compare_arrows_outlined,
                        size: 16,
                        color: isFull
                            ? Colors.white.withValues(alpha: 0.4)
                            : Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        // Discount badge (nếu có).
        if (product.hasDiscount)
          Positioned(
            top: 8,
            right: 38,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '-${((1 - product.finalPrice / product.price) * 100).round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  final VoidCallback? onTap;
  const _AddToCartButton({this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          child: const Icon(
            Icons.add_shopping_cart,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }
}