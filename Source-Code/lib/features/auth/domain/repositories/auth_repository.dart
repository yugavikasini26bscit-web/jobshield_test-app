import '../entities/auth_user.dart';

/// Abstract contract for authentication and session persistence.
abstract interface class AuthRepository {
  Future<AuthUser?> getCurrentUser();

  Future<AuthUser> login({
    required String email,
    required String password,
  });

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<void> logout();
}
