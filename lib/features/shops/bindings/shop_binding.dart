import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/shop_repository.dart';
import '../viewmodels/shop_viewmodel.dart';

class ShopBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ShopRepository>(() => ShopRepository(Get.find<SupabaseClient>()));
    Get.lazyPut<ShopViewModel>(() => ShopViewModel(Get.find<ShopRepository>(), Get.find<SupabaseClient>()));
  }
}
