import 'package:get/get.dart';

import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/splash_view.dart';
import '../../features/auth/widgets/admin_route_gate.dart';
import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/dashboard/bindings/dashboard_binding.dart';
import '../middleware/admin_middleware.dart';
import '../../features/shops/bindings/shop_binding.dart';
import '../../features/shops/views/shop_list_view.dart';
import '../../features/products/bindings/product_binding.dart';
import '../../features/products/views/product_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.splash;

  static final List<GetPage<dynamic>> pages = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      middlewares: [LoginMiddleware()],
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const AdminRouteGate(child: DashboardView()),
      binding: DashboardBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.shops,
      page: () => const AdminRouteGate(child: ShopListView()),
      binding: ShopBinding(),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.products,
      page: () => const AdminRouteGate(child: ProductView(scope: 'products')),
      binding: ProductBinding(scope: 'products'),
      middlewares: [AdminMiddleware()],
    ),
    GetPage(
      name: AppRoutes.shopProducts,
      page: () => const AdminRouteGate(child: ProductView(scope: 'shop-products')),
      binding: ProductBinding(scope: 'shop-products'),
      middlewares: [AdminMiddleware()],
    ),
  ];
}
