import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/app_exception.dart';
import '../../domain/entities/auth_user.dart';

/// Local offline account store persisting only salted, stretched SHA-256 hashes.
/// Never stores plaintext passwords.
class LocalAuthDataSource {
  LocalAuthDataSource(this._prefs);

  final SharedPreferences _prefs;
  static const int _hashRounds = 2000;

  static String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String _hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt:$password');
    for (var i = 0; i < _hashRounds; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  List<Map<String, dynamic>> _loadAccounts() {
    final raw = _prefs.getString(StorageKeys.authAccounts);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> _saveAccounts(List<Map<String, dynamic>> accounts) async {
    await _prefs.setString(StorageKeys.authAccounts, jsonEncode(accounts));
  }

  AuthUser _userFromMap(Map<String, dynamic> map) {
    return AuthUser(
      id: map['id'] as String? ?? '',
      fullName: map['fullName'] as String? ?? '',
      email: map['email'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Future<AuthUser?> loadSession() async {
    final currentEmail = _prefs.getString(StorageKeys.authCurrentUser);
    if (currentEmail == null || currentEmail.isEmpty) return null;
    try {
      final accounts = _loadAccounts();
      for (final account in accounts) {
        if ((account['email'] as String? ?? '').toLowerCase() ==
            currentEmail.toLowerCase()) {
          return _userFromMap(account);
        }
      }
      return null;
    } catch (error) {
      throw StorageException('Failed to restore session.', cause: error);
    }
  }

  Future<AuthUser> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();

    final exists = accounts.any(
      (item) => (item['email'] as String? ?? '').toLowerCase() == normalizedEmail,
    );
    if (exists) {
      throw const AuthException('An account with this email already exists.');
    }

    final salt = _generateSalt();
    final passwordHash = _hashPassword(password, salt);
    final now = DateTime.now();

    final record = <String, dynamic>{
      'id': 'usr_${now.microsecondsSinceEpoch}',
      'fullName': fullName.trim(),
      'email': normalizedEmail,
      'salt': salt,
      'passwordHash': passwordHash,
      'createdAt': now.toIso8601String(),
    };

    accounts.add(record);
    await _saveAccounts(accounts);
    await _prefs.setString(StorageKeys.authCurrentUser, normalizedEmail);
    return _userFromMap(record);
  }

  Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();

    Map<String, dynamic>? match;
    for (final account in accounts) {
      if ((account['email'] as String? ?? '').toLowerCase() ==
          normalizedEmail) {
        match = account;
        break;
      }
    }

    if (match == null) {
      throw const AuthException('Invalid email or password.');
    }

    final salt = match['salt'] as String? ?? '';
    final expectedHash = match['passwordHash'] as String? ?? '';
    final candidateHash = _hashPassword(password, salt);

    if (!_constantTimeEquals(candidateHash, expectedHash)) {
      throw const AuthException('Invalid email or password.');
    }

    await _prefs.setString(StorageKeys.authCurrentUser, normalizedEmail);
    return _userFromMap(match);
  }

  Future<void> clearSession() async {
    await _prefs.remove(StorageKeys.authCurrentUser);
  }
}
