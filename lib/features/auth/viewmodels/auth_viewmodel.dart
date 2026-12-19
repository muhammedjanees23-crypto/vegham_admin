import 'dart:async';

import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../app/routes/app_routes.dart';
import '../models/admin_identity.dart';
import '../repositories/auth_repository.dart';

class AuthViewModel extends GetxController {
  AuthViewModel(this._repository);

  final AuthRepository _repository;
  final status = AdminAuthStatus.initial.obs;
  final isBusy = false.obs;
  final errorMessage = ''.obs;
  final admin = Rxn<AdminIdentity>();

  StreamSubscription<AuthState>? _authSubscription;

  bool get isAuthorized {
    final identity = admin.value;
    return status.value == AdminAuthStatus.authenticated &&
        identity != null &&
        _repository.currentSession?.user.id == identity.id;
  }

  bool get hasSession => _repository.currentSession != null;

  @override
  void onInit() {
    super.onInit();
    _authSubscription = _repository.authChanges.listen(
      _handleAuthChange,
      onError: (Object error, StackTrace stackTrace) {
        if (isBusy.value || status.value != AdminAuthStatus.authenticated) {
          return;
        }
        _clearAuthorization(AdminAuthStatus.verificationFailed);
        errorMessage.value = 'Your session could not be verified. Please try again.';
        _navigate(AppRoutes.splash);
      },
    );
  }

  Future<void> restoreSession() async {
    if (isBusy.value) return;
    isBusy.value = true;
    errorMessage.value = '';
    _clearAuthorization(AdminAuthStatus.checking);

    try {
      final identity = await _repository.restoreAdmin();
      if (identity == null) {
        status.value = AdminAuthStatus.signedOut;
        _navigate(AppRoutes.login);
      } else {
        _authorize(identity);
        _navigate(AppRoutes.dashboard);
      }
    } on AdminAccessDenied {
      await _rejectSession('This account does not have admin access.');
    } catch (_) {
      _clearAuthorization(AdminAuthStatus.verificationFailed);
      errorMessage.value = 'Could not verify your session. Check your connection and retry.';
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    if (isBusy.value) return;
    isBusy.value = true;
    errorMessage.value = '';
    _clearAuthorization(AdminAuthStatus.checking);

    try {
      await _repository.signIn(email: email, password: password);
      final identity = await _repository.verifyAdmin();
      _authorize(identity);
      _navigate(AppRoutes.dashboard);
    } on AdminAccessDenied {
      await _rejectSession('This account does not have admin access.');
    } on AuthException {
      await _rejectSession('Unable to sign in. Check your email, password and connection.');
    } catch (_) {
      await _rejectSession('Unable to verify admin access. Please try again.');
    } finally {
      isBusy.value = false;
    }
  }

  Future<void> logout() async {
    if (isBusy.value) return;
    isBusy.value = true;
    errorMessage.value = '';
    _clearAuthorization(AdminAuthStatus.signedOut);

    try {
      if (hasSession) await _repository.signOut();
      if (hasSession) {
        throw StateError('Session remains active');
      }
    } catch (_) {
      errorMessage.value = 'Sign-out could not be confirmed. Try clearing the session again.';
    } finally {
      _navigate(AppRoutes.login);
      isBusy.value = false;
    }
  }

  void _handleAuthChange(AuthState data) {
    // Initial restore and sign-in are explicitly verified by the methods above.
    if (data.event == AuthChangeEvent.signedOut) {
      _clearAuthorization(AdminAuthStatus.signedOut);
      if (!isBusy.value) _navigate(AppRoutes.login);
      return;
    }

    if (isBusy.value || status.value != AdminAuthStatus.authenticated) {
      return;
    }

    // Supabase refreshes its session automatically. Recheck privileges on
    // session refresh, user changes, or a new sign-in event.
    if (data.event == AuthChangeEvent.tokenRefreshed ||
        data.event == AuthChangeEvent.userUpdated ||
        data.event == AuthChangeEvent.signedIn) {
      unawaited(_revalidate());
    }
  }

  Future<void> _revalidate() async {
    if (isBusy.value) return;
    isBusy.value = true;
    _clearAuthorization(AdminAuthStatus.checking);

    try {
      final identity = await _repository.verifyAdmin();
      _authorize(identity);
      // Stay on the current protected route. If a direct URL request
      // sent us to splash during the recheck, resume the dashboard.
      if (Get.currentRoute == AppRoutes.splash ||
          Get.currentRoute == AppRoutes.login) {
        _navigate(AppRoutes.dashboard);
      }
    } on AdminAccessDenied {
      await _rejectSession('Your admin access is no longer available.');
    } catch (_) {
      _clearAuthorization(AdminAuthStatus.verificationFailed);
      errorMessage.value = 'Could not verify admin access. Please retry.';
      _navigate(AppRoutes.splash);
    } finally {
      isBusy.value = false;
    }
  }

  void _authorize(AdminIdentity identity) {
    if (_repository.currentSession?.user.id != identity.id) {
      throw const AdminAccessDenied();
    }
    admin.value = identity;
    status.value = AdminAuthStatus.authenticated;
  }

  void _clearAuthorization(AdminAuthStatus next) {
    status.value = next;
    admin.value = null;
  }

  Future<void> _rejectSession(String message) async {
    _clearAuthorization(AdminAuthStatus.signedOut);
    var signOutFailed = false;
    try {
      if (hasSession) await _repository.signOut();
      signOutFailed = hasSession;
    } catch (_) {
      signOutFailed = true;
    }

    errorMessage.value = signOutFailed
        ? '$message Sign-out could not be confirmed; clear the session and retry.'
        : message;
    _navigate(AppRoutes.login);
  }

  void _navigate(String route) {
    if (Get.key.currentState == null || Get.currentRoute == route) return;
    Get.offAllNamed(route);
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }
}
