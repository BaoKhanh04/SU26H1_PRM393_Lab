import 'package:flutter/material.dart';
import 'models/employee.dart';
import 'controllers/employee_controller.dart';
import 'widgets/employee_form_dialog.dart';
import 'widgets/dashboard_summary.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Global theme mode toggle
  ThemeMode _themeMode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Employee Salary Management',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.light,
        ),
        fontFamily: 'Outfit',
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
        fontFamily: 'Outfit',
      ),
      home: EmployeeDashboardPage(
        onToggleTheme: _toggleTheme,
        isDark: _themeMode == ThemeMode.dark,
      ),
    );
  }
}

class EmployeeDashboardPage extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;

  const EmployeeDashboardPage({
    super.key,
    required this.onToggleTheme,
    required this.isDark,
  });

  @override
  State<EmployeeDashboardPage> createState() => _EmployeeDashboardPageState();
}

class _EmployeeDashboardPageState extends State<EmployeeDashboardPage> {
  final EmployeeController _controller = EmployeeController();
  int _currentTab = 0;

  // Controllers for income filter inputs
  final _minIncomeController = TextEditingController();
  final _maxIncomeController = TextEditingController();

  // Flag to toggle advanced filters visibility
  bool _showFilters = false;

  @override
  void dispose() {
    _minIncomeController.dispose();
    _maxIncomeController.dispose();
    super.dispose();
  }

  // VND Currency Formatter
  String _formatVND(double amount) {
    String value = amount.toStringAsFixed(0);
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String Function(Match) matchFunc = (Match match) => '${match[1]}.';
    return '${value.replaceAllMapped(reg, matchFunc)} ₫';
  }

  // Helper to trigger employee form
  Future<void> _openEmployeeForm({Employee? employee}) async {
    final existingIds = _controller.allEmployees
        .where((emp) => employee == null || emp.id != employee.id)
        .map((emp) => emp.id)
        .toList();

    final result = await showDialog<Employee>(
      context: context,
      barrierDismissible: false,
      builder: (context) => EmployeeFormDialog(
        employee: employee,
        existingIds: existingIds,
      ),
    );

    if (result != null) {
      if (employee == null) {
        // Create Mode
        final success = _controller.addEmployee(result);
        if (success) {
          _showSnackbar('Employee added successfully', Colors.green);
        } else {
          _showSnackbar('Failed to add employee (Duplicate ID)', Colors.red);
        }
      } else {
        // Edit Mode
        final success = _controller.updateEmployee(employee.id, result);
        if (success) {
          _showSnackbar('Employee updated successfully', Colors.green);
        } else {
          _showSnackbar('Failed to update employee', Colors.red);
        }
      }
    }
  }

  // Confirm delete dialog
  Future<void> _confirmDelete(Employee employee) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete ${employee.name} (${employee.id})?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final success = _controller.deleteEmployee(employee.id);
      if (success) {
        _showSnackbar('Employee deleted successfully', Colors.orange);
      }
    }
  }

  void _showSnackbar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _applyIncomeFilters() {
    final min = double.tryParse(_minIncomeController.text.trim());
    final max = double.tryParse(_maxIncomeController.text.trim());
    _controller.setIncomeRange(min, max);
  }

  void _clearIncomeFilters() {
    _minIncomeController.clear();
    _maxIncomeController.clear();
    _controller.setIncomeRange(null, null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = MediaQuery.of(context).size.width > 800;

    // Screens list
    final List<Widget> tabs = [
      _buildDashboardTab(),
      _buildListTab(),
      _buildTop5Tab(),
    ];

    // Navigation items
    final navItems = [
      const NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard_rounded),
        label: 'Dashboard',
      ),
      const NavigationDestination(
        icon: Icon(Icons.people_outline_rounded),
        selectedIcon: Icon(Icons.people_rounded),
        label: 'Directory',
      ),
      const NavigationDestination(
        icon: Icon(Icons.workspace_premium_outlined),
        selectedIcon: Icon(Icons.workspace_premium_rounded),
        label: 'Top Earners',
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.analytics_rounded,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'EmpSalary',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Salary & Tax Portal',
                  style: TextStyle(fontSize: 11, color: theme.colorScheme.outline),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Theme Toggle
          IconButton(
            icon: Icon(widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
          // Demo reset action
          IconButton(
            icon: const Icon(Icons.restore_rounded),
            tooltip: 'Reset to Demo Data',
            onPressed: () {
              _controller.resetToDemoData();
              _minIncomeController.clear();
              _maxIncomeController.clear();
              _showSnackbar('Reset to default demo data', Colors.blue);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, child) {
          if (isWide) {
            // Tablet/Desktop sidebar layout
            return Row(
              children: [
                NavigationRail(
                  selectedIndex: _currentTab,
                  onDestinationSelected: (idx) => setState(() => _currentTab = idx),
                  labelType: NavigationRailLabelType.all,
                  destinations: navItems
                      .map((d) => NavigationRailDestination(
                            icon: d.icon,
                            selectedIcon: d.selectedIcon,
                            label: Text(d.label),
                          ))
                      .toList(),
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: tabs[_currentTab],
                  ),
                ),
              ],
            );
          } else {
            // Mobile layout
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: tabs[_currentTab],
            );
          }
        },
      ),
      bottomNavigationBar: isWide
          ? null
          : BottomNavigationBar(
              currentIndex: _currentTab,
              onTap: (idx) => setState(() => _currentTab = idx),
              selectedItemColor: theme.colorScheme.primary,
              unselectedItemColor: theme.colorScheme.onSurfaceVariant,
              type: BottomNavigationBarType.fixed,
              items: navItems
                  .map((d) => BottomNavigationBarItem(
                        icon: d.icon,
                        activeIcon: d.selectedIcon,
                        label: d.label,
                      ))
                  .toList(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEmployeeForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Employee'),
      ),
    );
  }

  // --- TAB 1: DASHBOARD VIEW ---
  Widget _buildDashboardTab() {
    final theme = Theme.of(context);
    final topEarners = _controller.getTop5HighestIncomeEmployees();

    // Grouping metrics for employee types
    final adminCount = _controller.allEmployees.whereType<AdministrativeEmployee>().length;
    final salesCount = _controller.allEmployees.whereType<SalesEmployee>().length;
    final managerCount = _controller.allEmployees.whereType<Manager>().length;
    final total = _controller.allEmployees.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, Admin',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Here is the consolidated payroll report for this fiscal cycle.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 24),
          
          // Dashboard metrics widget
          DashboardSummary(controller: _controller),
          const SizedBox(height: 32),

          // Two-column layout on wide screens, single column on small
          LayoutBuilder(builder: (context, constraints) {
            final double colWidth = constraints.maxWidth;
            if (colWidth > 900) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildDistributionCard(adminCount, salesCount, managerCount, total)),
                  const SizedBox(width: 24),
                  Expanded(flex: 2, child: _buildQuickTopEarners(topEarners)),
                ],
              );
            } else {
              return Column(
                children: [
                  _buildDistributionCard(adminCount, salesCount, managerCount, total),
                  const SizedBox(height: 24),
                  _buildQuickTopEarners(topEarners),
                ],
              );
            }
          }),
          // Safe space below for FloatingActionButton overlap
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildDistributionCard(int admin, int sales, int manager, int total) {
    final theme = Theme.of(context);
    double getPct(int count) => total == 0 ? 0.0 : count / total;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Staff Distribution',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildTypeProgressBar(
              label: 'Administrative Employees',
              count: admin,
              percentage: getPct(admin),
              color: Colors.teal,
            ),
            const SizedBox(height: 16),
            _buildTypeProgressBar(
              label: 'Sales Employees',
              count: sales,
              percentage: getPct(sales),
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            _buildTypeProgressBar(
              label: 'Managers',
              count: manager,
              percentage: getPct(manager),
              color: Colors.indigo,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeProgressBar({
    required String label,
    required int count,
    required double percentage,
    required Color color,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$count (${(percentage * 100).toStringAsFixed(0)}%)',
              style: TextStyle(color: theme.colorScheme.outline, fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage,
            backgroundColor: color.withOpacity(0.12),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickTopEarners(List<Employee> topEarners) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Top Earners',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () => setState(() => _currentTab = 2),
                  child: const Text('View All'),
                )
              ],
            ),
            const SizedBox(height: 8),
            if (topEarners.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24.0),
                  child: Text('No employees found.'),
                ),
              )
            else
              ...topEarners.take(3).map((emp) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text(
                      emp.name.split(' ').last.substring(0, 1),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    emp.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    emp.employeeType,
                    style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
                  ),
                  trailing: Text(
                    _formatVND(emp.income),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  // --- TAB 2: EMPLOYEE DIRECTORY ---
  Widget _buildListTab() {
    final theme = Theme.of(context);
    final employees = _controller.filteredEmployees;

    return Column(
      children: [
        // Top Filter Bar
        Padding(
          padding: const EdgeInsets.only(left: 24.0, right: 24.0, top: 24.0, bottom: 8.0),
          child: Row(
            children: [
              Expanded(
                child: SearchBar(
                  hintText: 'Search by ID or Full Name...',
                  leading: const Icon(Icons.search_rounded),
                  elevation: WidgetStateProperty.all(0.5),
                  onChanged: (val) => _controller.setSearchQuery(val),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                icon: Icon(_showFilters ? Icons.filter_alt_off_rounded : Icons.filter_alt_rounded),
                tooltip: 'Advanced Filters',
                onPressed: () {
                  setState(() {
                    _showFilters = !_showFilters;
                  });
                },
              ),
            ],
          ),
        ),

        // Collapsible Filters Panel
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: _showFilters
              ? Card(
                  margin: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Advanced Income Range Filter',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _minIncomeController,
                                decoration: const InputDecoration(
                                  labelText: 'Min Income (VND)',
                                  prefixIcon: Icon(Icons.trending_down),
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _maxIncomeController,
                                decoration: const InputDecoration(
                                  labelText: 'Max Income (VND)',
                                  prefixIcon: Icon(Icons.trending_up),
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: _clearIncomeFilters,
                              child: const Text('Clear Filters'),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              onPressed: _applyIncomeFilters,
                              child: const Text('Apply Range'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                )
              : const SizedBox.shrink(),
        ),

        // Sorting Option bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Showing ${employees.length} employees',
                  style: TextStyle(color: theme.colorScheme.outline, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _controller.sortBy,
                underline: const SizedBox.shrink(),
                style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold, fontSize: 13),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('Default')),
                  DropdownMenuItem(value: 'name', child: Text('Full Name')),
                  DropdownMenuItem(value: 'income', child: Text('Total Income')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    _controller.setSort(val, _controller.sortAscending);
                  }
                },
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  _controller.sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                onPressed: () {
                  _controller.setSort(_controller.sortBy, !_controller.sortAscending);
                },
                tooltip: _controller.sortAscending ? 'Sort Ascending' : 'Sort Descending',
              ),
            ],
          ),
        ),

        // Main List area
        Expanded(
          child: employees.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.only(left: 24.0, right: 24.0, bottom: 80.0),
                  itemCount: employees.length,
                  separatorBuilder: (context, idx) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final emp = employees[index];
                    return _buildEmployeeCard(emp);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 72, color: theme.colorScheme.outline.withOpacity(0.5)),
          const SizedBox(height: 16),
          const Text(
            'No matching employees found',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search criteria or range filters.',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              _controller.clearFilters();
              _minIncomeController.clear();
              _maxIncomeController.clear();
            },
            child: const Text('Reset All Filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(Employee emp) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Type styling colors
    Color badgeColor;
    Color badgeText;
    if (emp is AdministrativeEmployee) {
      badgeColor = Colors.teal.shade100.withOpacity(isDark ? 0.2 : 0.8);
      badgeText = isDark ? Colors.teal.shade200 : Colors.teal.shade900;
    } else if (emp is SalesEmployee) {
      badgeColor = Colors.orange.shade100.withOpacity(isDark ? 0.2 : 0.8);
      badgeText = isDark ? Colors.orange.shade300 : Colors.orange.shade900;
    } else {
      badgeColor = Colors.indigo.shade100.withOpacity(isDark ? 0.2 : 0.8);
      badgeText = isDark ? Colors.indigo.shade200 : Colors.indigo.shade900;
    }

    return Card(
      elevation: 0.5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.4),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Row 1: Header (ID, Badge, Actions)
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    emp.id,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      emp.employeeType,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        color: badgeText,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () => _openEmployeeForm(employee: emp),
                  tooltip: 'Update Employee',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                  onPressed: () => _confirmDelete(emp),
                  tooltip: 'Delete Employee',
                  constraints: const BoxConstraints(),
                  padding: const EdgeInsets.all(4),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Row 2: Name & Specific Info
            Row(
              children: [
                Expanded(
                  child: Text(
                    emp.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                if (emp is SalesEmployee)
                  Text(
                    'Rev: ${_formatVND(emp.salesRevenue)} (Comm: ${(emp.commissionRate * 100).toStringAsFixed(0)}%)',
                    style: TextStyle(color: theme.colorScheme.outline, fontSize: 11),
                  )
                else if (emp is Manager)
                  Text(
                    'Allowance: ${_formatVND(emp.responsibilityAllowance)}',
                    style: TextStyle(color: theme.colorScheme.outline, fontSize: 11),
                  )
                else
                  Text(
                    'Flat Base Salary',
                    style: TextStyle(color: theme.colorScheme.outline, fontSize: 11),
                  ),
              ],
            ),
            const Divider(height: 24),

            // Row 3: Financial Details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildFinanceLabel(
                    context, 
                    'Base Salary', 
                    _formatVND(emp.baseSalary),
                  ),
                ),
                Expanded(
                  child: _buildFinanceLabel(
                    context, 
                    'Total Income', 
                    _formatVND(emp.income),
                    valueColor: theme.colorScheme.primary,
                    isBold: true,
                  ),
                ),
                Expanded(
                  child: _buildFinanceLabel(
                    context, 
                    'Income Tax (${emp.tax == 0 ? "0%" : emp.income > 15000000 ? "12%" : "10%"})', 
                    _formatVND(emp.tax),
                    valueColor: emp.tax > 0 ? Colors.orange.shade700 : null,
                  ),
                ),
                Expanded(
                  child: _buildFinanceLabel(
                    context, 
                    'Net Salary', 
                    _formatVND(emp.netSalary),
                    valueColor: Colors.teal.shade600,
                    isBold: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceLabel(
    BuildContext context, 
    String label, 
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.outline,
            fontSize: 10,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
            color: valueColor,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  // --- TAB 3: TOP EARNERS VIEW ---
  Widget _buildTop5Tab() {
    final theme = Theme.of(context);
    final topEarners = _controller.getTop5HighestIncomeEmployees();

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.amber.shade100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.stars_rounded, color: Colors.amber, size: 28),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Top 5 Highest Earnings',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Ranked by total calculated income for this cycle',
                      style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Expanded(
            child: topEarners.isEmpty
                ? const Center(child: Text('No employees to rank. Add employees first.'))
                : ListView.builder(
                    itemCount: topEarners.length,
                    itemBuilder: (context, idx) {
                      final emp = topEarners[idx];
                      
                      // Assign colors based on rank
                      Color rankBgColor;
                      Color rankTextColor;
                      if (idx == 0) {
                        rankBgColor = Colors.amber.shade100;
                        rankTextColor = Colors.amber.shade900;
                      } else if (idx == 1) {
                        rankBgColor = Colors.grey.shade300;
                        rankTextColor = Colors.grey.shade900;
                      } else if (idx == 2) {
                        rankBgColor = Colors.brown.shade100;
                        rankTextColor = Colors.brown.shade900;
                      } else {
                        rankBgColor = theme.colorScheme.surfaceVariant;
                        rankTextColor = theme.colorScheme.onSurfaceVariant;
                      }

                      // Find out percentage relative to highest income for a simple bar visual
                      final double highestIncome = topEarners.first.income;
                      final double ratio = highestIncome == 0 ? 0.0 : emp.income / highestIncome;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              // Rank Medal
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: rankBgColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '#${idx + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: rankTextColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Name & Type Bar
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            emp.name,
                                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          _formatVND(emp.income),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: theme.colorScheme.primary,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${emp.employeeType} (ID: ${emp.id})',
                                            style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Net: ${_formatVND(emp.netSalary)}',
                                          style: TextStyle(color: theme.colorScheme.outline, fontSize: 12),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: ratio,
                                        minHeight: 6,
                                        backgroundColor: theme.colorScheme.surfaceVariant,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          idx == 0 ? Colors.amber : theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Safe space below for FloatingActionButton overlap
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}
