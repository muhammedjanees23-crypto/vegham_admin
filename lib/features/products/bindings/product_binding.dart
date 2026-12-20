import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/product_repository.dart';
import '../viewmodels/product_viewmodel.dart';

class ProductBinding extends Bindings {
  ProductBinding({required this.scope});
  final String scope;

  @override
  void dependencies() {
    Get.lazyPut<ProductRepository>(
      () => ProductRepository(Get.find<SupabaseClient>()),
      tag: scope,
    );
    Get.lazyPut<ProductViewModel>(
      () => ProductViewModel(Get.find<ProductRepository>(tag: scope), Get.find<SupabaseClient>(), scope),
      tag: scope,
    );
  }
}
