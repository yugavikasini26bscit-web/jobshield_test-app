/// Strength evaluation breakdown for a candidate password.
class PasswordStrength {
  const PasswordStrength({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecialChar,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecialChar;

  int get score {
    var total = 0;
    if (hasMinLength) total++;
    if (hasUppercase) total++;
    if (hasLowercase) total++;
    if (hasDigit) total++;
    if (hasSpecialChar) total++;
    return total;
  }

  bool get isValid =>
      hasMinLength &&
      hasUppercase &&
      hasLowercase &&
      hasDigit &&
      hasSpecialChar;

  String get label => switch (score) {
    <= 1 => 'Very weak',
    2 => 'Weak',
    3 => 'Fair',
    4 => 'Strong',
    _ => 'Very strong',
  };
}

/// Centralized validation rules for authentication forms.
abstract final class AuthValidator {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _uppercaseRegex = RegExp(r'[A-Z]');
  static final RegExp _lowercaseRegex = RegExp(r'[a-z]');
  static final RegExp _digitRegex = RegExp(r'\d');
  static final RegExp _specialRegex = RegExp(
    r'[!@#\$%^&*(),.?":{}|<>_\-+=\[\]\\\/~`;' "'" r']',
  );

  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your full name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    if (trimmed.length > 60) return 'Name is too long';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Enter your email address';
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static PasswordStrength evaluatePassword(String value) {
    return PasswordStrength(
      hasMinLength: value.length >= 8,
      hasUppercase: _uppercaseRegex.hasMatch(value),
      hasLowercase: _lowercaseRegex.hasMatch(value),
      hasDigit: _digitRegex.hasMatch(value),
      hasSpecialChar: _specialRegex.hasMatch(value),
    );
  }

  static String? validateLoginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Enter your password';
    if (value.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  static String? validateNewPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Create a password';
    final strength = evaluatePassword(password);
    if (!strength.hasMinLength) {
      return 'Use at least 8 characters';
    }
    if (!strength.hasUppercase) {
      return 'Add at least one uppercase letter (A-Z)';
    }
    if (!strength.hasLowercase) {
      return 'Add at least one lowercase letter (a-z)';
    }
    if (!strength.hasDigit) {
      return 'Add at least one number (0-9)';
    }
    if (!strength.hasSpecialChar) {
      return 'Add at least one symbol (e.g. !@#\$%)';
    }
    return null;
  }

  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != password) return 'Passwords do not match';
    return null;
  }
}
