import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../auth/viewmodels/auth_viewmodel.dart';

class DashboardView extends GetView<AuthViewModel> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vegham Admin'),
        actions: [
          Obx(
            () => TextButton.icon(
              onPressed: controller.isBusy.value ? null : controller.logout,
              icon: const Icon(Icons.logout),
              label: const Text('Logout'),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: const Center(child: Text('Admin Dashboard')),
    );
  }
}
