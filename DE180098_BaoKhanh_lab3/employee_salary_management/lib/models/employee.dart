abstract class Employee {
  final String id;
  final String name;
  final double baseSalary;

  Employee({
    required this.id,
    required this.name,
    required this.baseSalary,
  });

  // Abstract getter for total income (each employee type has different formula)
  double get income;

  // Getter for employee type display name
  String get employeeType;

  // Personal Income Tax Rules:
  // - Below 9,000,000: 0%
  // - From 9,000,000 to 15,000,000: 10%
  // - Above 15,000,000: 12%
  double get tax {
    final double totalIncome = income;
    if (totalIncome < 9000000) {
      return 0.0;
    } else if (totalIncome <= 15000000) {
      return totalIncome * 0.10;
    } else {
      return totalIncome * 0.12;
    }
  }

  // Net salary = Income - Tax
  double get netSalary => income - tax;
}

class AdministrativeEmployee extends Employee {
  AdministrativeEmployee({
    required super.id,
    required super.name,
    required super.baseSalary,
  });

  @override
  double get income => baseSalary;

  @override
  String get employeeType => 'Administrative';
}

class SalesEmployee extends Employee {
  final double salesRevenue;
  final double commissionRate;

  SalesEmployee({
    required super.id,
    required super.name,
    required super.baseSalary,
    required this.salesRevenue,
    required this.commissionRate,
  });

  @override
  double get income => baseSalary + (salesRevenue * commissionRate);

  @override
  String get employeeType => 'Sales';
}

class Manager extends Employee {
  final double responsibilityAllowance;

  Manager({
    required super.id,
    required super.name,
    required super.baseSalary,
    required this.responsibilityAllowance,
  });

  @override
  double get income => baseSalary + responsibilityAllowance;

  @override
  String get employeeType => 'Manager';
}
