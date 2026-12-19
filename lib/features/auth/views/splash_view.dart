import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/routes/app_routes.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            final client = Get.find<SupabaseClient>();

            debugPrint(
              'SupabaseClient registered: '
              '${Get.isRegistered<SupabaseClient>()}',
            );

            debugPrint(
              'Same Supabase instance: '
              '${identical(client, Supabase.instance.client)}',
            );

            Get.offAllNamed(AppRoutes.login);
          },
          child: const Text('Test Navigation'),
        ),
      ),
    );
  }
}