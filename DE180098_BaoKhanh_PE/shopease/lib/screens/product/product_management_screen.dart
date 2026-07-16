// ============================================================
// File: product_management_screen.dart
// Mô tả: Màn hình quản lý sản phẩm — dành cho admin/user quản lý.
//
// Tính năng:
//   - Search theo tên / brand / category (debounce nhẹ).
//   - Filter theo:
//       + Category (dropdown lấy từ products).
//       + Trạng thái tồn kho (Tất cả / Còn hàng / Hết hàng).
//       + Trạng thái khuyến mãi (Tất cả / Đang giảm / Không giảm).
//   - Chọn nhiều sản phẩm (checkbox trên mỗi dòng + nút "Chọn tất cả").
//   - Xoá 1 SP hoặc xoá hàng loạt (loop gọi deleteProduct -> backend xoá DB).
//   - Sửa SP (đẩy sang EditProductScreen).
//   - FAB thêm SP mới.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_snackbar.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  // ---- Bộ lọc ----
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String? _categoryFilter; // null = tất cả
  int _stockFilter = 0; // 0 = tất cả, 1 = còn, 2 = hết
  int _discountFilter = 0; // 0 = tất cả, 1 = đang giảm, 2 = không giảm

  // ---- Lựa chọn nhiều ----
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  // ================== Lọc & tìm kiếm ==================

  /// _applyFilters: lọc + tìm kiếm trên list sản phẩm.
  List<ProductModel> _applyFilters(List<ProductModel> source) {
    final q = _searchQuery.trim().toLowerCase();
    return source.where((p) {
      // Tìm kiếm: theo tên / brand / category.
      if (q.isNotEmpty) {
        final hit = p.name.toLowerCase().contains(q) ||
            p.brand.toLowerCase().contains(q) ||
            p.category.toLowerCase().contains(q);
        if (!hit) return false;
      }
      // Filter category.
      if (_categoryFilter != null && _categoryFilter!.isNotEmpty) {
        if (p.category != _categoryFilter) return false;
      }
      // Filter tồn kho.
      switch (_stockFilter) {
        case 1:
          if (!p.inStock) return false;
          break;
        case 2:
          if (p.inStock) return false;
          break;
      }
      // Filter khuyến mãi.
      switch (_discountFilter) {
        case 1:
          if (!p.hasDiscount) return false;
          break;
        case 2:
          if (p.hasDiscount) return false;
          break;
      }
      return true;
    }).toList();
  }

  /// _uniqueCategories: lấy danh sách category duy nhất để đổ vào dropdown.
  List<String> _uniqueCategories(List<ProductModel> source) {
    final set = <String>{};
    for (final p in source) {
      if (p.category.isNotEmpty) set.add(p.category);
    }
    final list = set.toList()..sort();
    return list;
  }

  // ================== Hành động ==================

  Future<void> _deleteOne(ProductModel p) async {
    // Capture các dependency trước khi showDialog để tránh dùng
    // BuildContext qua async gap (linter use_build_context_synchronously).
    final provider = context.read<ProductProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xoá sản phẩm?'),
        content: Text('"${p.name}" sẽ bị xoá khỏi cơ sở dữ liệu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await provider.deleteProduct(p.id);
      if (!mounted) return;
      _selectedIds.remove(p.id);
      AppSnackBar.success(context, 'Đã xoá "${p.name}".');
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      AppSnackBar.error(context, 'Xoá thất bại: $e');
    }
  }

  Future<void> _deleteSelected(List<ProductModel> filtered) async {
    // Lấy id thực sự có trong danh sách đang hiển thị (tránh xoá nhầm
    // SP đã bị lọc ra).
    final ids = filtered.where((p) => _selectedIds.contains(p.id)).toList();
    if (ids.isEmpty) return;

    // Capture các dependency trước khi showDialog.
    final provider = context.read<ProductProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Xoá ${ids.length} sản phẩm?'),
        content: const Text(
            'Hành động này không thể hoàn tác. Các sản phẩm sẽ bị xoá '
            'khỏi cơ sở dữ liệu.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Huỷ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xoá tất cả',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    // Loop xoá tuần tự — mỗi cái gọi API DELETE /:id, backend xử lý DB.
    int success = 0;
    int failed = 0;
    for (final p in ids) {
      try {
        await provider.deleteProduct(p.id);
        _selectedIds.remove(p.id);
        success++;
      } catch (_) {
        failed++;
      }
    }
    if (!mounted) return;
    setState(() {});
    if (failed == 0) {
      AppSnackBar.success(context, 'Đã xoá $success sản phẩm.');
    } else {
      AppSnackBar.info(
          context, 'Đã xoá $success/$ids sản phẩm. $failed lỗi.');
    }
    messenger.removeCurrentSnackBar();
  }

  void _toggleSelectAll(List<ProductModel> filtered) {
    if (filtered.every((p) => _selectedIds.contains(p.id))) {
      _selectedIds.clear();
    } else {
      _selectedIds
        ..clear()
        ..addAll(filtered.map((p) => p.id));
    }
    setState(() {});
  }

  void _clearFilters() {
    _searchCtrl.clear();
    _searchQuery = '';
    _categoryFilter = null;
    _stockFilter = 0;
    _discountFilter = 0;
    setState(() {});
  }

  // ================== Build ==================

  @override
  Widget build(BuildContext context) {
    final pp = context.watch<ProductProvider>();
    final all = pp.products;
    final filtered = _applyFilters(all);
    final categories = _uniqueCategories(all);
    final selectedCount =
        filtered.where((p) => _selectedIds.contains(p.id)).length;
    final isAllSelected =
        filtered.isNotEmpty && selectedCount == filtered.length;

    return Scaffold(
      // AppBar do HomeShell cung cấp (tránh render 2 header).
      body: Column(
        children: [
          // ============ Banner "Xoá nhiều" khi có selection ============
          if (_selectedIds.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              color: AppColors.danger.withValues(alpha: 0.08),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.danger, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Đã chọn $selectedCount sản phẩm',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => setState(() => _selectedIds.clear()),
                    icon: const Icon(Icons.close, size: 16),
                    label: const Text('Bỏ chọn',
                        style: TextStyle(fontSize: 13)),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => _deleteSelected(filtered),
                    icon: const Icon(Icons.delete_sweep, size: 18),
                    label: Text('Xoá ($selectedCount)',
                        style: const TextStyle(fontSize: 13)),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.danger,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                  ),
                ],
              ),
            ),
          // ============ Thanh search + filter ============
          _buildFilterBar(categories),

          // ============ Hàng đếm + chọn tất cả ============
          Container(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
            color: AppColors.background,
            child: Row(
              children: [
                Checkbox(
                  value: isAllSelected,
                  tristate: filtered.isNotEmpty && selectedCount > 0,
                  onChanged: (_) => _toggleSelectAll(filtered),
                ),
                Expanded(
                  child: Text(
                    'Hiển thị ${filtered.length}/${all.length} sản phẩm'
                    '${selectedCount > 0 ? '  •  Đã chọn $selectedCount' : ''}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (_searchQuery.isNotEmpty ||
                    _categoryFilter != null ||
                    _stockFilter != 0 ||
                    _discountFilter != 0)
                  TextButton.icon(
                    onPressed: _clearFilters,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Đặt lại'),
                  ),
              ],
            ),
          ),

          const Divider(height: 1),

          // ============ Danh sách ============
          Expanded(
            child: pp.isLoading && all.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const _EmptyManagement(
                        message: 'Không có sản phẩm phù hợp bộ lọc.',
                      )
                    : RefreshIndicator(
                        onRefresh: () => pp.loadProducts(),
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const Divider(
                              height: 1, indent: 70),
                          itemBuilder: (_, i) {
                            final p = filtered[i];
                            return _ProductRow(
                              product: p,
                              selected: _selectedIds.contains(p.id),
                              onToggleSelect: () => setState(() {
                                if (_selectedIds.contains(p.id)) {
                                  _selectedIds.remove(p.id);
                                } else {
                                  _selectedIds.add(p.id);
                                }
                              }),
                              onEdit: () => context.push(
                                AppRoutes.editProduct,
                                extra: p,
                              ),
                              onDelete: () => _deleteOne(p),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addProduct),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }

  // ---------- Thanh filter ----------

  Widget _buildFilterBar(List<String> categories) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      color: AppColors.surface,
      child: Column(
        children: [
          // Search.
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Tìm theo tên / brand / danh mục',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    ),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColors.divider),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Filter row.
          Row(
            children: [
              // Category dropdown.
              Expanded(
                child: _FilterDropdown<String?>(
                  hint: 'Danh mục',
                  value: _categoryFilter,
                  items: [
                    const PopupMenuItem<String?>(
                      value: null,
                      child: Text('Tất cả danh mục'),
                    ),
                    ...categories.map(
                      (c) => PopupMenuItem<String?>(
                        value: c,
                        child: Text(c),
                      ),
                    ),
                  ],
                  onChanged: (v) => setState(() => _categoryFilter = v),
                ),
              ),
              const SizedBox(width: 8),
              // Stock.
              Expanded(
                child: _FilterDropdown<int>(
                  hint: 'Tồn kho',
                  value: _stockFilter,
                  items: const [
                    PopupMenuItem<int>(value: 0, child: Text('Tất cả')),
                    PopupMenuItem<int>(value: 1, child: Text('Còn hàng')),
                    PopupMenuItem<int>(value: 2, child: Text('Hết hàng')),
                  ],
                  onChanged: (v) =>
                      setState(() => _stockFilter = v ?? 0),
                ),
              ),
              const SizedBox(width: 8),
              // Discount.
              Expanded(
                child: _FilterDropdown<int>(
                  hint: 'Khuyến mãi',
                  value: _discountFilter,
                  items: const [
                    PopupMenuItem<int>(value: 0, child: Text('Tất cả')),
                    PopupMenuItem<int>(
                        value: 1, child: Text('Đang giảm')),
                    PopupMenuItem<int>(
                        value: 2, child: Text('Không giảm')),
                  ],
                  onChanged: (v) =>
                      setState(() => _discountFilter = v ?? 0),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Widget phụ
// ============================================================

/// _FilterDropdown: dropdown compact cho thanh filter.
/// Dùng `DropdownButton` trong PopupMenuButton để hiển thị dạng "pills".
class _FilterDropdown<T> extends StatelessWidget {
  final String hint;
  final T value;
  final List<PopupMenuEntry<T>> items;
  final ValueChanged<T?> onChanged;

  const _FilterDropdown({
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  String _display() {
    // Tìm item đang chọn để hiển thị label.
    for (final entry in items) {
      if (entry is PopupMenuItem<T> && entry.value == value) {
        final child = entry.child;
        if (child is Text) return child.data ?? hint;
      }
    }
    return hint;
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      itemBuilder: (_) => items,
      onSelected: onChanged,
      position: PopupMenuPosition.under,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: Text(
                _display(),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}

/// _ProductRow: 1 dòng sản phẩm trong danh sách quản lý.
class _ProductRow extends StatelessWidget {
  final ProductModel product;
  final bool selected;
  final VoidCallback onToggleSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ProductRow({
    required this.product,
    required this.selected,
    required this.onToggleSelect,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onToggleSelect,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Checkbox(
              value: selected,
              onChanged: (_) => onToggleSelect(),
            ),
            // Ảnh.
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                product.imageUrl,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 50,
                  height: 50,
                  color: AppColors.shimmerBase,
                  child: const Icon(Icons.image_outlined,
                      size: 20, color: AppColors.textHint),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // Thông tin.
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyMedium
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${product.brand.isEmpty ? "—" : product.brand}'
                    '  •  ${product.category}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Text(
                        AppFormatters.formatPrice(product.finalPrice),
                        style: AppTextStyles.price
                            .copyWith(fontSize: 12),
                      ),
                      const SizedBox(width: 8),
                      if (!product.inStock)
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Hết hàng',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.danger,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Nút hành động nhanh.
            IconButton(
              tooltip: 'Sửa',
              icon: const Icon(Icons.edit_outlined,
                  color: AppColors.primary, size: 20),
              onPressed: onEdit,
            ),
            IconButton(
              tooltip: 'Xoá',
              icon: const Icon(Icons.delete_outline,
                  color: AppColors.danger, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// _EmptyManagement: hiển thị khi không có sản phẩm nào sau khi lọc.
class _EmptyManagement extends StatelessWidget {
  final String message;
  const _EmptyManagement({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined,
                size: 56, color: AppColors.textHint),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}