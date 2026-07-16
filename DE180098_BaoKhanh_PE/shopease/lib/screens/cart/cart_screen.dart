// ============================================================
// File: cart_screen.dart
// Mô tả: Màn hình giỏ hàng (Tab Giỏ hàng trong HomeShell).
//
// Tính năng:
//   - Hiển thị danh sách sản phẩm trong giỏ (CartItemModel).
//   - Tăng/giảm số lượng từng sản phẩm.
//   - Xoá sản phẩm khỏi giỏ.
//   - Hiển thị tổng tiền + nút Thanh toán (gradient).
//
// Luồng Checkout:
//   1. User nhấn nút "Thanh toán".
//   2. _handleCheckout() được gọi.
//   3. Lấy items + totalPrice từ CartProvider.
//   4. OrderProvider.createOrder() -> gọi REST API POST /api/orders.
//   5. clearCart() xoá giỏ hàng local.
//   6. loadOrders() reload danh sách đơn hàng.
//   7. SnackBar thông báo "Thanh toán thành công".
// ============================================================

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';

import '../../widgets/empty_state.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_snackbar.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _handleCheckout(BuildContext context) async {
    final cartProvider = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final items = cartProvider.items;
    final totalPrice = cartProvider.totalPrice;

    try {
      await orderProvider.createOrder(
        items,
        totalPrice,
      );
    } catch (e) {
      if (!context.mounted) return;
      AppSnackBar.error(context, 'Thanh toán thất bại: $e');
      return;
    }

    cartProvider.clearCart();

    if (!context.mounted) return;
    AppSnackBar.success(context, 'Thanh toán thành công!');
    await orderProvider.loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cartProvider, child) {
        if (cartProvider.items.isEmpty) {
          return const EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Giỏ hàng trống',
            message:
                'Bạn chưa thêm sản phẩm nào vào giỏ hàng. '
                'Hãy khám phá các sản phẩm và thêm vào giỏ nhé!',
          );
        }

        return Column(
          children: [
            // Danh sách cart items.
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: cartProvider.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, index) {
                  final item = cartProvider.items[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          // Ảnh sản phẩm.
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: item.product.imageUrl,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppColors.shimmerBase,
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppColors.shimmerBase,
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  color: AppColors.textHint,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Thông tin + qty + subtotal.
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.product.name,
                                  style:
                                      AppTextStyles.h4.copyWith(fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  AppFormatters.formatPrice(
                                    item.product.price,
                                  ),
                                  style: AppTextStyles.priceSmall,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Qty selector compact.
                                    _CompactQty(
                                      quantity: item.quantity,
                                      onDecrease: () => cartProvider
                                          .decreaseQuantity(item.product.id),
                                      onIncrease: () => cartProvider
                                          .increaseQuantity(item.product.id),
                                    ),
                                    // Subtotal.
                                    Text(
                                      AppFormatters.formatPrice(item.subtotal),
                                      style: AppTextStyles.price.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Nút xoá.
                          IconButton(
                            onPressed: () => cartProvider
                                .removeFromCart(item.product.id),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            visualDensity: VisualDensity.compact,
                            tooltip: 'Xoá',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Footer: tổng tiền + nút thanh toán gradient.
            Container(
              padding: EdgeInsets.fromLTRB(
                16,
                14,
                16,
                14 + MediaQuery.of(context).padding.bottom,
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
              child: SafeArea(
                top: false,
                child: Column(
                  children: [
                    // Tổng tiền.
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng cộng:',
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          AppFormatters.formatPrice(cartProvider.totalPrice),
                          style: AppTextStyles.priceLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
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
                          onPressed: () => _handleCheckout(context),
                          icon: const Icon(
                            Icons.payment_rounded,
                            size: 20,
                          ),
                          label: const Text('Thanh toán'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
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
        );
      },
    );
  }
}

/// _CompactQty: nút +/- số lượng gọn.
class _CompactQty extends StatelessWidget {
  final int quantity;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  const _CompactQty({
    required this.quantity,
    required this.onDecrease,
    required this.onIncrease,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _btn(Icons.remove, onDecrease),
          Container(
            constraints: const BoxConstraints(minWidth: 32),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          _btn(Icons.add, onIncrease, isPrimary: true),
        ],
      ),
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap, {bool isPrimary = false}) {
    return Material(
      color: isPrimary ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 14,
            color: isPrimary ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
