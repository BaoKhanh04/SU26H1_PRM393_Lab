// ============================================================
// File: favorite_screen.dart
// Mô tả: Danh sách sản phẩm yêu thích.
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_snackbar.dart';
import '../../widgets/empty_state.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Chỉ load nếu đã đăng nhập.
      if (context.read<AuthProvider>().isLoggedIn) {
        context.read<FavoriteProvider>().loadFavorites();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final fp = context.watch<FavoriteProvider>();

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Yêu thích')),
        body: EmptyState(
          icon: Icons.favorite_border,
          title: 'Bạn chưa đăng nhập',
          subtitle: 'Đăng nhập để xem danh sách sản phẩm yêu thích.',
          actionLabel: 'Đăng nhập',
          onAction: () => GoRouter.of(context).go(AppRoutes.login),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Yêu thích (${fp.count})')),
      body: RefreshIndicator(
        onRefresh: () => fp.loadFavorites(),
        child: fp.isLoading && fp.favorites.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : fp.favorites.isEmpty
                ? const EmptyState(
                    icon: Icons.favorite_border,
                    title: 'Chưa có sản phẩm yêu thích',
                    subtitle:
                        'Nhấn vào biểu tượng trái tim trên sản phẩm để thêm vào đây.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: fp.favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) =>
                        _FavoriteItem(product: fp.favorites[i]),
                  ),
      ),
    );
  }
}

class _FavoriteItem extends StatelessWidget {
  final ProductModel product;
  const _FavoriteItem({required this.product});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          GoRouter.of(context).push(
            AppRoutes.productDetail,
            extra: product,
          );
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(
                    width: 72,
                    height: 72,
                    color: AppColors.shimmerBase,
                    child: const Icon(Icons.image_outlined,
                        color: AppColors.textHint),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h4.copyWith(fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppFormatters.formatPrice(product.finalPrice),
                      style: AppTextStyles.price.copyWith(fontSize: 14),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  // Nút bỏ thích.
                  IconButton(
                    icon: const Icon(Icons.favorite, color: AppColors.danger),
                    tooltip: 'Bỏ yêu thích',
                    onPressed: () async {
                      await context
                          .read<FavoriteProvider>()
                          .toggleFavorite(product);
                      if (!context.mounted) return;
                      AppSnackBar.info(context, 'Đã bỏ khỏi yêu thích.');
                    },
                  ),
                  // Nút thêm giỏ.
                  IconButton(
                    icon: const Icon(Icons.add_shopping_cart_outlined,
                        color: AppColors.primary),
                    tooltip: 'Thêm vào giỏ',
                    onPressed: () {
                      context.read<CartProvider>().addToCart(product);
                      AppSnackBar.success(context, 'Đã thêm vào giỏ.');
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}