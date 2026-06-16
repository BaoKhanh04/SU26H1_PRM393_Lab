import 'package:flutter/material.dart';
import '../models/employee.dart';

class EmployeeFormDialog extends StatefulWidget {
  final Employee? employee; // If provided, we are in Edit mode
  final List<String> existingIds;

  const EmployeeFormDialog({
    super.key,
    this.employee,
    required this.existingIds,
  });

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late String _type; // 'Administrative', 'Sales', 'Manager'
  final _idController = TextEditingController();
  final _nameController = TextEditingController();
  final _baseSalaryController = TextEditingController();

  // Sales specific
  final _salesRevenueController = TextEditingController();
  final _commissionRateController = TextEditingController();

  // Manager specific
  final _responsibilityAllowanceController = TextEditingController();

  bool get isEditMode => widget.employee != null;

  @override
  void initState() {
    super.initState();
    if (isEditMode) {
      final emp = widget.employee!;
      _type = emp.employeeType;
      _idController.text = emp.id;
      _nameController.text = emp.name;
      _baseSalaryController.text = emp.baseSalary.toStringAsFixed(0);

      if (emp is SalesEmployee) {
        _salesRevenueController.text = emp.salesRevenue.toStringAsFixed(0);
        _commissionRateController.text = emp.commissionRate.toString();
      } else if (emp is Manager) {
        _responsibilityAllowanceController.text = emp.responsibilityAllowance.toStringAsFixed(0);
      }
    } else {
      _type = 'Administrative';
    }
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _baseSalaryController.dispose();
    _salesRevenueController.dispose();
    _commissionRateController.dispose();
    _responsibilityAllowanceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final id = _idController.text.trim();
      final name = _nameController.text.trim();
      final baseSalary = double.parse(_baseSalaryController.text.trim());

      Employee newEmployee;

      if (_type == 'Administrative') {
        newEmployee = AdministrativeEmployee(
          id: id,
          name: name,
          baseSalary: baseSalary,
        );
      } else if (_type == 'Sales') {
        final salesRevenue = double.parse(_salesRevenueController.text.trim());
        final commissionRate = double.parse(_commissionRateController.text.trim());
        newEmployee = SalesEmployee(
          id: id,
          name: name,
          baseSalary: baseSalary,
          salesRevenue: salesRevenue,
          commissionRate: commissionRate,
        );
      } else {
        final allowance = double.parse(_responsibilityAllowanceController.text.trim());
        newEmployee = Manager(
          id: id,
          name: name,
          baseSalary: baseSalary,
          responsibilityAllowance: allowance,
        );
      }

      Navigator.of(context).pop(newEmployee);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Row(
        children: [
          Icon(
            isEditMode ? Icons.edit_note : Icons.person_add_alt_1,
            color: theme.colorScheme.primary,
            size: 28,
          ),
          const SizedBox(width: 12),
          Text(
            isEditMode ? 'Update Employee' : 'Add Employee',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SizedBox(
        width: 450,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Employee Type Dropdown
                DropdownButtonFormField<String>(
                  value: _type,
                  decoration: InputDecoration(
                    labelText: 'Employee Type',
                    prefixIcon: const Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Administrative', child: Text('Administrative Employee')),
                    DropdownMenuItem(value: 'Sales', child: Text('Sales Employee')),
                    DropdownMenuItem(value: 'Manager', child: Text('Manager')),
                  ],
                  onChanged: isEditMode
                      ? null // Keep type fixed during edit for strict model compliance
                      : (val) {
                          if (val != null) {
                            setState(() {
                              _type = val;
                            });
                          }
                        },
                ),
                const SizedBox(height: 16),

                // Employee ID Field
                TextFormField(
                  controller: _idController,
                  enabled: !isEditMode, // ID is immutable during edits
                  decoration: InputDecoration(
                    labelText: 'Employee ID',
                    prefixIcon: const Icon(Icons.fingerprint),
                    hintText: 'e.g., EMP008',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textCapitalization: TextCapitalization.characters,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter Employee ID';
                    }
                    final id = value.trim().toUpperCase();
                    if (!isEditMode &&
                        widget.existingIds.map((e) => e.toUpperCase()).contains(id)) {
                      return 'This Employee ID already exists';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Employee Full Name Field
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: const Icon(Icons.person_outline),
                    hintText: 'e.g., Nguyen Van A',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter Full Name';
                    }
                    if (value.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Base Salary Field
                TextFormField(
                  controller: _baseSalaryController,
                  decoration: InputDecoration(
                    labelText: 'Base Salary (VND)',
                    prefixIcon: const Icon(Icons.monetization_on_outlined),
                    hintText: 'e.g., 10000000',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter Base Salary';
                    }
                    final salary = double.tryParse(value.trim());
                    if (salary == null || salary <= 0) {
                      return 'Base Salary must be a positive number';
                    }
                    return null;
                  },
                ),
                
                // Dynamic Fields based on Employee Type
                if (_type == 'Sales') ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _salesRevenueController,
                    decoration: InputDecoration(
                      labelText: 'Sales Revenue (VND)',
                      prefixIcon: const Icon(Icons.trending_up),
                      hintText: 'e.g., 50000000',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter Sales Revenue';
                      }
                      final rev = double.tryParse(value.trim());
                      if (rev == null || rev < 0) {
                        return 'Sales Revenue must be a non-negative number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _commissionRateController,
                    decoration: InputDecoration(
                      labelText: 'Commission Rate (0.0 - 1.0)',
                      prefixIcon: const Icon(Icons.percent),
                      hintText: 'e.g., 0.15',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter Commission Rate';
                      }
                      final rate = double.tryParse(value.trim());
                      if (rate == null || rate < 0 || rate > 1) {
                        return 'Commission Rate must be between 0.0 and 1.0';
                      }
                      return null;
                    },
                  ),
                ],

                if (_type == 'Manager') ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _responsibilityAllowanceController,
                    decoration: InputDecoration(
                      labelText: 'Responsibility Allowance (VND)',
                      prefixIcon: const Icon(Icons.shield_outlined),
                      hintText: 'e.g., 3000000',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter Responsibility Allowance';
                      }
                      final allowance = double.tryParse(value.trim());
                      if (allowance == null || allowance < 0) {
                        return 'Allowance must be a non-negative number';
                      }
                      return null;
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.only(right: 20, bottom: 20),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: Text(isEditMode ? 'Update' : 'Add'),
        ),
      ],
    );
  }
}
