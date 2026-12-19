import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/auth_repository.dart';
import '../viewmodels/auth_viewmodel.dart';

class AuthBinding extends Bindings {
  @override
  void dependencies() {
    // Auth spans every route; keep one repository and one session manager.
    Get.put<AuthRepository>(
      AuthRepository(Get.find<SupabaseClient>()),
      permanent: true,
    );
    Get.put<AuthViewModel>(
      AuthViewModel(Get.find<AuthRepository>()),
      permanent: true,
    );
  }
}
