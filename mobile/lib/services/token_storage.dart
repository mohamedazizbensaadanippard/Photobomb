import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/user.dart';

/// Stockage de la session (token JWT + dernier utilisateur connu).
abstract class TokenStorage {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<User?> readUser();
  Future<void> saveUser(User user);
  Future<void> clear();
}

/// Implémentation sécurisée (Keystore Android / Keychain iOS).
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const _cleToken = 'jwt_token';
  static const _cleUser = 'user_json';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _cleToken);

  @override
  Future<void> saveToken(String token) => _storage.write(key: _cleToken, value: token);

  @override
  Future<User?> readUser() async {
    final brut = await _storage.read(key: _cleUser);
    if (brut == null) return null;
    try {
      return User.fromJson(jsonDecode(brut) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveUser(User user) =>
      _storage.write(key: _cleUser, value: jsonEncode(user.toJson()));

  @override
  Future<void> clear() async {
    await _storage.delete(key: _cleToken);
    await _storage.delete(key: _cleUser);
  }
}
