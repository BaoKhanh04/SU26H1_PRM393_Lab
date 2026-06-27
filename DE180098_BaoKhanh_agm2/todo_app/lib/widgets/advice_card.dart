import 'package:flutter/material.dart';
import 'package:todo_app/models/recommendation_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// =============================================================================
/// ADVICECARD - Thẻ hiển thị lời khuyên AI
/// =============================================================================
/// Widget hiển thị thông tin khuyến nghị từ AI dưới dạng thẻ gradient tím đẹp mắt.
/// Thẻ bao gồm nhiều phần: lời chào, thông tin hôm nay, gợi ý công việc,
/// và những điều nên tránh.
///
/// Các phần chính:
/// 1. Header: Icon AI và tiêu đề "AI Assistant"
/// 2. Greeting: Lời chào từ AI
/// 3. Today: Thông tin/điều kiện hôm nay (như thời tiết)
/// 4. Recommended: Danh sách gợi ý công việc nên làm
/// 5. Avoid: Những điều nên tránh
///
/// Props:
/// - [recommendation]: Đối tượng RecommendationModel chứa dữ liệu khuyến nghị
/// - [isLoading]: Trạng thái loading, hiển thị CircularProgressIndicator
/// =============================================================================

class AdviceCard extends StatelessWidget {
  /// Đối tượng chứa dữ liệu khuyến nghị từ AI.
  /// Bao gồm:
  /// - [greeting]: Lời chào, lời chúc buổi sáng/tối
  /// - [today]: Thông tin hôm nay (thời tiết, ngày đặc biệt)
  /// - [recommended]: Danh sách gợi ý công việc nên làm
  /// - [avoid]: Những điều nên tránh hôm nay
  final RecommendationModel recommendation;

  /// Trạng thái đang tải dữ liệu.
  /// Khi true, hiển thị CircularProgressIndicator thay vì nội dung.
  /// Dùng khi đang chờ API trả về recommendation.
  final bool isLoading;

  const AdviceCard({
    super.key,
    required this.recommendation,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Container chính với gradient tím đẹp mắt
    return Container(
      decoration: BoxDecoration(
        // Gradient từ tím nhạt đến tím đậm hơn
        // Dark mode: màu tối hơn với hiệu ứng neon nhẹ
        // Light mode: nền trắng/vàng nhạt dễ chịu
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1E1A3C), const Color(0xFF0F0E24)]  // Tím đậm cho dark
              : [const Color(0xFFF5F3FF), const Color(0xFFEDE9FE)], // Tím nhạt cho light
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        // Viền tím nhạt với độ trong suốt theo theme
        border: Border.all(
          color: const Color(0xFF8B5CF6).withValues(alpha: isDark ? 0.35 : 0.2),
          width: 1.5,
        ),
        // Shadow tím tạo hiệu ứng "nổi" nhẹ
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF8B5CF6).withValues(alpha: isDark ? 0.15 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.all(AppDesignSystem.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ============== HEADER: Icon AI + Tiêu đề ==============
              Row(
                children: [
                  // Icon AI với nền gradient và shadow
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      // Gradient từ tím đến hồng
                      gradient: const LinearGradient(
                        colors: [Color(0xFF8B5CF6), Color(0xFFEC4899)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF8B5CF6).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome,  // Icon tia sét AI
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: AppDesignSystem.sm + 2),
                  Text(
                    'AI Assistant',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppDesignSystem.getTextColorPrimary(context),
                      letterSpacing: -0.3,  // Giảm khoảng cách chữ
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // ============== TRẠNG THÁI LOADING ==============
              if (isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: AppDesignSystem.md),
                    child: CircularProgressIndicator(
                      color: Color(0xFF8B5CF6),  // Màu tím xoay
                    ),
                  ),
                )
              else ...[
                // ============== LỜI CHÀO ==============
                // Hiển thị message chào buổi sáng/tối từ AI
                Text(
                  recommendation.greeting,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorPrimary(context),
                  ),
                ),
                const SizedBox(height: 12),

                // ============== PHẦN "TODAY" - Thông tin hôm nay ==============
                // Thường chứa thông tin thời tiết, ngày đặc biệt
                _buildSectionBlock(
                  context: context,
                  label: 'Today',              // Nhãn phần
                  content: recommendation.today, // Nội dung thông tin
                  labelColor: const Color(0xFF8B5CF6),  // Màu tím
                  icon: Icons.wb_sunny_outlined,         // Icon mặt trời
                  isDark: isDark,
                ),

                // ============== PHẦN "RECOMMENDED" - Gợi ý công việc ==============
                // Chỉ hiển thị nếu có gợi ý (recommended không rỗng)
                if (recommendation.recommended.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _buildRecommendedBlock(
                    context: context,
                    items: recommendation.recommended,  // Danh sách gợi ý
                    labelColor: const Color(0xFF10B981),   // Màu xanh lá
                    isDark: isDark,
                  ),
                ],

                // ============== PHẦN "AVOID" - Những điều nên tránh ==============
                // Cảnh báo hoặc lời khuyên những việc không nên làm
                const SizedBox(height: 12),
                _buildSectionBlock(
                  context: context,
                  label: 'Avoid',            // Nhãn "Tránh"
                  content: recommendation.avoid, // Nội dung lời khuyên
                  labelColor: const Color(0xFFEF4444),  // Màu đỏ cảnh báo
                  icon: Icons.block_flipped,           // Icon cấm
                  isDark: isDark,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// Xây dựng một block phần nội dung (Today hoặc Avoid).
  ///
  /// Cấu trúc:
  /// - Header: Icon + Label (viết hoa, letter-spacing)
  /// - Body: Nội dung text với line-height
  ///
  /// [label]: Tiêu đề phần (Today, Avoid)
  /// [content]: Nội dung văn bản hiển thị
  /// [labelColor]: Màu của label và icon
  /// [icon]: Icon hiển thị bên cạnh label
  /// [isDark]: Theme hiện tại
  Widget _buildSectionBlock({
    required BuildContext context,
    required String label,
    required String content,
    required Color labelColor,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDesignSystem.md),
      decoration: BoxDecoration(
        // Nền trắng/đen trong suốt để nổi trên gradient
        color: isDark
            ? Colors.black.withValues(alpha: 0.2)   // Đen nhạt cho dark
            : Colors.white.withValues(alpha: 0.5), // Trắng nhạt cho light
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: labelColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon + Label
          Row(
            children: [
              Icon(icon, size: 14, color: labelColor),
              const SizedBox(width: 6),
              Text(
                label.toUpperCase(),  // Viết hoa toàn bộ
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                  letterSpacing: 1.0,  // Giãn cách chữ
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Nội dung
          Text(
            content,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,  // Line height
              color: AppDesignSystem.getTextColorPrimary(context),
            ),
          ),
        ],
      ),
    );
  }

  /// Xây dựng block gợi ý công việc (Recommended).
  ///
  /// Khác với _buildSectionBlock ở chỗ:
  /// - Hiển thị danh sách có đánh số thay vì đoạn văn
  /// - Mỗi item trên một dòng với số thứ tự
  ///
  /// [items]: Danh sách các gợi ý công việc (List<String>)
  /// [labelColor]: Màu xanh lá cho phần này
  Widget _buildRecommendedBlock({
    required BuildContext context,
    required List<String> items,
    required Color labelColor,
    required bool isDark,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDesignSystem.md),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.black.withValues(alpha: 0.2)
            : Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusMd),
        border: Border.all(color: labelColor.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Icon check + Label "TASK SUGGESTIONS"
          Row(
            children: [
              Icon(Icons.check_circle_outline, size: 14, color: labelColor),
              const SizedBox(width: 6),
              Text(
                'TASK SUGGESTIONS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: labelColor,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Danh sách gợi ý với số thứ tự
          ...items.asMap().entries.map((entry) {
            final idx = entry.key + 1;  // Số thứ tự (1-based)
            final taskText = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Số thứ tự in đậm
                  Text(
                    '$idx. ',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppDesignSystem.getTextColorSecondary(context),
                    ),
                  ),
                  // Nội dung gợi ý
                  Expanded(
                    child: Text(
                      taskText,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppDesignSystem.getTextColorPrimary(context),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
