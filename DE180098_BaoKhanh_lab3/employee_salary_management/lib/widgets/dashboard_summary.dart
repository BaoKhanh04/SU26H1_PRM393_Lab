import 'package:flutter/material.dart';
import '../controllers/employee_controller.dart';

class DashboardSummary extends StatelessWidget {
  final EmployeeController controller;

  const DashboardSummary({super.key, required this.controller});

  // Simple currency formatter for VND
  String _formatVND(double amount) {
    String value = amount.toStringAsFixed(0);
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String Function(Match) matchFunc = (Match match) => '${match[1]}.';
    return '${value.replaceAllMapped(reg, matchFunc)} ₫';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final totalEmployees = controller.allEmployees.length;
    final totalGross = controller.totalGrossPayroll;
    final totalTax = controller.totalTaxCollected;
    final totalNet = controller.totalNetPayroll;

    // Card style options
    final cardColor = isDark ? Colors.grey[900]! : Colors.white;

    return LayoutBuilder(
      builder: (context, constraints) {
        // Handle responsive grid column count based on available width
        final crossAxisCount = constraints.maxWidth > 900
            ? 4
            : constraints.maxWidth > 600
                ? 2
                : 1;

        final double childAspectRatio = constraints.maxWidth > 900
            ? 2.0
            : constraints.maxWidth > 600
                ? 2.2
                : 2.6;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: childAspectRatio,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _buildStatCard(
              title: 'Total Employees',
              value: totalEmployees.toString(),
              subtitle: 'Active members',
              icon: Icons.people_alt_rounded,
              gradientColors: [theme.colorScheme.primary, theme.colorScheme.secondary],
              textColor: Colors.white,
            ),
            _buildStatCard(
              title: 'Gross Payroll',
              value: _formatVND(totalGross),
              subtitle: 'Before tax deductions',
              icon: Icons.account_balance_wallet_rounded,
              gradientColors: [Colors.indigo.shade600, Colors.blue.shade500],
              textColor: Colors.white,
            ),
            _buildStatCard(
              title: 'Total Income Tax',
              value: _formatVND(totalTax),
              subtitle: 'To be withheld',
              icon: Icons.receipt_long_rounded,
              gradientColors: [Colors.orange.shade700, Colors.amber.shade600],
              textColor: Colors.white,
            ),
            _buildStatCard(
              title: 'Net Payroll',
              value: _formatVND(totalNet),
              subtitle: 'Actual paid amount',
              icon: Icons.payments_rounded,
              gradientColors: [Colors.teal.shade600, const Color(0xFF10B981)],
              textColor: Colors.white,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required Color textColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: gradientColors[0].withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background decorative icon
          Positioned(
            right: -10,
            bottom: -10,
            child: Icon(
              icon,
              size: 90,
              color: Colors.white.withOpacity(0.15),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: textColor.withOpacity(0.85),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Icon(
                      icon,
                      color: textColor.withOpacity(0.9),
                      size: 18,
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: textColor.withOpacity(0.75),
                        fontSize: 10,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
