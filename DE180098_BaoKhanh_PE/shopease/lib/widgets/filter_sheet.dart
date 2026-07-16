// ============================================================
// File: filter_sheet.dart
// Mô tả: Bottom sheet với các filter nâng cao cho sản phẩm.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../theme/app_colors.dart';

class FilterSheet extends StatefulWidget {
  const FilterSheet({super.key});

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  String? _category;
  String? _brand;
  double? _minPrice;
  double? _maxPrice;
  bool _inStockOnly = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProductProvider>();
    _category = p.category;
    _brand = p.brand;
    _minPrice = p.minPrice;
    _maxPrice = p.maxPrice;
    _inStockOnly = p.inStockOnly;
  }

  void _apply() {
    context.read<ProductProvider>().setFilters(
          category: _category,
          brand: _brand,
          minPrice: _minPrice,
          maxPrice: _maxPrice,
          inStockOnly: _inStockOnly,
        );
    context.read<ProductProvider>().loadProducts();
    Navigator.pop(context);
  }

  void _reset() {
    setState(() {
      _category = null;
      _brand = null;
      _minPrice = null;
      _maxPrice = null;
      _inStockOnly = false;
    });
    context.read<ProductProvider>().clearFilters();
    context.read<ProductProvider>().loadProducts();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ProductProvider>();
    final categories = p.allCategories;
    final brands = p.allBrands;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Column(
          children: [
            // Handle.
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            // Header.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('Bộ lọc sản phẩm',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      )),
                  const Spacer(),
                  TextButton(
                    onPressed: _reset,
                    child: const Text('Đặt lại',
                        style: TextStyle(color: AppColors.danger)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(14),
                children: [
                  // Danh mục.
                  _section('Danh mục'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _chip('Tất cả', _category == null, () {
                        setState(() => _category = null);
                      }),
                      ...categories.map((c) => _chip(c, _category == c, () {
                            setState(() => _category = _category == c ? null : c);
                          })),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Thương hiệu.
                  _section('Thương hiệu'),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _chip('Tất cả', _brand == null, () {
                        setState(() => _brand = null);
                      }),
                      ...brands.map((b) => _chip(b, _brand == b, () {
                            setState(() => _brand = _brand == b ? null : b);
                          })),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Khoảng giá.
                  _section('Khoảng giá (VNĐ)'),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Tối thiểu',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(
                            text: _minPrice?.toStringAsFixed(0) ?? '',
                          ),
                          onChanged: (v) {
                            _minPrice = double.tryParse(v);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(
                            labelText: 'Tối đa',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(
                            text: _maxPrice?.toStringAsFixed(0) ?? '',
                          ),
                          onChanged: (v) {
                            _maxPrice = double.tryParse(v);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Còn hàng.
                  SwitchListTile(
                    title: const Text('Chỉ hiển thị sản phẩm còn hàng'),
                    value: _inStockOnly,
                    onChanged: (v) => setState(() => _inStockOnly = v),
                    activeColor: AppColors.primary,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            // Footer button.
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Áp dụng',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.divider,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}