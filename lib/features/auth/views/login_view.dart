import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_colors.dart';
import '../models/admin_identity.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/auth_brand.dart';
import '../widgets/auth_error_banner.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = Get.find<AuthViewModel>();

  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Handles a browser opening /login directly before the splash runs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _auth.status.value == AdminAuthStatus.initial) {
        _auth.restoreSession();
      }
    });
  }

  Future<void> _submit() async {
    if (_auth.isBusy.value || !(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();
    await _auth.login(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (mounted) _passwordController.clear();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 1000;
            final gap = wide ? 24.0 : 20.0;
            final minHeight =
                (constraints.maxHeight - gap * 2).clamp(0.0, double.infinity).toDouble();

            return SingleChildScrollView(
              padding: EdgeInsets.all(gap),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: minHeight),
                child: wide
                    ? IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Expanded(child: AuthBrandPanel()),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Center(child: _buildForm(context, wide)),
                            ),
                          ],
                        ),
                      )
                    : Center(child: _buildForm(context, wide)),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool wide) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 450),
      child: Card(
        child: Padding(
          padding: EdgeInsets.all(wide ? 36 : 24),
          child: Form(
            key: _formKey,
            child: Obx(() {
              final busy = _auth.isBusy.value;
              final error = _auth.errorMessage.value;

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!wide) ...[
                    const AuthBrand(compact: true),
                    const SizedBox(height: 28),
                  ],
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 17,
                            color: AppColors.darkGreen,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Administrator access',
                            style: text.labelMedium?.copyWith(color: AppColors.darkGreen),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Welcome back',
                    style: text.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign in to your admin workspace.',
                    style: text.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text('Email address', style: text.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _emailController,
                    enabled: !busy,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    decoration: const InputDecoration(
                      hintText: 'Enter your email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (value) {
                      final email = value?.trim() ?? '';
                      if (email.isEmpty) return 'Enter your email address.';
                      if (!GetUtils.isEmail(email)) return 'Enter a valid email address.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  Text('Password', style: text.labelLarge),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _passwordController,
                    enabled: !busy,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    enableSuggestions: false,
                    autofillHints: const [AutofillHints.password],
                    onFieldSubmitted: (_) => _submit(),
                    decoration: InputDecoration(
                      hintText: 'Enter your password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                        onPressed: busy
                            ? null
                            : () => setState(() {
                                  _obscurePassword = !_obscurePassword;
                                }),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? 'Enter your password.'
                        : null,
                  ),
                  if (error.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    AuthErrorBanner(message: error),
                  ],
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Sign in'),
                  ),
                  if (!busy && _auth.hasSession && !_auth.isAuthorized) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _auth.logout,
                      child: const Text('Clear existing session'),
                    ),
                  ],
                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Access restricted to authorized administrators.',
                          style: text.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}
