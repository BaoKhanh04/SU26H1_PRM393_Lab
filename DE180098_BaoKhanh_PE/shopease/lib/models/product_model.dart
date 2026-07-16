// ============================================================
// File: product_model.dart
// Mô tả: Model biểu diễn sản phẩm trong cửa hàng ShopEase.
//
// Mỗi ProductModel là một sản phẩm (laptop, bàn phím cơ, tai nghe, ...).
// Đồng bộ với schema Product trong backend Node.js.
// ============================================================

class ProductModel {
  /// id: mã định danh duy nhất, lấy từ MongoDB `_id` (ObjectId).
  final String id;

  /// name: tên sản phẩm.
  final String name;

  /// description: mô tả chi tiết.
  final String description;

  /// price: giá bán (VNĐ). Dùng double cho phép giá 15.5tr,...
  final double price;

  /// imageUrl: URL hình ảnh sản phẩm.
  final String imageUrl;

  /// category: phân loại (vd: "Laptop", "Bàn phím").
  final String category;

  /// brand: thương hiệu (vd: "ASUS", "Apple").
  final String brand;

  /// rating: đánh giá trung bình 1-5 sao.
  final double rating;

  /// reviewCount: tổng số review.
  final int reviewCount;

  /// salePrice: giá khuyến mãi (null = không giảm).
  final double? salePrice;

  /// soldCount: đã bán bao nhiêu cái.
  final int soldCount;

  /// inStock: còn hàng không.
  final bool inStock;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.category = 'Chung',
    this.brand = 'Khác',
    this.rating = 4.5,
    this.reviewCount = 0,
    this.salePrice,
    this.soldCount = 0,
    this.inStock = true,
  });

  /// fromMap: tạo ProductModel từ JSON backend trả về.
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: (map['_id'] ?? map['id']).toString(),
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      price: ((map['price'] as num?) ?? 0).toDouble(),
      imageUrl: (map['imageUrl'] ??
              'https://via.placeholder.com/300x200.png?text=No+Image')
          .toString(),
      category: (map['category'] ?? 'Chung').toString(),
      brand: (map['brand'] ?? 'Khác').toString(),
      rating: ((map['rating'] as num?) ?? 4.5).toDouble(),
      reviewCount: ((map['reviewCount'] as num?) ?? 0).toInt(),
      salePrice: (map['salePrice'] as num?)?.toDouble(),
      soldCount: ((map['soldCount'] as num?) ?? 0).toInt(),
      inStock: (map['inStock'] ?? true) as bool,
    );
  }

  /// toMap: chuyển ProductModel thành JSON để gửi lên API (POST/PUT).
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'brand': brand,
      if (salePrice != null) 'salePrice': salePrice,
      'inStock': inStock,
    };
  }

  /// hasDiscount: true nếu đang có giá sale < price.
  bool get hasDiscount => salePrice != null && salePrice! < price;

  /// finalPrice: giá thực tế user phải trả (salePrice nếu có, ngược lại price).
  double get finalPrice => hasDiscount ? salePrice! : price;

  /// copyWith: tạo bản sao với 1 số field thay đổi.
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    String? category,
    String? brand,
    double? rating,
    int? reviewCount,
    double? salePrice,
    int? soldCount,
    bool? inStock,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      salePrice: salePrice ?? this.salePrice,
      soldCount: soldCount ?? this.soldCount,
      inStock: inStock ?? this.inStock,
    );
  }
}