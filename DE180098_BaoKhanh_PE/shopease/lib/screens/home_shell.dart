// ============================================================
// File: home_shell.dart
// Mô tả: Màn hình chính sau khi đăng nhập.
//
// Chứa BottomNavigationBar với 5 tab:
//   - Sản phẩm (index 0).
//   - Quản lý (index 1) - search/filter/chọn nhiều/xoá hàng loạt.
//   - AI Assistant (index 2) - chat với AI để tư vấn sản phẩm.
//   - Giỏ hàng (index 3) - có Badge số lượng.
//   - Doanh thu (index 4).
//
// Sử dụng IndexedStack để giữ state của từng tab khi chuyển qua lại
// (không bị rebuild/reload lại từ đầu).
//
// FAB (Floating Action Button) chỉ hiển thị ở tab Sản phẩm để thêm
// sản phẩm mới.
//
// AppBar chỉ giữ tiêu đề + icon 3 gạch ở leading để mở Drawer.
// Các mục: Yêu thích / So sánh / Đơn hàng / Hồ sơ / Đăng xuất
// được đưa vào Drawer (sidebar) để gọn header.
// ============================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/compare_provider.dart';

import '../../routes/app_routes.dart';

import 'product/product_list_screen.dart';
import 'product/product_management_screen.dart';
import 'ai/ai_assistant_screen.dart';
import 'cart/cart_screen.dart';
import 'revenue/revenue_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// _currentIndex: index của tab đang được chọn (0, 1 hoặc 2).
  int _currentIndex = 0;

  /// _pages: danh sách 5 màn hình tương ứng với 5 tab.
  /// const để widget không bị tạo lại khi setState.
  final List<Widget> _pages = [
    const ProductListScreen(),
    const ProductManagementScreen(),
    const AIAssistantScreen(),
    const CartScreen(),
    const RevenueScreen(),
  ];

  /// _showLogoutDialog: dialog xác nhận trước khi logout.
  Future<void> _showLogoutDialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        context.go(AppRoutes.login);
      }
    }
  }

  /// Helper: đóng Drawer rồi mới push, tránh overlay drawer đè route mới.
  void _closeDrawerAnd(void Function() action) {
    Navigator.of(context).pop();
    action();
  }

  /// Chuyển tab theo index. Dùng chung cho cả BottomNavigationBar và Drawer
  /// để đảm bảo 2 chỗ luôn đồng bộ.
  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  /// Đóng drawer rồi chuyển tab (dùng cho các mục tab trong drawer).
  void _closeDrawerAndSelectTab(int index) {
    Navigator.of(context).pop();
    _selectTab(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar giờ chỉ có title + leading 3 gạch (Drawer tự handle).
      appBar: AppBar(
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'Menu',
            onPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
        // Bỏ leadingSpacing mặc định để icon canh sát mép trái nếu muốn.
        title: _buildAppBarTitle(_currentIndex),
        // actions: []  -- đã xoá các IconButton + PopupMenuButton.
      ),
      // Drawer bên trái, mở bằng icon 3 gạch (leading) hoặc vuốt từ mép trái.
      drawer: _buildDrawer(context),
      // Body chỉ build 1 page tại 1 thời điểm — tránh trùng Hero tag
      // giữa nhiều Material AppBar (BackButton/CloseButton Hero) khi
      // push route mới.
      body: _currentIndex < _pages.length
          ? KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: _pages[_currentIndex],
            )
          : const SizedBox.shrink(),
      // FAB chỉ hiện ở tab Sản phẩm (index 0).
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                context.push(AppRoutes.addProduct);
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm'),
            )
          : null,
      // Bottom Navigation Bar với 5 tab.
      bottomNavigationBar: Consumer<CartProvider>(
        builder: (context, cartProvider, child) {
          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _selectTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.store_outlined),
                selectedIcon: Icon(Icons.store),
                label: 'Sản phẩm',
              ),
              const NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(Icons.inventory_2),
                label: 'Quản lý',
              ),
              const NavigationDestination(
                icon: Icon(Icons.smart_toy_outlined),
                selectedIcon: Icon(Icons.smart_toy),
                label: 'AI',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: cartProvider.itemCount > 0,
                  label: Text('${cartProvider.itemCount}'),
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: cartProvider.itemCount > 0,
                  label: Text('${cartProvider.itemCount}'),
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Giỏ hàng',
              ),
              const NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Doanh thu',
              ),
            ],
          );
        },
      ),
    );
  }

  /// _buildDrawer: sidebar bên trái, chứa:
  ///   - Header: avatar + tên + email user (lấy từ AuthProvider).
  ///   - Section "Điều hướng nhanh": 3 tab giống BottomNavigationBar
  ///     (Sản phẩm / Giỏ hàng [badge] / Doanh thu), highlight tab hiện tại.
  ///   - Section "Tính năng": Yêu thích (badge), So sánh (badge),
  ///     Đơn hàng, Hồ sơ.
  ///   - Section "Tài khoản": Đăng xuất (đỏ).
  Widget _buildDrawer(BuildContext context) {
    final auth = context.watch<AuthProvider>().currentUser;
    final fav = context.watch<FavoriteProvider>();
    final cmp = context.watch<CompareProvider>();
    final cart = context.watch<CartProvider>();
    final color = Theme.of(context).colorScheme;

    return Drawer(
      // Bỏ nền mặc định của Drawer để áp dụng gradient cho header.
      child: SafeArea(
        child: Column(
          children: [
            // ---- Header: gradient + avatar + tên + email (compact, không dùng DrawerHeader để tránh chiếm chỗ) ----
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    color.primary,
                    color.primary.withValues(alpha: 0.7),
                  ],
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage: (auth?.avatar != null &&
                            auth!.avatar.isNotEmpty)
                        ? NetworkImage(auth.avatar)
                        : null,
                    child: (auth?.avatar == null || auth!.avatar.isEmpty)
                        ? Text(
                            (auth?.fullName != null &&
                                    auth!.fullName.isNotEmpty)
                                ? auth.fullName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          auth?.fullName ?? 'Người dùng',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth?.email ?? '',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ---- Phần list các item — bọc SingleChildScrollView để drawer luôn cuộn được ----
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- Section: Điều hướng nhanh (5 tab) ----
                    _DrawerSectionLabel('ĐIỀU HƯỚNG'),
                    // Tab 0: Sản phẩm.
                    _DrawerTile(
                      icon: Icons.store_outlined,
                      selectedIcon: Icons.store,
                      title: 'Sản phẩm',
                      selected: _currentIndex == 0,
                      onTap: () => _closeDrawerAndSelectTab(0),
                    ),
                    // Tab 1: Quản lý sản phẩm (search/filter/checkbox/xoá hàng loạt).
                    _DrawerTile(
                      icon: Icons.inventory_2_outlined,
                      selectedIcon: Icons.inventory_2,
                      title: 'Quản lý sản phẩm',
                      selected: _currentIndex == 1,
                      onTap: () => _closeDrawerAndSelectTab(1),
                    ),
                    // Tab 2: AI Shopping Assistant.
                    _DrawerTile(
                      icon: Icons.smart_toy_outlined,
                      selectedIcon: Icons.smart_toy,
                      title: 'AI Shopping Assistant',
                      selected: _currentIndex == 2,
                      onTap: () => _closeDrawerAndSelectTab(2),
                    ),
                    // Tab 3: Giỏ hàng (có badge số lượng từ CartProvider).
                    _DrawerTile(
                      icon: Icons.shopping_cart_outlined,
                      selectedIcon: Icons.shopping_cart,
                      title: 'Giỏ hàng',
                      selected: _currentIndex == 3,
                      badge: cart.itemCount > 0
                          ? '${cart.itemCount}'
                          : null,
                      badgeColor: Colors.amber,
                      badgeTextColor: Colors.black,
                      onTap: () => _closeDrawerAndSelectTab(3),
                    ),
                    // Tab 4: Doanh thu.
                    _DrawerTile(
                      icon: Icons.bar_chart_outlined,
                      selectedIcon: Icons.bar_chart,
                      title: 'Doanh thu',
                      selected: _currentIndex == 4,
                      onTap: () => _closeDrawerAndSelectTab(4),
                    ),

                    const Divider(height: 1),

                    // ---- Section: Tính năng (chỉ giữ các mục KHÔNG trùng với Điều hướng) ----
                    _DrawerSectionLabel('TÍNH NĂNG'),
                    _DrawerTile(
                      icon: Icons.favorite_outline,
                      selectedIcon: Icons.favorite,
                      title: 'Sản phẩm yêu thích',
                      badge: fav.count > 0 ? '${fav.count}' : null,
                      badgeColor: Colors.redAccent,
                      onTap: () => _closeDrawerAnd(
                          () => context.push(AppRoutes.favorites)),
                    ),
                    _DrawerTile(
                      icon: Icons.compare_arrows_outlined,
                      selectedIcon: Icons.compare_arrows,
                      title: 'So sánh sản phẩm',
                      badge: cmp.selected.isNotEmpty
                          ? '${cmp.selected.length}'
                          : null,
                      badgeColor: Colors.amber,
                      badgeTextColor: Colors.black,
                      onTap: () => _closeDrawerAnd(
                          () => context.push(AppRoutes.compare)),
                    ),
                    _DrawerTile(
                      icon: Icons.receipt_long_outlined,
                      selectedIcon: Icons.receipt_long,
                      title: 'Đơn hàng của tôi',
                      onTap: () => _closeDrawerAnd(
                          () => context.push(AppRoutes.orderHistory)),
                    ),
                    _DrawerTile(
                      icon: Icons.person_outline,
                      selectedIcon: Icons.person,
                      title: 'Thông tin cá nhân',
                      onTap: () => _closeDrawerAnd(
                          () => context.push(AppRoutes.userProfile)),
                    ),

                    const Divider(height: 1),

                    // ---- Section: Tài khoản ----
                    _DrawerSectionLabel('TÀI KHOẢN'),
                    _DrawerTile(
                      icon: Icons.logout,
                      title: 'Đăng xuất',
                      color: Colors.red,
                      onTap: () {
                        // Đóng drawer trước, rồi mới hiện dialog để tránh overlay chồng.
                        Navigator.of(context).pop();
                        _showLogoutDialog();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// _buildAppBarTitle: title AppBar tuỳ biến theo tab.
  /// Tab AI (index 2) có icon + title đặc trưng; các tab khác dùng text thường.
  Widget _buildAppBarTitle(int index) {
    if (index == 2) {
      return const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.smart_toy, size: 22),
          SizedBox(width: 8),
          Text('AI Shopping Assistant'),
        ],
      );
    }
    return Text(_getTitle(index));
  }

  /// _getTitle: trả về tiêu đề AppBar tương ứng với tab.
  String _getTitle(int index) {
    switch (index) {
      case 0:
        return 'ShopEase - Sản phẩm';
      case 1:
        return 'Quản lý sản phẩm';
      case 2:
        return 'AI Shopping Assistant';
      case 3:
        return 'Giỏ hàng';
      case 4:
        return 'Doanh thu';
      default:
        return 'ShopEase';
    }
  }
}

/// _DrawerTile: một item trong Drawer, có thể tuỳ chọn badge số lượng
/// và trạng thái `selected` (highlight nền khi đang active — dùng cho tab).
class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final IconData? selectedIcon;
  final String title;
  final VoidCallback onTap;
  final String? badge;
  final Color? badgeColor;
  final Color? badgeTextColor;
  final Color? color;
  final bool selected;

  const _DrawerTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.selectedIcon,
    this.badge,
    this.badgeColor,
    this.badgeTextColor,
    this.color,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = color;
    final scheme = Theme.of(context).colorScheme;
    // Màu nền + màu chữ khi selected: dùng màu primary với alpha thấp.
    final highlightBg = selected
        ? scheme.primary.withValues(alpha: 0.12)
        : null;
    final highlightFg =
        selected ? scheme.primary : c;

    return ListTile(
      selected: selected,
      selectedTileColor: highlightBg,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            )
          : null,
      leading: Icon(
        selected && selectedIcon != null ? selectedIcon! : icon,
        color: highlightFg,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: highlightFg,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      trailing: (badge != null)
          ? Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: badgeColor ?? Colors.redAccent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                badge!,
                style: TextStyle(
                  color: badgeTextColor ?? Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}

/// _DrawerSectionLabel: nhãn phân nhóm trong Drawer (header nhỏ, in hoa, mờ).
class _DrawerSectionLabel extends StatelessWidget {
  final String text;
  const _DrawerSectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.onSurface.withValues(
                alpha: 0.55,
              ),
        ),
      ),
    );
  }
}
