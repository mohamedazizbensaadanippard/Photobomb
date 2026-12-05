import 'package:http/http.dart' as http;

import '../models/user.dart';
import '../utils/image_utils.dart';
import 'api_client.dart';

/// Routes /users/me.
class UserService {
  UserService(this._api);

  final ApiClient _api;

  Future<User> moi() async {
    final data = await _api.get('/users/me');
    return User.fromJson(data as Map<String, dynamic>);
  }

  /// Renvoie un nouveau token (l'email peut avoir changé) : à enregistrer.
  Future<AuthResponse> modifierProfil({
    required String nom,
    required String alias,
    required String email,
  }) async {
    final data = await _api.put('/users/me', {'nom': nom, 'alias': alias, 'email': email});
    return AuthResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<void> changerMotDePasse(String ancien, String nouveau) async {
    await _api.put('/users/me/mot-de-passe', {
      'ancienMotDePasse': ancien,
      'nouveauMotDePasse': nouveau,
    });
  }

  Future<User> changerPhotoProfil({required String chemin, required String nomFichier}) async {
    final fichier = await http.MultipartFile.fromPath(
      'fichier',
      chemin,
      filename: nomFichier,
      contentType: mediaTypeFromFilename(nomFichier),
    );
    final data = await _api.multipart('/users/me/photo-profil', fichier: fichier);
    return User.fromJson(data as Map<String, dynamic>);
  }
}
