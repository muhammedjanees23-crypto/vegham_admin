import 'package:get/get.dart';

import '../repositories/dashboard_repository.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardRepository>(() => DashboardRepository());
    Get.lazyPut<DashboardViewModel>(
      () => DashboardViewModel(Get.find<DashboardRepository>()),
    );
  }
}
