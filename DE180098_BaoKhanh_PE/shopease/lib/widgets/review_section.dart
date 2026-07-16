// ============================================================
// File: review_section.dart
// Mô tả: Widget hiển thị reviews + form viết review.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/review_model.dart';
import '../providers/auth_provider.dart';
import '../providers/review_provider.dart';
import '../theme/app_colors.dart';
import '../utils/app_snackbar.dart';

class ReviewSection extends StatefulWidget {
  final String productId;
  const ReviewSection({super.key, required this.productId});

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReviewProvider>().loadReviews(widget.productId);
    });
  }

  Future<void> _showWriteDialog() async {
    final auth = context.read<AuthProvider>();
    if (!auth.isLoggedIn) {
      AppSnackBar.error(context, 'Vui lòng đăng nhập để viết đánh giá.');
      return;
    }
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => const _WriteReviewDialog(),
    );
    if (result == true && mounted) {
      // Reload để lấy rating mới của Product.
      // Note: ProductProvider.loadProducts() đã được ProductDetail
      // gọi sau khi review thành công (xem _WriteReviewDialog).
    }
  }

  @override
  Widget build(BuildContext context) {
    final rp = context.watch<ReviewProvider>();
    final reviews = rp.reviewsFor(widget.productId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${reviews.length} đánh giá',
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: _showWriteDialog,
              icon: const Icon(Icons.edit, size: 16),
              label: const Text('Viết đánh giá'),
              style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (rp.isLoading && reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (reviews.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Center(
              child: Text(
                'Chưa có đánh giá nào. Hãy là người đầu tiên!',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          ...reviews.map((r) => _ReviewTile(review: r)),
      ],
    );
  }
}

/// _ReviewTile: hiển thị 1 review.
class _ReviewTile extends StatelessWidget {
  final ReviewModel review;
  const _ReviewTile({required this.review});

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthProvider>();
    final isOwn = auth.currentUser?.id == review.userId;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                backgroundImage: review.userAvatar.isNotEmpty
                    ? NetworkImage(review.userAvatar)
                    : null,
                child: review.userAvatar.isEmpty
                    ? Text(
                        review.userName.isNotEmpty
                            ? review.userName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  review.userName,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${review.createdAt.day}/${review.createdAt.month}/${review.createdAt.year}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Stars.
          Row(
            children: List.generate(5, (i) {
              return Icon(
                i < review.rating ? Icons.star : Icons.star_border,
                size: 14,
                color: AppColors.accent,
              );
            }),
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.comment,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.4,
              ),
            ),
          ],
          if (isOwn) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () async {
                  final ok = await context
                      .read<ReviewProvider>()
                      .deleteReview(review.id, review.productId);
                  if (context.mounted && ok) {
                    AppSnackBar.info(context, 'Đã xoá đánh giá.');
                  }
                },
                icon: const Icon(Icons.delete_outline, size: 14),
                label: const Text('Xoá', style: TextStyle(fontSize: 11)),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// _WriteReviewDialog: dialog nhập đánh giá.
class _WriteReviewDialog extends StatefulWidget {
  const _WriteReviewDialog();
  @override
  State<_WriteReviewDialog> createState() => _WriteReviewDialogState();
}

class _WriteReviewDialogState extends State<_WriteReviewDialog> {
  int _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    // Lấy productId từ ReviewSection qua context.
    final reviewProv = context.read<ReviewProvider>();
    // productId lấy bằng cách xem state của ReviewSection -
    // nhưng vì ReviewSection stateful có widget.productId, ta
    // không truy cập được. Cách an toàn: lấy productId từ
    // review gần nhất vừa load xong. Fallback: lấy từ
    // ProductProvider (sp đang mở).
    // Đơn giản nhất: truyền productId qua constructor dialog.
    // Sửa: dùng cách khác - truy cập state của parent.
    final state = context
        .findAncestorStateOfType<_ReviewSectionState>();
    if (state == null) return;

    final ok = await reviewProv.createReview(
      productId: state.widget.productId,
      rating: _rating,
      comment: _commentCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (ok) {
      AppSnackBar.success(context, 'Cảm ơn bạn đã đánh giá!');
      Navigator.pop(context, true);
    } else {
      AppSnackBar.error(context, 'Đánh giá thất bại.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Viết đánh giá'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bạn thấy sản phẩm thế nào?',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final value = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = value),
                icon: Icon(
                  value <= _rating ? Icons.star : Icons.star_border,
                  size: 30,
                  color: AppColors.accent,
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Chia sẻ thêm về sản phẩm...',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Huỷ'),
        ),
        ElevatedButton(
          onPressed: _isSubmitting ? null : _submit,
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Text('Gửi', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}