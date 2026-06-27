import 'package:flutter/material.dart';
import 'package:todo_app/models/weather_model.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// Widget thẻ thời tiết - hiển thị thông tin thời tiết hiện tại của một thành phố
/// Bao gồm: nhiệt độ, tình trạng thời tiết, độ ẩm, tốc độ gió, chỉ số UV
/// Và lời khuyên về hoạt động ngoài trời dựa trên thời tiết
/// Có thanh accent màu bên trái thể hiện màu sắc của thời tiết
class WeatherCard extends StatelessWidget {
  /// Dữ liệu thời tiết cần hiển thị
  final WeatherModel weather;
  /// Tên thành phố
  final String city;
  /// Callback khi nhấn nút làm mới thời tiết
  final VoidCallback onRefresh;
  /// Callback khi nhấn nút thay đổi vị trí
  final VoidCallback? onChangeLocation;
  /// Trạng thái đang tải dữ liệu
  final bool isLoading;

  const WeatherCard({
    super.key,
    required this.weather,
    required this.city,
    required this.onRefresh,
    this.onChangeLocation,
    this.isLoading = false,
  });

  /// Dịch tình trạng thời tiết sang tiếng Việt
  String _translateCondition(String condition) {
    switch (condition) {
      case 'Sunny':
        return 'Nắng';
      case 'Clear':
        return 'Trời quang';
      case 'Cloudy':
        return 'Nhiều mây';
      case 'Foggy':
        return 'Sương mù';
      case 'Drizzle':
        return 'Mưa phùn';
      case 'Rainy':
        return 'Mưa';
      case 'Stormy':
        return 'Bão';
      case 'Snowy':
        return 'Tuyết';
      default:
        return condition;
    }
  }

  /// Dịch mức UV sang tiếng Việt
  String _translateUvLevel(String level) {
    switch (level) {
      case 'Low':
        return 'Thấp';
      case 'Moderate':
        return 'Trung bình';
      case 'High':
        return 'Cao';
      case 'Very High':
        return 'Rất cao';
      case 'Extreme':
        return 'Cực độ';
      default:
        return level;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    /// Màu sắc đặc trưng cho thời tiết hiện tại
    final weatherColor = weather.weatherColor;
    
    /// Background card với màu nhạt pha trộn theo thời tiết để giảm chói
    final cardBg = AppDesignSystem.getCardBackground(context);
    final blendedColor = Color.alphaBlend(
      weatherColor.withValues(alpha: isDark ? 0.08 : 0.04),
      cardBg,
    );
    final gradients = [cardBg, blendedColor];
    
    /// Màu văn bản chuẩn hệ thống để giảm mỏi mắt
    final textPrimaryColor = AppDesignSystem.getTextColorPrimary(context);
    final textSecondaryColor = AppDesignSystem.getTextColorSecondary(context);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradients,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          )
        ],
        border: Border.all(
          color: weatherColor.withValues(alpha: isDark ? 0.15 : 0.08),
          width: 1.0,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDesignSystem.radiusLg - 1.0),
        child: Material(
          color: Colors.transparent,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                /// Thanh accent bên trái thể hiện màu thời tiết
                Container(
                  width: 5,
                  color: weatherColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppDesignSystem.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// Header - tên thành phố (có thể nhấn để đổi vị trí)
                        InkWell(
                          onTap: onChangeLocation,
                          borderRadius: BorderRadius.circular(20),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: weatherColor.withValues(alpha: 0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.location_on, size: 16, color: weatherColor),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  city,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimaryColor,
                                  ),
                                ),
                                if (onChangeLocation != null) ...[
                                  const SizedBox(width: 6),
                                  Icon(Icons.edit_location_alt_outlined, size: 16, color: weatherColor),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        
                        /// Hàng hiển thị nhiệt độ và tình trạng thời tiết
                        Row(
                          children: [
                            /// Icon thời tiết
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: weatherColor.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                weather.weatherIcon,
                                size: 34,
                                color: weatherColor,
                              ),
                            ),
                            const SizedBox(width: 18),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// Nhiệt độ
                                Text(
                                  '${weather.temperature.toStringAsFixed(1)}°C',
                                  style: TextStyle(
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimaryColor,
                                    letterSpacing: -1,
                                  ),
                                ),
                                /// Tình trạng thời tiết viết hoa
                                Text(
                                  _translateCondition(weather.condition).toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: textSecondaryColor,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),

                        /// Đường phân cách
                        Container(
                          height: 1,
                          color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.05),
                        ),
                        const SizedBox(height: 18),
                        
                        /// Lưới 2x2 hiển thị các chi tiết thời tiết
                        Row(
                          children: [
                            /// Ô độ ẩm
                            Expanded(
                              child: _buildDetailCell(
                                context,
                                Icons.water_drop_outlined,
                                'Độ ẩm',
                                '${weather.humidity}%',
                                weatherColor,
                                textPrimaryColor,
                                textSecondaryColor,
                                isDark,
                              ),
                            ),
                            const SizedBox(width: AppDesignSystem.md),
                            /// Ô tốc độ gió
                            Expanded(
                              child: _buildDetailCell(
                                context,
                                Icons.air_outlined,
                                'Tốc độ gió',
                                '${weather.windSpeed.toStringAsFixed(1)} km/h',
                                weatherColor,
                                textPrimaryColor,
                                textSecondaryColor,
                                isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDesignSystem.md),
                        Row(
                          children: [
                            /// Ô chỉ số UV
                            Expanded(
                              child: _buildDetailCell(
                                context,
                                Icons.wb_sunny_outlined,
                                'Chỉ số UV',
                                '${weather.uvIndex} (${_translateUvLevel(weather.uvLevel)})',
                                weatherColor,
                                textPrimaryColor,
                                textSecondaryColor,
                                isDark,
                              ),
                            ),
                            const SizedBox(width: AppDesignSystem.md),
                            /// Ô lời khuyên ngoài trời
                            Expanded(
                              child: _buildDetailCell(
                                context,
                                Icons.explore_outlined,
                                'Hoạt động ngoài trời',
                                weather.outdoorCondition,
                                weatherColor,
                                textPrimaryColor,
                                textSecondaryColor,
                                isDark,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Xây dựng một ô chi tiết trong lưới thông tin thời tiết
  /// [icon] - Icon của chi tiết
  /// [label] - Nhãn tiếng Việt
  /// [value] - Giá trị hiển thị
  /// [accentColor] - Màu accent cho icon
  /// [textPrimary] - Màu văn bản chính
  /// [textSecondary] - Màu văn bản phụ
  /// [isDark] - Có đang ở chế độ tối không
  Widget _buildDetailCell(
    BuildContext context,
    IconData icon,
    String label,
    String value,
    Color accentColor,
    Color textPrimary,
    Color textSecondary,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.black.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.black.withValues(alpha: 0.04),
          width: 1.0,
        ),
      ),
      child: Row(
        children: [
          /// Container chứa icon với background màu nhạt
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14, color: accentColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Nhãn mô tả
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                /// Giá trị - hiển thị tối đa 2 dòng
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
