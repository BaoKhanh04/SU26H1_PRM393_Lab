import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:employee_salary_management/main.dart';

void main() {
  testWidgets('Dashboard UI loads successfully smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the title 'EmpSalary' and core tabs exist
    expect(find.text('EmpSalary'), findsOneWidget);
    expect(find.text('Salary & Tax Portal'), findsOneWidget);
    
    // Check that we display the total employee metric or related widgets
    expect(find.text('Total Employees'), findsOneWidget);
    expect(find.text('Gross Payroll'), findsOneWidget);
  });
}
