import 'package:flutter/material.dart';
import '../models/employee.dart';

class EmployeeController extends ChangeNotifier {
  // Master list of all employees
  final List<Employee> _employees = [];

  // Search and filter parameters
  String _searchQuery = '';
  double? _minIncome;
  double? _maxIncome;
  
  // Sorting parameters
  // 'none', 'name', 'income'
  String _sortBy = 'none';
  bool _sortAscending = true;

  EmployeeController() {
    // Populate with premium demo data on startup so it looks professional
    _loadDemoData();
  }

  // Getters
  List<Employee> get allEmployees => List.unmodifiable(_employees);
  String get searchQuery => _searchQuery;
  double? get minIncome => _minIncome;
  double? get maxIncome => _maxIncome;
  String get sortBy => _sortBy;
  bool get sortAscending => _sortAscending;

  // Filtered and sorted list for display
  List<Employee> get filteredEmployees {
    List<Employee> results = List.from(_employees);

    // Apply Search Query (ID or Name)
    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase().trim();
      results = results.where((emp) {
        return emp.id.toLowerCase().contains(query) ||
               emp.name.toLowerCase().contains(query);
      }).toList();
    }

    // Apply Income Range Filter
    if (_minIncome != null) {
      results = results.where((emp) => emp.income >= _minIncome!).toList();
    }
    if (_maxIncome != null) {
      results = results.where((emp) => emp.income <= _maxIncome!).toList();
    }

    // Apply Sorting
    if (_sortBy == 'name') {
      results.sort((a, b) {
        return _sortAscending 
            ? a.name.compareTo(b.name) 
            : b.name.compareTo(a.name);
      });
    } else if (_sortBy == 'income') {
      results.sort((a, b) {
        return _sortAscending 
            ? a.income.compareTo(b.income) 
            : b.income.compareTo(a.income);
      });
    }

    return results;
  }

  // Setters for search/filter/sort that trigger UI rebuilds
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setIncomeRange(double? min, double? max) {
    _minIncome = min;
    _maxIncome = max;
    notifyListeners();
  }

  void setSort(String field, bool ascending) {
    _sortBy = field;
    _sortAscending = ascending;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _minIncome = null;
    _maxIncome = null;
    _sortBy = 'none';
    _sortAscending = true;
    notifyListeners();
  }

  // CRUD Operations

  // Create
  bool addEmployee(Employee employee) {
    // Check if ID already exists
    if (_employees.any((emp) => emp.id.toLowerCase() == employee.id.toLowerCase())) {
      return false; // Duplicate ID
    }
    _employees.add(employee);
    notifyListeners();
    return true;
  }

  // Read (by ID)
  Employee? getEmployeeById(String id) {
    try {
      return _employees.firstWhere((emp) => emp.id.toLowerCase() == id.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  // Update
  bool updateEmployee(String id, Employee updatedEmployee) {
    final index = _employees.indexWhere((emp) => emp.id.toLowerCase() == id.toLowerCase());
    if (index == -1) return false;

    // Check if updated ID is changing and already exists elsewhere
    if (updatedEmployee.id.toLowerCase() != id.toLowerCase() &&
        _employees.any((emp) => emp.id.toLowerCase() == updatedEmployee.id.toLowerCase())) {
      return false; // Conflict with another employee's ID
    }

    _employees[index] = updatedEmployee;
    notifyListeners();
    return true;
  }

  // Delete
  bool deleteEmployee(String id) {
    final index = _employees.indexWhere((emp) => emp.id.toLowerCase() == id.toLowerCase());
    if (index == -1) return false;

    _employees.removeAt(index);
    notifyListeners();
    return true;
  }

  // Special Query: Top 5 employees with highest income
  List<Employee> getTop5HighestIncomeEmployees() {
    final List<Employee> sortedList = List.from(_employees);
    sortedList.sort((a, b) => b.income.compareTo(a.income));
    return sortedList.take(5).toList();
  }

  // Metric calculation helpers
  double get totalGrossPayroll {
    return _employees.fold(0.0, (sum, emp) => sum + emp.income);
  }

  double get totalNetPayroll {
    return _employees.fold(0.0, (sum, emp) => sum + emp.netSalary);
  }

  double get totalTaxCollected {
    return _employees.fold(0.0, (sum, emp) => sum + emp.tax);
  }

  // Premium demo data loading
  void _loadDemoData() {
    _employees.addAll([
      AdministrativeEmployee(
        id: 'EMP001',
        name: 'Nguyen Van An',
        baseSalary: 8500000, // No tax (income < 9M)
      ),
      SalesEmployee(
        id: 'EMP002',
        name: 'Le Thi Binh',
        baseSalary: 6000000,
        salesRevenue: 40000000,
        commissionRate: 0.15, // income = 6M + 6M = 12M (10% tax = 1.2M)
      ),
      Manager(
        id: 'EMP003',
        name: 'Tran Thanh Dung',
        baseSalary: 15000000,
        responsibilityAllowance: 5000000, // income = 20M (12% tax = 2.4M)
      ),
      AdministrativeEmployee(
        id: 'EMP004',
        name: 'Pham Minh Hoang',
        baseSalary: 12000000, // income = 12M (10% tax = 1.2M)
      ),
      SalesEmployee(
        id: 'EMP005',
        name: 'Hoang Quoc Viet',
        baseSalary: 7000000,
        salesRevenue: 80000000,
        commissionRate: 0.20, // income = 7M + 16M = 23M (12% tax = 2.76M)
      ),
      Manager(
        id: 'EMP006',
        name: 'Vu Thi Mai',
        baseSalary: 18000000,
        responsibilityAllowance: 8000000, // income = 26M (12% tax = 3.12M)
      ),
      AdministrativeEmployee(
        id: 'EMP007',
        name: 'Bui Gia Huy',
        baseSalary: 7500000, // No tax
      ),
    ]);
  }

  void resetToDemoData() {
    _employees.clear();
    _loadDemoData();
    clearFilters();
  }
}
