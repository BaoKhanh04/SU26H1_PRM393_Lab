// ============================================================
// File: order_provider.dart
// Mô tả: Provider quản lý đơn hàng + thống kê doanh thu.
// ============================================================

import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import '../models/revenue_chart_point.dart';
import '../services/database_service.dart';

class OrderProvider extends ChangeNotifier {
  final DatabaseService _databaseService = DatabaseService();

  List<OrderModel> _orders = [];
  bool _isLoading = false;

  /// _chartCache: cache dữ liệu biểu đồ (theo số ngày).
  List<RevenueChartPoint> _chartCache = [];
  int _chartDays = 30;

  // Public getters.
  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  List<RevenueChartPoint> get chartData => _chartCache;

  /// createOrder: tạo đơn hàng.
  Future<void> createOrder(
    List<CartItemModel> items,
    double totalPrice, {
    String? voucherCode,
    double discount = 0,
    double? finalTotal,
  }) async {
    await _databaseService.createOrder(
      items,
      totalPrice,
      voucherCode: voucherCode,
      discount: discount,
      finalTotal: finalTotal,
    );
    await loadOrders();
    // Refresh chart nếu có cache.
    if (_chartCache.isNotEmpty) {
      await loadRevenueChart(days: _chartDays);
    }
  }

  /// loadOrders: tải danh sách đơn hàng từ server.
  Future<void> loadOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      _orders = await _databaseService.getOrders();
    } catch (e) {
      debugPrint('Lỗi khi tải đơn hàng: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  /// loadRevenueChart: tải dữ liệu doanh thu từng ngày (mặc định 30 ngày).
  Future<void> loadRevenueChart({int days = 30}) async {
    _chartDays = days;
    try {
      _chartCache = await _databaseService.getRevenueChart(days: days);
      notifyListeners();
    } catch (e) {
      debugPrint('Lỗi loadRevenueChart: $e');
    }
  }

  // ============================================================
  // Client-side revenue calculation.
  // ============================================================

  double calculateTotalRevenue() =>
      _orders.fold(0.0, (sum, order) => sum + order.finalTotal);

  double calculateRevenueByDay(DateTime day) {
    return _orders
        .where((order) =>
            order.createdAt.year == day.year &&
            order.createdAt.month == day.month &&
            order.createdAt.day == day.day)
        .fold(0.0, (sum, order) => sum + order.finalTotal);
  }

  double calculateRevenueByMonth(int year, int month) {
    return _orders
        .where((order) =>
            order.createdAt.year == year && order.createdAt.month == month)
        .fold(0.0, (sum, order) => sum + order.finalTotal);
  }

  double calculateRevenueByYear(int year) {
    return _orders
        .where((order) => order.createdAt.year == year)
        .fold(0.0, (sum, order) => sum + order.finalTotal);
  }

  /// orderById: tìm 1 đơn hàng theo id (dùng cho OrderDetailScreen).
  OrderModel? orderById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> fetchRevenue({
    String? type,
    String? date,
    String? month,
    int? year,
  }) async {
    return await _databaseService.getRevenue(
      type: type,
      date: date,
      month: month,
      year: year,
    );
  }
}