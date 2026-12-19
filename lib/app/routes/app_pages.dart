import 'package:get/get.dart';

import '../../features/auth/views/login_view.dart';
import '../../features/auth/views/splash_view.dart';
import '../../features/auth/widgets/admin_route_gate.dart';
import '../../features/dashboard/views/dashboard_view.dart';
import '../../features/dashboard/bindings/dashboard_binding.dart';
import '../middleware/admin_middleware.dart';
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
  ];
}
