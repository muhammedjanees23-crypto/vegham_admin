import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<SupabaseClient>(
      Supabase.instance.client,
      permanent: true,
    );
  }
}