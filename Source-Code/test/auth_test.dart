import 'package:flutter_test/flutter_test.dart';
import 'package:jobshield/core/constants/storage_keys.dart';
import 'package:jobshield/features/auth/data/datasources/local_auth_datasource.dart';
import 'package:jobshield/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:jobshield/features/auth/domain/usecases/password_validator.dart';
import 'package:jobshield/features/auth/presentation/providers/auth_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AuthValidator', () {
    test('validates email format', () {
      expect(AuthValidator.validateEmail(''), isNotNull);
      expect(AuthValidator.validateEmail('not-an-email'), isNotNull);
      expect(AuthValidator.validateEmail('user@example.com'), isNull);
    });

    test('enforces strong password rules', () {
      expect(AuthValidator.validateNewPassword('weak'), isNotNull);
      expect(AuthValidator.validateNewPassword('lowercase123!'), isNotNull);
      expect(AuthValidator.validateNewPassword('UPPERCASE123!'), isNotNull);
      expect(AuthValidator.validateNewPassword('NoNumberHere!'), isNotNull);
      expect(AuthValidator.validateNewPassword('NoSymbol1234'), isNotNull);
      expect(AuthValidator.validateNewPassword('StrongPass@1'), isNull);
    });

    test('checks confirm password matches', () {
      expect(
        AuthValidator.validateConfirmPassword('Other@123', 'Strong@123'),
        isNotNull,
      );
      expect(
        AuthValidator.validateConfirmPassword('Strong@123', 'Strong@123'),
        isNull,
      );
    });
  });

  group('AuthController & LocalAuthDataSource', () {
    test('registers with salted hash (no plaintext), logs in and logs out', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final controller = AuthController(
        repository: AuthRepositoryImpl(
          dataSource: LocalAuthDataSource(prefs),
        ),
      );

      final registered = await controller.register(
        fullName: 'Alex Morgan',
        email: 'alex@example.com',
        password: 'StrongPassword@1',
        confirmPassword: 'StrongPassword@1',
      );
      expect(registered, isTrue);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.currentUser?.firstName, 'Alex');

      // Plaintext password must never exist in persisted storage.
      final storedAccounts = prefs.getString(StorageKeys.authAccounts) ?? '';
      expect(storedAccounts, isNot(contains('StrongPassword@1')));

      // Logout clears session.
      await controller.logout();
      expect(controller.isAuthenticated, isFalse);

      // Duplicate registration is rejected.
      final duplicate = await controller.register(
        fullName: 'Alex Duplicate',
        email: 'alex@example.com',
        password: 'StrongPassword@1',
        confirmPassword: 'StrongPassword@1',
      );
      expect(duplicate, isFalse);
      expect(controller.errorMessage, isNotNull);

      // Wrong password fails login.
      final badLogin = await controller.login(
        email: 'alex@example.com',
        password: 'WrongPassword@9',
      );
      expect(badLogin, isFalse);

      // Valid login succeeds.
      final goodLogin = await controller.login(
        email: 'alex@example.com',
        password: 'StrongPassword@1',
      );
      expect(goodLogin, isTrue);
      expect(controller.isAuthenticated, isTrue);
    });
  });
}
