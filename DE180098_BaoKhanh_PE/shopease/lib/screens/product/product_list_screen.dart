// ============================================================
// File: product_list_screen.dart
// Mô tả: Màn hình hiển thị danh sách sản phẩm (Tab 0 trong HomeShell).
//
// Tính năng:
//   - TextField tìm kiếm realtime (filter client-side).
//   - Dropdown sắp xếp theo giá (tăng/giảm dần).
//   - RefreshIndicator kéo xuống để reload.
//   - Tap vào sản phẩm -> mở chi tiết.
//   - Tap nút "Thêm giỏ" -> SnackBar thông báo.
//   - Empty state nếu danh sách rỗng.
//
// Dữ liệu từ ProductProvider (lấy từ API).
// Style: header gradient compact + search bar + product cards.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/product_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/compare_provider.dart';

import '../../widgets/product_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/filter_sheet.dart';

import '../../routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_snackbar.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ============================================================
        // Phần 1: Header gradient + search bar.
        // ============================================================
        Container(
          padding: EdgeInsets.fromLTRB(
            16,
            MediaQuery.of(context).padding.top > 0 ? 8 : 12,
            16,
            16,
          ),
          decoration: const BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'ShopEase',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Khám phá sản phẩm hot hôm nay',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              // Search bar.
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm kiếm sản phẩm...',
                    hintStyle: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 14,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.clear,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              context
                                  .read<ProductProvider>()
                                  .setSearchQuery('');
                              setState(() {});
                            },
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 16,
                    ),
                  ),
                  onChanged: (value) {
                    context.read<ProductProvider>().setSearchQuery(value);
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        ),

        // ============================================================
        // Phần 2: Sort row + nút Filter.
        // ============================================================
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              const Icon(Icons.sort, size: 18, color: AppColors.textSecondary),
              const SizedBox(width: 6),
              const Text(
                'Sắp xếp:',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Consumer<ProductProvider>(
                  builder: (context, provider, child) {
                    return DropdownButton<SortType>(
                      value: provider.sortType,
                      isExpanded: true,
                      underline: const SizedBox.shrink(),
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primary,
                      ),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                      onChanged: (SortType? newValue) {
                        if (newValue != null) {
                          provider.setSortType(newValue);
                          provider.loadProducts();
                        }
                      },
                      items: const [
                        DropdownMenuItem(
                          value: SortType.none,
                          child: Text('Mặc định'),
                        ),
                        DropdownMenuItem(
                          value: SortType.priceAsc,
                          child: Text('Giá tăng dần'),
                        ),
                        DropdownMenuItem(
                          value: SortType.priceDesc,
                          child: Text('Giá giảm dần'),
                        ),
                        DropdownMenuItem(
                          value: SortType.rating,
                          child: Text('Đánh giá cao'),
                        ),
                        DropdownMenuItem(
                          value: SortType.newest,
                          child: Text('Mới nhất'),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: 6),
              // Nút mở filter sheet.
              Consumer<ProductProvider>(
                builder: (context, p, _) {
                  final activeCount = [
                    if (p.category != null) 1,
                    if (p.brand != null) 1,
                    if (p.minPrice != null) 1,
                    if (p.maxPrice != null) 1,
                    if (p.inStockOnly) 1,
                  ].fold(0, (a, b) => a + b);
                  return Stack(
                    children: [
                      IconButton(
                        tooltip: 'Lọc nâng cao',
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const FilterSheet(),
                          );
                        },
                        icon: const Icon(Icons.tune,
                            color: AppColors.primary),
                      ),
                      if (activeCount > 0)
                        Positioned(
                          right: 4,
                          top: 4,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppColors.danger,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$activeCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),

        // ============================================================
        // Phần 3: Danh sách sản phẩm.
        // ============================================================
        Expanded(
          child: Consumer<ProductProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              final products = provider.products;

              if (products.isEmpty) {
                return EmptyState(
                  icon: Icons.shopping_basket_outlined,
                  title: _searchController.text.isNotEmpty
                      ? 'Không tìm thấy sản phẩm'
                      : 'Không có sản phẩm',
                  message: _searchController.text.isNotEmpty
                      ? 'Thử tìm kiếm với từ khóa khác.'
                      : 'Chưa có sản phẩm nào trong cửa hàng. '
                          'Hãy thêm sản phẩm mới!',
                  actionLabel:
                      _searchController.text.isEmpty ? 'Thêm sản phẩm' : null,
                  onAction: _searchController.text.isEmpty
                      ? () {
                          context.push(AppRoutes.addProduct);
                        }
                      : null,
                );
              }

              return RefreshIndicator(
                onRefresh: () => provider.loadProducts(),
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 80),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProductCard(
                        product: product,
                        onTap: () {
                          context.push(
                            AppRoutes.productDetail,
                            extra: product,
                          );
                        },
                        onAddToCart: () {
                          context.read<CartProvider>().addToCart(product);
                          AppSnackBar.success(
                            context,
                            'Đã thêm "${product.name}" vào giỏ hàng',
                          );
                        },
                        onToggleCompare: () {
                          final cp = context.read<CompareProvider>();
                          final wasSelected = cp.contains(product.id);
                          cp.toggle(product);
                          final nowSelected = !wasSelected;
                          // Đủ 2 sản phẩm -> tự động mở trang so sánh.
                          if (nowSelected && cp.canCompare) {
                            context.push(AppRoutes.compare);
                            return;
                          }
                          AppSnackBar.info(
                            context,
                            nowSelected
                                ? 'Đã thêm vào so sánh'
                                : 'Đã bỏ khỏi so sánh',
                          );
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
