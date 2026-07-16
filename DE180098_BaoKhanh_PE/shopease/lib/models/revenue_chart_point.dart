// ============================================================
// File: revenue_chart_point.dart
// Mô tả: 1 điểm dữ liệu trên biểu đồ doanh thu.
// ============================================================

class RevenueChartPoint {
  /// date: ngày dạng 'YYYY-MM-DD'.
  final String date;

  /// revenue: doanh thu trong ngày.
  final double revenue;

  /// orderCount: số đơn trong ngày.
  final int orderCount;

  RevenueChartPoint({
    required this.date,
    required this.revenue,
    required this.orderCount,
  });

  factory RevenueChartPoint.fromMap(Map<String, dynamic> map) {
    return RevenueChartPoint(
      date: (map['date'] ?? '').toString(),
      revenue: ((map['revenue'] as num?) ?? 0).toDouble(),
      orderCount: ((map['orderCount'] as num?) ?? 0).toInt(),
    );
  }
}