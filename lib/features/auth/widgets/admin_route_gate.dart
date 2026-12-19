import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../viewmodels/auth_viewmodel.dart';

/// Keeps protected content hidden while access is being rechecked.
/// Wrap each future protected view with the gate and AdminMiddleware.
class AdminRouteGate extends StatelessWidget {
  const AdminRouteGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthViewModel>();
    return Obx(() {
      if (auth.isAuthorized) return child;
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    });
  }
}
