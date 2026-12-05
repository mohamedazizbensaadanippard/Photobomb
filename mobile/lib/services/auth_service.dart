import '../models/user.dart';
import 'api_client.dart';

/// Routes publiques /auth.
class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<AuthResponse> login(String email, String motDePasse) async {
    final data = await _api.post('/auth/login', {
      'email': email.trim(),
      'motDePasse': motDePasse,
    });
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<AuthResponse> register({
    required String nom,
    required String alias,
    required String email,
    required String motDePasse,
  }) async {
    final data = await _api.post('/auth/register', {
      'nom': nom.trim(),
      'alias': alias.trim(),
      'email': email.trim(),
      'motDePasse': motDePasse,
    });
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }
}
