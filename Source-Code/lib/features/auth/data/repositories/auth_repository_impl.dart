import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/local_auth_datasource.dart';

/// Concrete [AuthRepository] backed by [LocalAuthDataSource].
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._dataSource});

  final LocalAuthDataSource _dataSource;

  @override
  Future<AuthUser?> getCurrentUser() => _dataSource.loadSession();

  @override
  Future<AuthUser> login({
    required String email,
    required String password,
  }) {
    return _dataSource.login(email: email, password: password);
  }

  @override
  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _dataSource.register(
      fullName: fullName,
      email: email,
      password: password,
    );
  }

  @override
  Future<void> logout() => _dataSource.clearSession();
}
