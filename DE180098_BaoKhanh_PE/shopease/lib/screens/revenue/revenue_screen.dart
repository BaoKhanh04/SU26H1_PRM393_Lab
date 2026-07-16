// ============================================================
// File: revenue_screen.dart
// Mô tả: Màn hình doanh thu (Tab 2 trong HomeShell).
//
// Tính năng:
//   - Hiển thị tổng doanh thu lớn (Card gradient nổi bật).
//   - Filter chips ngang (All/Day/Month/Year) - pill style.
//   - Date picker button styled.
//   - Danh sách các đơn hàng đã đặt (compact cards).
//
// Style e-commerce pro:
//   - Hero card gradient (primary -> primaryDark), borderRadius 16, shadow.
//   - Số doanh thu lớn (32px, white, bold).
//   - Filter chips pill style.
//   - Date picker button styled.
//   - Order list: compact card, total price bên phải.
//
// Lưu ý: Tính doanh thu dùng hàm client-side trong OrderProvider
// (calculateTotalRevenue, calculateRevenueByDay/Month/Year).
// ============================================================

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/revenue_chart_point.dart';
import '../../providers/order_provider.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';

class RevenueScreen extends StatefulWidget {
  const RevenueScreen({super.key});

  @override
  State<RevenueScreen> createState() => _RevenueScreenState();
}

class _RevenueScreenState extends State<RevenueScreen> {
  String _filterType = 'all';
  DateTime _selectedDate = DateTime.now();
  DateTime _selectedMonth = DateTime.now();
  int _selectedYear = DateTime.now().year;
  int _chartDays = 14; // Số ngày hiển thị trên biểu đồ.

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final op = context.read<OrderProvider>();
      op.loadOrders();
      op.loadRevenueChart(days: _chartDays);
    });
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _pickMonth() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedMonth,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Chọn tháng',
    );
    if (pickedDate != null) {
      setState(() {
        _selectedMonth = pickedDate;
      });
    }
  }

  Future<void> _pickYear() async {
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Text('Chọn năm'),
        children: List.generate(
          DateTime.now().year - 2019,
          (index) => 2020 + index,
        )
            .map(
              (year) => SimpleDialogOption(
                onPressed: () => Navigator.pop(context, year),
                child: Text('$year'),
              ),
            )
            .toList(),
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedYear = picked;
      });
    }
  }

  double _calculateRevenue(OrderProvider orderProvider) {
    switch (_filterType) {
      case 'day':
        return orderProvider.calculateRevenueByDay(_selectedDate);
      case 'month':
        return orderProvider.calculateRevenueByMonth(
          _selectedMonth.year,
          _selectedMonth.month,
        );
      case 'year':
        return orderProvider.calculateRevenueByYear(_selectedYear);
      default:
        return orderProvider.calculateTotalRevenue();
    }
  }

  String _getFilterLabel() {
    switch (_filterType) {
      case 'day':
        return 'Ngày ${AppFormatters.formatDate(_selectedDate)}';
      case 'month':
        return 'Tháng ${_selectedMonth.month}/${_selectedMonth.year}';
      case 'year':
        return 'Năm $_selectedYear';
      default:
        return 'Tất cả';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        if (orderProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final revenue = _calculateRevenue(orderProvider);

        return RefreshIndicator(
          onRefresh: () => orderProvider.loadOrders(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ============================================================
                // Hero card gradient doanh thu.
                // ============================================================
                Container(
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _getFilterLabel(),
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        AppFormatters.formatPrice(revenue),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tổng doanh thu',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${orderProvider.orders.length} đơn hàng',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withValues(alpha: 0.95),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ============================================================
                // Filter chips pill style.
                // ============================================================
                const Text(
                  'Lọc doanh thu:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('all', 'Tất cả'),
                      const SizedBox(width: 8),
                      _buildFilterChip('day', 'Theo ngày'),
                      const SizedBox(width: 8),
                      _buildFilterChip('month', 'Theo tháng'),
                      const SizedBox(width: 8),
                      _buildFilterChip('year', 'Theo năm'),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                // Date picker button (conditional).
                if (_filterType == 'day')
                  _DatePickerButton(
                    icon: Icons.calendar_today,
                    label: AppFormatters.formatDate(_selectedDate),
                    onTap: _pickDate,
                  ),
                if (_filterType == 'month')
                  _DatePickerButton(
                    icon: Icons.calendar_view_month,
                    label:
                        'Tháng ${_selectedMonth.month}/${_selectedMonth.year}',
                    onTap: _pickMonth,
                  ),
                if (_filterType == 'year')
                  _DatePickerButton(
                    icon: Icons.calendar_today,
                    label: 'Năm $_selectedYear',
                    onTap: _pickYear,
                  ),
                const SizedBox(height: 24),

                // ============================================================
                // Biểu đồ doanh thu (Bar chart).
                // ============================================================
                _ChartSection(
                  days: _chartDays,
                  onDaysChanged: (d) {
                    setState(() => _chartDays = d);
                    context.read<OrderProvider>().loadRevenueChart(days: d);
                  },
                ),
                const SizedBox(height: 24),

                // ============================================================
                // Danh sách đơn hàng.
                // ============================================================
                const Text(
                  'Lịch sử đơn hàng:',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                if (orderProvider.orders.isEmpty)
                  _EmptyOrders()
                else
                  ...orderProvider.orders.map(
                    (order) => _OrderCard(order: order),
                  ),
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _filterType == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterType = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.primaryGradient : null,
          color: isSelected ? null : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? null
              : Border.all(color: AppColors.border),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _DatePickerButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _DatePickerButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.secondary,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primaryDark),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 16,
              color: AppColors.primaryDark,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final dynamic order;

  const _OrderCard({required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Avatar/trạng thái.
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.receipt_long_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            // Thông tin.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order.items.length} sản phẩm',
                    style: AppTextStyles.h4.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    AppFormatters.formatDateTime(order.createdAt),
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            // Tổng tiền.
            Text(
              AppFormatters.formatPrice(order.totalPrice),
              style: AppTextStyles.price.copyWith(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 48,
            color: AppColors.textHint,
          ),
          const SizedBox(height: 12),
          Text(
            'Chưa có đơn hàng nào',
            style: AppTextStyles.subtitle.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/// _ChartSection: biểu đồ doanh thu dạng bar chart với fl_chart.
//
// Hiển thị:
//   - Tiêu đề + chọn số ngày (7/14/30).
//   - Bar chart với mỗi bar là 1 ngày, chiều cao = doanh thu.
//   - Touch vào bar -> tooltip hiển thị ngày + doanh thu.
class _ChartSection extends StatelessWidget {
  final int days;
  final ValueChanged<int> onDaysChanged;

  const _ChartSection({required this.days, required this.onDaysChanged});

  @override
  Widget build(BuildContext context) {
    final chart = context.watch<OrderProvider>().chartData;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Biểu đồ doanh thu',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              _ChartRangeSelector(
                value: days,
                onChanged: onDaysChanged,
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: chart.isEmpty
                ? const Center(
                    child: Text(
                      'Chưa có dữ liệu biểu đồ.\n'
                      'Hãy tạo vài đơn hàng rồi kéo xuống để làm mới.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : _buildBarChart(chart),
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart(List<RevenueChartPoint> data) {
    final maxY = data.fold<double>(
      0,
      (max, p) => p.revenue > max ? p.revenue : max,
    );
    // Tránh chia cho 0 khi maxY = 0 (chưa có đơn nào) -> hiện placeholder
    // thay vì vẽ chart trống trơn khó hiểu.
    if (maxY <= 0) {
      return const Center(
        child: Text(
          'Chưa có doanh thu trong khoảng này',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    final niceMaxY = maxY * 1.2;

    // Chỉ hiển thị 1 vài label trên trục X (không hiển thị hết).
    final step = (data.length / 5).ceil().clamp(1, 30);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: niceMaxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
            dashArray: const [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx < 0 || idx >= data.length) return const SizedBox();
                if (idx % step != 0 && idx != data.length - 1) {
                  return const SizedBox();
                }
                // Lấy phần "dd" từ YYYY-MM-DD.
                final parts = data[idx].date.split('-');
                if (parts.length != 3) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '${parts[2]}/${parts[1]}',
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: niceMaxY / 4,
              getTitlesWidget: (value, meta) {
                if (value == 0) return const SizedBox();
                return Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    _shortMoney(value),
                    style: const TextStyle(
                      fontSize: 9,
                      color: AppColors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.primaryDark,
            tooltipRoundedRadius: 8,
            getTooltipItem: (group, gi, rod, ry) {
              final point = data[group.x];
              return BarTooltipItem(
                '${point.date}\n',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(
                    text: AppFormatters.formatPrice(point.revenue),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        barGroups: List.generate(data.length, (i) {
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: data[i].revenue,
                color: AppColors.primary,
                width: 6,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(3),
                ),
                backDrawRodData: BackgroundBarChartRodData(
                  show: true,
                  toY: niceMaxY,
                  color: AppColors.background,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  /// _shortMoney: rút gọn số tiền cho trục Y (vd: 1.5tr, 200k).
  String _shortMoney(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}tỷ';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}tr';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }
}

/// _ChartRangeSelector: chọn khoảng ngày cho biểu đồ (7 / 14 / 30).
class _ChartRangeSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  const _ChartRangeSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      style: ButtonStyle(
        visualDensity: VisualDensity.compact,
        textStyle: WidgetStateProperty.all(const TextStyle(fontSize: 11)),
      ),
      segments: const [
        ButtonSegment(value: 7, label: Text('7 ngày')),
        ButtonSegment(value: 14, label: Text('14 ngày')),
        ButtonSegment(value: 30, label: Text('30 ngày')),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
      showSelectedIcon: false,
    );
  }
}
