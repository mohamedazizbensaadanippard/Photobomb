import 'package:flutter/foundation.dart';

import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';
import '../services/user_service.dart';

enum AuthStatus { inconnu, connecte, deconnecte }

/// Session de l'utilisateur : token (stockage sécurisé), utilisateur courant, déconnexion.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._authService,
    required this._userService,
    required TokenStorage storage,
  }) : _storage = storage; // ignore: prefer_initializing_formals

  final AuthService _authService;
  final UserService _userService;
  final TokenStorage _storage;

  AuthStatus _status = AuthStatus.inconnu;
  User? _user;
  bool _sessionExpiree = false;

  /// Appelé à chaque déconnexion (vider les photos, vider la pile de navigation...).
  VoidCallback? onLoggedOut;

  AuthStatus get status => _status;
  User? get user => _user;
  bool get estConnecte => _status == AuthStatus.connecte;

  /// Vrai quand la déconnexion vient d'un 401 : l'écran de connexion l'explique.
  bool get sessionExpiree => _sessionExpiree;

  /// Au démarrage : reprend la session enregistrée (le token survit au redémarrage).
  Future<void> init() async {
    final token = await _storage.readToken();
    if (token == null) {
      _status = AuthStatus.deconnecte;
      notifyListeners();
      return;
    }
    _user = await _storage.readUser();
    if (_user != null) {
      _status = AuthStatus.connecte;
      notifyListeners();
    }
    // Vérifie le token et rafraîchit le profil. Un 401 déconnecte via ApiClient.onUnauthorized.
    try {
      final frais = await _userService.moi();
      if (_status == AuthStatus.deconnecte) return;
      _user = frais;
      await _storage.saveUser(frais);
      _status = AuthStatus.connecte;
    } on ApiException catch (e) {
      // Hors ligne : on garde le profil en cache. Sans cache, on retourne à la connexion.
      if (e.status != 401 && _user == null) _status = AuthStatus.deconnecte;
    }
    notifyListeners();
  }

  Future<void> login(String email, String motDePasse) async {
    _sessionExpiree = false;
    await ouvrirSession(await _authService.login(email, motDePasse));
  }

  /// Après l'inscription l'utilisateur est directement connecté.
  Future<void> register({
    required String nom,
    required String alias,
    required String email,
    required String motDePasse,
  }) async {
    _sessionExpiree = false;
    await ouvrirSession(await _authService.register(
      nom: nom,
      alias: alias,
      email: email,
      motDePasse: motDePasse,
    ));
  }

  /// Enregistre { token, user } (login, inscription, modification du profil).
  Future<void> ouvrirSession(AuthResponse reponse) async {
    await _storage.saveToken(reponse.token);
    await _storage.saveUser(reponse.user);
    _user = reponse.user;
    _status = AuthStatus.connecte;
    notifyListeners();
  }

  /// Met à jour l'utilisateur sans changer le token (photo de profil).
  Future<void> mettreAJourUser(User user) async {
    await _storage.saveUser(user);
    _user = user;
    notifyListeners();
  }

  /// Déconnexion : supprime le token, vide la navigation, retour à l'écran de connexion.
  Future<void> logout({bool expiree = false}) async {
    if (_status == AuthStatus.deconnecte) return; // plusieurs 401 en parallèle
    _status = AuthStatus.deconnecte;
    _user = null;
    _sessionExpiree = expiree;
    await _storage.clear();
    onLoggedOut?.call();
    notifyListeners();
  }

  /// Branché sur ApiClient.onUnauthorized : tout 401 sur une route protégée déconnecte.
  void gererNonAutorise() {
    logout(expiree: true);
  }
}
