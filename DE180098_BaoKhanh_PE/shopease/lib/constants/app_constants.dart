// ============================================================
// File: app_constants.dart
// Mô tả: Hằng số dùng chung trong toàn bộ ứng dụng.
//
// Tách riêng để dễ bảo trì, không cần sửa nhiều file khi cần đổi.
// ============================================================

class AppConstants {
  /// appName: tên app hiển thị trên AppBar.
  static const String appName = 'ShopEase';

  /// defaultImageUrl: ảnh placeholder khi sản phẩm chưa có URL.
  static const String defaultImageUrl =
      'https://via.placeholder.com/300x200.png?text=No+Image';

  /// sampleImages: danh sách ảnh mẫu để user chọn khi thêm sản phẩm.
  /// picsum.photos cung cấp ảnh ngẫu nhiên miễn phí.
  static const List<String> sampleImages = [
    'https://picsum.photos/seed/shopease1/400/300',
    'https://picsum.photos/seed/shopease2/400/300',
    'https://picsum.photos/seed/shopease3/400/300',
    'https://picsum.photos/seed/shopease4/400/300',
    'https://picsum.photos/seed/shopease5/400/300',
    'https://picsum.photos/seed/shopease6/400/300',
  ];
}