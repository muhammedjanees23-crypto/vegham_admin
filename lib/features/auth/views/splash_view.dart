import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../models/admin_identity.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/auth_brand.dart';
import '../widgets/auth_error_banner.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  final _auth = Get.find<AuthViewModel>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // When redirected here after a failed background verification, show
      // the retry UI instead of immediately repeating a failing operation.
      if (_auth.status.value != AdminAuthStatus.verificationFailed) {
        _auth.restoreSession();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Obx(() {
                    final failed =
                        _auth.status.value == AdminAuthStatus.verificationFailed;
                    final busy = _auth.isBusy.value;
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: AuthBrand()),
                        const SizedBox(height: 36),
                        if (failed) ...[
                          Text(
                            'Unable to verify access',
                            textAlign: TextAlign.center,
                            style: text.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          AuthErrorBanner(message: _auth.errorMessage.value),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: busy ? null : _auth.restoreSession,
                            child: const Text('Try again'),
                          ),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: busy ? null : _auth.logout,
                            child: const Text('Return to sign in'),
                          ),
                        ] else ...[
                          const Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 3),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Verifying your access…',
                            style: text.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Please wait while we check your session.',
                            style: text.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
