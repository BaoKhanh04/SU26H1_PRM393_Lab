// ============================================================
// File: product_provider.dart
// Mô tả: Provider quản lý state danh sách sản phẩm (CRUD + filter nâng cao).
//
// State:
//   - _products: List<ProductModel> - danh sách từ server.
//   - _searchQuery: chuỗi tìm kiếm.
//   - _sortType: SortType enum.
//   - _category, _brand, _minPrice, _maxPrice, _inStockOnly: filter nâng cao.
//   - _isLoading: bool.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/database_service.dart';

/// SortType: enum cho các kiểu sort.
enum SortType {
  none,
  priceAsc,
  priceDesc,
  rating,
  newest,
}

extension SortTypeX on SortType {
  /// toApi: chuyển enum -> string backend hiểu.
  String? get apiValue {
    switch (this) {
      case SortType.priceAsc:
        return 'price_asc';
      case SortType.priceDesc:
        return 'price_desc';
      case SortType.rating:
        return 'rating';
      case SortType.newest:
        return 'newest';
      case SortType.none:
        return null;
    }
  }

  String get label {
    switch (this) {
      case SortType.none:
        return 'Mặc định';
      case SortType.priceAsc:
        return 'Giá tăng dần';
      case SortType.priceDesc:
        return 'Giá giảm dần';
      case SortType.rating:
        return 'Đánh giá cao';
      case SortType.newest:
        return 'Mới nhất';
    }
  }
}

class ProductProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<ProductModel> _products = [];
  String _searchQuery = '';
  SortType _sortType = SortType.none;

  // Filter nâng cao.
  String? _category;
  String? _brand;
  double? _minPrice;
  double? _maxPrice;
  bool _inStockOnly = false;

  bool _isLoading = false;

  List<ProductModel> get products {
    // Filter theo search query (client-side, để gõ tới đâu lọc tới đó).
    final filtered = _searchQuery.isEmpty
        ? List<ProductModel>.from(_products)
        : _products
            .where((p) =>
                p.name.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    // Sort (client-side dùng làm fallback khi server không sort).
    switch (_sortType) {
      case SortType.priceAsc:
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortType.priceDesc:
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortType.rating:
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case SortType.newest:
        // server sort, client không sort lại.
        break;
      case SortType.none:
        break;
    }
    return filtered;
  }

  bool get isLoading => _isLoading;
  SortType get sortType => _sortType;
  String get searchQuery => _searchQuery;
  String? get category => _category;
  String? get brand => _brand;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  bool get inStockOnly => _inStockOnly;

  /// allCategories: lấy danh sách category duy nhất từ _products (cho FilterSheet).
  List<String> get allCategories {
    return _products.map((p) => p.category).toSet().toList()..sort();
  }

  List<String> get allBrands {
    return _products.map((p) => p.brand).toSet().toList()..sort();
  }

  /// loadProducts: tải danh sách sản phẩm với filter + sort hiện tại.
  Future<void> loadProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await _databaseService.getProducts(
        keyword: _searchQuery.isNotEmpty ? _searchQuery : null,
        category: _category,
        brand: _brand,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        inStock: _inStockOnly ? true : null,
        sortType: _sortType.apiValue,
      );
    } catch (e) {
      debugPrint('Lỗi khi tải sản phẩm: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(ProductModel product) async {
    await _databaseService.addProduct(product);
    await loadProducts();
  }

  Future<void> updateProduct(ProductModel product) async {
    await _databaseService.updateProduct(product);
    await loadProducts();
  }

  Future<void> deleteProduct(String productId) async {
    await _databaseService.deleteProduct(productId);
    await loadProducts();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortType(SortType sortType) {
    _sortType = sortType;
    notifyListeners();
  }

  /// setFilters: cập nhật filter nâng cao + reload.
  void setFilters({
    String? category,
    String? brand,
    double? minPrice,
    double? maxPrice,
    bool inStockOnly = false,
  }) {
    _category = category;
    _brand = brand;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _inStockOnly = inStockOnly;
    notifyListeners();
  }

  void clearFilters() {
    _category = null;
    _brand = null;
    _minPrice = null;
    _maxPrice = null;
    _inStockOnly = false;
    notifyListeners();
  }
}