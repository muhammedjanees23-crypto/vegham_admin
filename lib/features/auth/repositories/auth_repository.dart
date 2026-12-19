import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/admin_identity.dart';

class AdminAccessDenied implements Exception {
  const AdminAccessDenied();
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get currentSession => _client.auth.currentSession;
  Stream<AuthState> get authChanges => _client.auth.onAuthStateChange;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    if (response.session == null) {
      throw const AdminAccessDenied();
    }
  }

  Future<AdminIdentity?> restoreAdmin() async {
    final session = currentSession;
    if (session == null) return null;
    if (session.isExpired) {
      await _client.auth.refreshSession();
    }
    if (currentSession == null) return null;
    return verifyAdmin();
  }

  Future<AdminIdentity> verifyAdmin() async {
    final user = currentSession?.user;
    if (user == null) throw const AdminAccessDenied();

    // Existing public.is_admin() RPC checks profiles.role server-side.
    final result = await _client.rpc('is_admin');

    // Never grant access for a false, null, or unexpected result, or if the
    // signed-in identity changed while the request was in progress.
    if (result != true || currentSession?.user.id != user.id) {
      throw const AdminAccessDenied();
    }

    return AdminIdentity(id: user.id, email: user.email ?? '');
  }

  Future<void> signOut() =>
      _client.auth.signOut(scope: SignOutScope.local);
}
