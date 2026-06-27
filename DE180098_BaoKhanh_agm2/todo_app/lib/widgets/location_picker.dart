import 'package:flutter/material.dart';
import 'package:todo_app/services/location_service.dart';
import 'package:todo_app/core/theme/app_design_system.dart';

/// Widget bottom sheet cho phép người dùng chọn địa điểm (thành phố)
/// để hiển thị thời tiết và lời khuyên AI phù hợp với vị trí
/// Hỗ trợ tìm kiếm thành phố, chọn từ danh sách có sẵn, hoặc sử dụng GPS
class LocationPickerSheet extends StatefulWidget {
  /// Vị trí hiện tại đang được chọn (để highlight trong danh sách)
  final CachedLocation? currentLocation;

  const LocationPickerSheet({super.key, this.currentLocation});

  @override
  State<LocationPickerSheet> createState() => _LocationPickerSheetState();
}

/// State của LocationPickerSheet - quản lý tìm kiếm và chọn vị trí
class _LocationPickerSheetState extends State<LocationPickerSheet> {
  /// Controller cho ô tìm kiếm
  final _searchController = TextEditingController();
  /// FocusNode để tự động focus vào ô tìm kiếm khi mở sheet
  final _focusNode = FocusNode();
  /// Từ khóa tìm kiếm hiện tại
  String _query = '';

  /// Tự động focus vào ô tìm kiếm khi widget được build
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  /// Giải phóng bộ nhớ khi widget bị hủy
  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Lọc danh sách thành phố có sẵn theo từ khóa tìm kiếm
  /// Nếu không có từ khóa, trả về toàn bộ danh sách
  List<CachedLocation> get _filteredPresets {
    final presets = LocationService.presetCities;
    if (_query.isEmpty) return presets;
    final q = _query.toLowerCase();
    return presets.where((c) => c.city.toLowerCase().contains(q)).toList();
  }

  /// Xử lý khi người dùng chọn một vị trí
  /// Đóng bottom sheet và trả về vị trí đã chọn
  void _selectLocation(CachedLocation location) {
    Navigator.of(context).pop(location);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Thanh kéo để đóng sheet
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: isDark ? Colors.white24 : Colors.black12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          /// Tiêu đề và mô tả
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chọn địa điểm',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppDesignSystem.getTextColorPrimary(context),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Chọn thành phố để nhận thời tiết và lời khuyên AI phù hợp.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppDesignSystem.getTextColorSecondary(context),
                  ),
                ),
              ],
            ),
          ),

          /// Ô tìm kiếm thành phố
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _searchController,
              focusNode: _focusNode,
              onChanged: (v) => setState(() => _query = v),
              style: TextStyle(
                fontSize: 14,
                color: AppDesignSystem.getTextColorPrimary(context),
              ),
              decoration: InputDecoration(
                hintText: 'Tìm kiếm thành phố...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          /// Nút sử dụng vị trí GPS hiện tại
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                  /// Hiển thị dialog loading trong khi lấy vị trí GPS
                  final self = this;
                  showDialog(
                    context: self.context,
                    barrierDismissible: false,
                    builder: (dialogCtx) => const _LoadingLocationDialog(),
                  );
                  /// Gọi service để lấy vị trí GPS
                  final locationService = LocationService.instance;
                  final loc = await locationService.refreshLocation();
                  if (self.mounted) {
                    Navigator.of(self.context).pop(); // Đóng dialog loading
                    Navigator.of(self.context).pop(loc); // Trả về kết quả
                  }
                },
                icon: const Icon(Icons.my_location, size: 18),
                label: const Text('Sử dụng vị trí hiện tại (GPS)'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: BorderSide(color: primaryColor.withValues(alpha: 0.4)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          /// Danh sách các thành phố có sẵn
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              itemCount: _filteredPresets.length,
              itemBuilder: (context, index) {
                final loc = _filteredPresets[index];
                /// Kiểm tra xem vị trí này có phải là vị trí đang được chọn không
                final isSelected = widget.currentLocation != null &&
                    (loc.latitude - widget.currentLocation!.latitude).abs() < 0.05 &&
                    (loc.longitude - widget.currentLocation!.longitude).abs() < 0.05;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: isSelected
                          ? BorderSide(color: primaryColor, width: 1.5)
                          : BorderSide.none,
                    ),
                    tileColor: isSelected
                        ? primaryColor.withValues(alpha: 0.08)
                        : (isDark
                            ? Colors.white.withValues(alpha: 0.04)
                            : Colors.black.withValues(alpha: 0.02)),
                    leading: Icon(
                      Icons.location_city,
                      size: 20,
                      color: isSelected
                          ? primaryColor
                          : AppDesignSystem.getTextColorSecondary(context),
                    ),
                    title: Text(
                      loc.city,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: AppDesignSystem.getTextColorPrimary(context),
                      ),
                    ),
                    subtitle: Text(
                      '${loc.latitude.toStringAsFixed(2)}, ${loc.longitude.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppDesignSystem.getTextColorSecondary(context),
                      ),
                    ),
                    trailing: isSelected
                        ? Icon(Icons.check_circle, color: primaryColor, size: 20)
                        : null,
                    onTap: () => _selectLocation(loc),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Dialog hiển thị trạng thái đang lấy vị trí GPS
class _LoadingLocationDialog extends StatelessWidget {
  const _LoadingLocationDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Row(
        children: [
          const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 16),
          const Text('Đang lấy vị trí GPS...'),
        ],
      ),
    );
  }
}
