import 'package:flutter_test/flutter_test.dart';
import 'package:employee_salary_management/models/employee.dart';
import 'package:employee_salary_management/controllers/employee_controller.dart';

void main() {
  group('Employee Calculations (OOP Requirements)', () {
    test('AdministrativeEmployee calculation (Income = baseSalary)', () {
      final emp = AdministrativeEmployee(
        id: 'ADM001',
        name: 'John Admin',
        baseSalary: 8000000,
      );
      expect(emp.income, 8000000);
      expect(emp.tax, 0); // below 9M is 0%
      expect(emp.netSalary, 8000000);
    });

    test('SalesEmployee calculation (Income = baseSalary + (revenue * commission))', () {
      final emp = SalesEmployee(
        id: 'SLS001',
        name: 'Jane Sales',
        baseSalary: 5000000,
        salesRevenue: 40000000,
        commissionRate: 0.10,
      );
      // Income = 5M + (40M * 0.1) = 9M
      expect(emp.income, 9000000);
      // PIT tax at 9M = 10% = 900,000
      expect(emp.tax, 900000);
      expect(emp.netSalary, 8100000);
    });

    test('Manager calculation (Income = baseSalary + allowance)', () {
      final emp = Manager(
        id: 'MGR001',
        name: 'Mary Manager',
        baseSalary: 12000000,
        responsibilityAllowance: 4000000,
      );
      // Income = 12M + 4M = 16M
      expect(emp.income, 16000000);
      // PIT tax > 15M = 12% = 16M * 0.12 = 1,920,000
      expect(emp.tax, 1920000);
      expect(emp.netSalary, 14080000);
    });
  });

  group('EmployeeController State Logic', () {
    late EmployeeController controller;

    setUp(() {
      controller = EmployeeController();
      // Clear initial demo data to start fresh for unit tests
      while (controller.allEmployees.isNotEmpty) {
        controller.deleteEmployee(controller.allEmployees.first.id);
      }
    });

    test('Add employee and check duplicate prevention', () {
      final emp1 = AdministrativeEmployee(id: 'E01', name: 'Alice', baseSalary: 10000000);
      final emp2 = SalesEmployee(id: 'E01', name: 'Bob', baseSalary: 10000000, salesRevenue: 0, commissionRate: 0);

      expect(controller.addEmployee(emp1), true);
      expect(controller.allEmployees.length, 1);
      // Duplicate ID should return false
      expect(controller.addEmployee(emp2), false);
      expect(controller.allEmployees.length, 1);
    });

    test('Delete employee', () {
      final emp1 = AdministrativeEmployee(id: 'E01', name: 'Alice', baseSalary: 10000000);
      controller.addEmployee(emp1);
      expect(controller.deleteEmployee('E01'), true);
      expect(controller.allEmployees.isEmpty, true);
    });

    test('Update employee', () {
      final emp1 = AdministrativeEmployee(id: 'E01', name: 'Alice', baseSalary: 10000000);
      controller.addEmployee(emp1);

      final updated = AdministrativeEmployee(id: 'E01', name: 'Alice Revised', baseSalary: 12000000);
      expect(controller.updateEmployee('E01', updated), true);
      expect(controller.getEmployeeById('E01')?.name, 'Alice Revised');
      expect(controller.getEmployeeById('E01')?.baseSalary, 12000000);
    });

    test('Sorting by Income', () {
      final emp1 = AdministrativeEmployee(id: 'E01', name: 'Alice', baseSalary: 10000000); // income = 10M
      final emp2 = AdministrativeEmployee(id: 'E02', name: 'Bob', baseSalary: 5000000);   // income = 5M
      final emp3 = AdministrativeEmployee(id: 'E03', name: 'Charlie', baseSalary: 20000000); // income = 20M

      controller.addEmployee(emp1);
      controller.addEmployee(emp2);
      controller.addEmployee(emp3);

      // Sort by income ascending
      controller.setSort('income', true);
      expect(controller.filteredEmployees[0].id, 'E02');
      expect(controller.filteredEmployees[1].id, 'E01');
      expect(controller.filteredEmployees[2].id, 'E03');

      // Sort by income descending
      controller.setSort('income', false);
      expect(controller.filteredEmployees[0].id, 'E03');
      expect(controller.filteredEmployees[1].id, 'E01');
      expect(controller.filteredEmployees[2].id, 'E02');
    });

    test('Filtering by Income Range', () {
      final emp1 = AdministrativeEmployee(id: 'E01', name: 'Alice', baseSalary: 5000000);
      final emp2 = AdministrativeEmployee(id: 'E02', name: 'Bob', baseSalary: 10000000);
      final emp3 = AdministrativeEmployee(id: 'E03', name: 'Charlie', baseSalary: 15000000);

      controller.addEmployee(emp1);
      controller.addEmployee(emp2);
      controller.addEmployee(emp3);

      // Range: 8M - 12M
      controller.setIncomeRange(8000000, 12000000);
      expect(controller.filteredEmployees.length, 1);
      expect(controller.filteredEmployees.first.id, 'E02');
    });
  });
}
