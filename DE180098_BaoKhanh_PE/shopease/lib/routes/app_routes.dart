// ============================================================
// File: app_routes.dart
// Mô tả: Cấu hình điều hướng (navigation) cho toàn bộ ShopEase.
//
// Sử dụng package `go_router`:
//   - Khai báo các "route" (đường dẫn URL).
//   - Hỗ trợ "redirect" - chuyển hướng tự động dựa vào trạng thái đăng nhập.
//
// Logic redirect:
//   - Nếu chưa đăng nhập (không có token) và đang vào route không phải auth
//     -> chuyển về /login.
//   - Nếu đã đăng nhập mà vào /login hoặc /register -> chuyển về / (home).
// ============================================================

import 'package:go_router/go_router.dart';

import 'auth_bridge.dart';
import '../services/storage_service.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home_shell.dart';
import '../screens/product/product_detail_screen.dart';
import '../screens/product/add_product_screen.dart';
import '../screens/product/edit_product_screen.dart';
import '../screens/product/product_management_screen.dart';
import '../screens/order/order_history_screen.dart';
import '../screens/profile/user_profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/favorite/favorite_screen.dart';
import '../screens/compare/compare_screen.dart';
import '../screens/ai/ai_assistant_screen.dart';

class AppRoutes {
  // Tên các route (dễ tham chiếu thay vì viết chuỗi).
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String productList = '/'; // alias cho home.
  static const String productDetail = '/product/detail';
  static const String addProduct = '/product/add';
  static const String editProduct = '/product/edit';
  static const String productManagement = '/product/manage';
  static const String aiAssistant = '/ai-assistant';
  static const String userProfile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String orderHistory = '/orders';
  static const String favorites = '/favorites';
  static const String compare = '/compare';

  /// router: cấu hình GoRouter chính.
  ///
  /// - initialLocation: route khởi đầu khi mở app (/ = Home).
  /// - refreshListenable: lắng nghe authRefreshNotifier (từ auth_bridge.dart)
  ///   để tự refresh router khi trạng thái đăng nhập đổi (login/logout).
  ///   Khi đó, redirect được chạy lại và GoRouter tự điều hướng.
  /// - redirect: hàm async quyết định có chuyển hướng hay không.
  /// - routes: danh sách các màn hình.
  static final GoRouter router = GoRouter(
    initialLocation: home,
    refreshListenable: authRefreshNotifier,

    /// redirect: chạy mỗi khi user navigate tới 1 route HOẶC khi
    /// refreshListenable phát signal (login/logout).
    /// state.matchedLocation: đường dẫn hiện tại.
    /// Trả về: null (không redirect), hoặc String (đường dẫn mới).
    redirect: (context, state) async {
      // Kiểm tra token có trong SharedPreferences hay không.
      final token = await StorageService.getToken();
      final isLoggedIn = token != null && token.isNotEmpty;

      // Có đang vào trang auth không?
      final isGoingToAuth = state.matchedLocation == login ||
          state.matchedLocation == register;

      // Rule 1: Chưa login mà vào route không phải auth -> về /login.
      if (!isLoggedIn && !isGoingToAuth) return login;

      // Rule 2: Đã login mà vào /login hoặc /register -> về / (home).
      if (isLoggedIn && isGoingToAuth) return home;

      // Rule 3: Cho phép đi tiếp.
      return null;
    },

    /// routes: danh sách các màn hình.
    /// path: URL.
    /// builder: hàm tạo widget cho màn hình đó.
    /// state.extra: dữ liệu truyền kèm khi navigate (vd: ProductModel).
    routes: [
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeShell(),
      ),
      // Product detail nhận product qua state.extra.
      GoRoute(
        path: productDetail,
        name: 'productDetail',
        builder: (context, state) {
          final product = state.extra;
          return ProductDetailScreen(product: product);
        },
      ),
      GoRoute(
        path: addProduct,
        name: 'addProduct',
        builder: (context, state) => const AddProductScreen(),
      ),
      // Edit nhận product qua state.extra.
      GoRoute(
        path: editProduct,
        name: 'editProduct',
        builder: (context, state) {
          final product = state.extra;
          if (product == null) return const HomeShell();
          return EditProductScreen(product: product as dynamic);
        },
      ),
      // Quản lý sản phẩm (search/filter/chọn nhiều/xoá hàng loạt).
      GoRoute(
        path: productManagement,
        name: 'productManagement',
        builder: (context, state) => const ProductManagementScreen(),
      ),
      // Profile.
      GoRoute(
        path: userProfile,
        name: 'userProfile',
        builder: (context, state) => const UserProfileScreen(),
      ),
      GoRoute(
        path: editProfile,
        name: 'editProfile',
        builder: (context, state) => const EditProfileScreen(),
      ),
      // Order history.
      GoRoute(
        path: orderHistory,
        name: 'orderHistory',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      // Favorites.
      GoRoute(
        path: favorites,
        name: 'favorites',
        builder: (context, state) => const FavoriteScreen(),
      ),
      // Compare.
      GoRoute(
        path: compare,
        name: 'compare',
        builder: (context, state) => const CompareScreen(),
      ),
      // AI Shopping Assistant.
      GoRoute(
        path: aiAssistant,
        name: 'aiAssistant',
        builder: (context, state) => const AIAssistantScreen(),
      ),
    ],
  );
}