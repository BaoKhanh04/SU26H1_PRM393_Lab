// ============================================================
// File: order_detail_screen.dart
// Mô tả: Chi tiết 1 đơn hàng.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/order_model.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final order = context.select<OrderProvider, OrderModel?>(
      (p) => p.orderById(orderId),
    );

    if (order == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết đơn hàng')),
        body: const Center(child: Text('Không tìm thấy đơn hàng.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Đơn #${order.id.substring(order.id.length - 6)}')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Thông tin chung.
          _InfoCard(children: [
            _row('Ngày đặt',
                '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year} '
                    '${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}'),
            _row('Trạng thái', order.status, color: AppColors.success),
            _row('Số sản phẩm', '${order.itemCount}'),
          ]),
          const SizedBox(height: 12),
          // Items.
          _InfoCard(children: [
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: Text('Sản phẩm',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  )),
            ),
            ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: CachedNetworkImage(
                          imageUrl: item.product.imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) => Container(
                            width: 48,
                            height: 48,
                            color: AppColors.shimmerBase,
                            child: const Icon(Icons.image_outlined,
                                size: 18, color: AppColors.textHint),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.product.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w500)),
                            Text(
                              'x${item.quantity}  •  ${AppFormatters.formatPrice(item.product.price)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(AppFormatters.formatPrice(item.subtotal),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                )),
          ]),
          const SizedBox(height: 12),
          // Tổng tiền.
          _InfoCard(children: [
            _row('Tạm tính', AppFormatters.formatPrice(order.totalPrice)),
            if (order.discount > 0)
              _row('Giảm giá',
                  '- ${AppFormatters.formatPrice(order.discount)}',
                  color: AppColors.success),
            const Divider(),
            _row('Tổng thanh toán', AppFormatters.formatPrice(order.finalTotal),
                isBold: true, color: AppColors.primary),
          ]),
        ],
      ),
    );
  }

  Widget _row(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
          Text(value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                color: color ?? AppColors.textPrimary,
              )),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}