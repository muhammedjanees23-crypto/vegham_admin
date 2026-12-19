class AdminIdentity {
  const AdminIdentity({required this.id, required this.email});

  final String id;
  final String email;
}

enum AdminAuthStatus {
  initial,
  checking,
  authenticated,
  signedOut,
  verificationFailed,
}
