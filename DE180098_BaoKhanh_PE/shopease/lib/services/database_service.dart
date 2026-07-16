// ============================================================
// File: database_service.dart
// Mô tả: Service giao tiếp với backend REST API (Node.js + MongoDB).
//
// DatabaseService chuyển các lệnh từ Flutter thành HTTP request.
// Bao gồm: Products, Orders, Reviews, Favorites.
// ============================================================

import '../constants/api_constants.dart';
import '../models/product_model.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/review_model.dart';
import '../models/revenue_chart_point.dart';
import 'api_client.dart';

class DatabaseService {
  final ApiClient _client = ApiClient.instance;

  // ============================================================
  // PRODUCTS
  // ============================================================

  /// getProducts: lấy danh sách sản phẩm với filter nâng cao.
  ///
  /// [keyword]: tìm theo tên.
  /// [category]: lọc theo danh mục (vd: "Laptop").
  /// [brand]: lọc theo brand (vd: "Apple").
  /// [minPrice] / [maxPrice]: khoảng giá.
  /// [inStock]: chỉ lấy còn hàng.
  /// [sortType]: 'price_asc' / 'price_desc' / 'rating' / 'newest'.
  Future<List<ProductModel>> getProducts({
    String? keyword,
    String? category,
    String? brand,
    double? minPrice,
    double? maxPrice,
    bool? inStock,
    String? sortType,
  }) async {
    final queryParams = <String, String>{};
    if (keyword != null && keyword.isNotEmpty) queryParams['q'] = keyword;
    if (category != null && category.isNotEmpty) queryParams['category'] = category;
    if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
    if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
    if (inStock != null) queryParams['inStock'] = inStock.toString();
    if (sortType != null && sortType != 'none') {
      queryParams['sort'] = sortType;
    }

    String endpoint = ApiConstants.products;
    if (queryParams.isNotEmpty) {
      final query = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      endpoint = '$endpoint?$query';
    }

    final response = await _client.get(endpoint);
    final products = (response['data']['products'] as List<dynamic>)
        .map((item) => ProductModel.fromMap(item as Map<String, dynamic>))
        .toList();
    return products;
  }

  Future<ProductModel> addProduct(ProductModel product) async {
    final response = await _client.post(
      ApiConstants.products,
      product.toMap(),
    );
    return ProductModel.fromMap(
      response['data']['product'] as Map<String, dynamic>,
    );
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    final response = await _client.put(
      '${ApiConstants.products}/${product.id}',
      product.toMap(),
    );
    return ProductModel.fromMap(
      response['data']['product'] as Map<String, dynamic>,
    );
  }

  Future<void> deleteProduct(String productId) async {
    await _client.delete('${ApiConstants.products}/$productId');
  }

  // ============================================================
  // ORDERS
  // ============================================================

  Future<OrderModel> createOrder(
    List<CartItemModel> items,
    double totalPrice, {
    String? voucherCode,
    double discount = 0,
    double? finalTotal,
  }) async {
    final itemsJson = items
        .map((item) => {
              'productId': item.product.id,
              'name': item.product.name,
              'description': item.product.description,
              'price': item.product.price,
              'imageUrl': item.product.imageUrl,
              'quantity': item.quantity,
              'subtotal': item.subtotal,
            })
        .toList();

    final body = {
      'items': itemsJson,
      'totalPrice': totalPrice,
      'discount': discount,
      'finalTotal': finalTotal ?? (totalPrice - discount),
      if (voucherCode != null) 'voucherCode': voucherCode,
    };

    final response = await _client.post(ApiConstants.orders, body);
    return OrderModel.fromMap(
      response['data']['order'] as Map<String, dynamic>,
    );
  }

  Future<List<OrderModel>> getOrders() async {
    final response = await _client.get(ApiConstants.orders);
    final orders = (response['data']['orders'] as List<dynamic>)
        .map((item) => OrderModel.fromMap(item as Map<String, dynamic>))
        .toList();
    return orders;
  }

  Future<Map<String, dynamic>> getRevenue({
    String? type,
    String? date,
    String? month,
    int? year,
  }) async {
    final queryParams = <String, String>{};
    if (type != null) queryParams['type'] = type;
    if (date != null) queryParams['date'] = date;
    if (month != null) queryParams['month'] = month;
    if (year != null) queryParams['year'] = year.toString();

    String endpoint = ApiConstants.revenue;
    if (queryParams.isNotEmpty) {
      final query = queryParams.entries
          .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
          .join('&');
      endpoint = '$endpoint?$query';
    }
    final response = await _client.get(endpoint);
    return response['data'] as Map<String, dynamic>;
  }

  /// getRevenueChart: lấy dữ liệu doanh thu từng ngày trong `days` ngày.
  Future<List<RevenueChartPoint>> getRevenueChart({int days = 30}) async {
    final response = await _client.get('${ApiConstants.revenueChart}?days=$days');
    final list = (response['data']['chart'] as List<dynamic>)
        .map((item) => RevenueChartPoint.fromMap(item as Map<String, dynamic>))
        .toList();
    return list;
  }

  // ============================================================
  // REVIEWS
  // ============================================================

  /// createReview: gửi đánh giá mới.
  Future<ReviewModel> createReview({
    required String productId,
    required int rating,
    String comment = '',
  }) async {
    final response = await _client.post(ApiConstants.reviews, {
      'productId': productId,
      'rating': rating,
      'comment': comment,
    });
    return ReviewModel.fromMap(
      response['data']['review'] as Map<String, dynamic>,
    );
  }

  Future<List<ReviewModel>> getProductReviews(String productId) async {
    final response =
        await _client.get('${ApiConstants.reviews}?productId=$productId');
    final list = (response['data']['reviews'] as List<dynamic>)
        .map((item) => ReviewModel.fromMap(item as Map<String, dynamic>))
        .toList();
    return list;
  }

  Future<void> deleteReview(String reviewId) async {
    await _client.delete('${ApiConstants.reviews}/$reviewId');
  }

  // ============================================================
  // FAVORITES
  // ============================================================

  Future<List<ProductModel>> getFavorites() async {
    final response = await _client.get(ApiConstants.favorites);
    final list = (response['data']['favorites'] as List<dynamic>)
        .map((item) => ProductModel.fromMap(item as Map<String, dynamic>))
        .toList();
    return list;
  }

  Future<void> addFavorite(String productId) async {
    await _client.post(ApiConstants.favorites, {'productId': productId});
  }

  Future<void> removeFavorite(String productId) async {
    await _client.delete('${ApiConstants.favorites}/$productId');
  }

  Future<bool> checkFavorite(String productId) async {
    final response = await _client
        .get('${ApiConstants.favoriteCheck}/$productId');
    return (response['data']['isFavorite'] ?? false) as bool;
  }
}