import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../features/auth/viewmodels/auth_viewmodel.dart';
import '../routes/app_routes.dart';

class AdminMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (Get.isRegistered<AuthViewModel>() &&
        Get.find<AuthViewModel>().isAuthorized) {
      return null;
    }
    // The splash page performs the asynchronous RPC verification.
    return const RouteSettings(name: AppRoutes.splash);
  }
}

class LoginMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (!Get.isRegistered<AuthViewModel>()) {
      return const RouteSettings(name: AppRoutes.splash);
    }
    final auth = Get.find<AuthViewModel>();
    if (auth.isAuthorized) {
      return const RouteSettings(name: AppRoutes.dashboard);
    }
    return null;
  }
}
