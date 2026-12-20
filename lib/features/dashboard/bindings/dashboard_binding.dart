import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/dashboard_repository.dart';
import '../viewmodels/dashboard_viewmodel.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardRepository>(
      () => DashboardRepository(Get.find<SupabaseClient>()),
    );
    Get.lazyPut<DashboardViewModel>(
      () => DashboardViewModel(Get.find<DashboardRepository>(), Get.find<SupabaseClient>()),
    );
  }
}
