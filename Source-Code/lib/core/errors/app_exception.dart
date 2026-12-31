/// Base exception type for domain and data layer errors.
class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => 'AppException($message)';
}

/// Thrown when reading or writing local device storage fails.
class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

/// Thrown when user-provided scan input fails validation rules.
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Thrown when local authentication or registration fails.
class AuthException extends AppException {
  const AuthException(super.message, {super.cause});
}
