import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import '../models/album.dart';
import '../models/photo.dart';
import '../models/commentaire.dart';

// Utilisateur connecte (garde en memoire : si l'application est fermee, il faut se reconnecter)
class Session {
  static String? token;
  static int? userId;
  static String nom = '';
  static String alias = '';
  static String email = '';
  static String bio = '';
  static String? photoProfil; // nom du fichier dans uploads/ (ou null)

  // Garde les infos renvoyees par le serveur (connexion ou modification du profil)
  static void remplir(Map<String, dynamic> data) {
    userId = data['id'];
    nom = data['nom'] ?? '';
    alias = data['alias'] ?? '';
    email = data['email'] ?? '';
    bio = data['bio'] ?? '';
    photoProfil = data['photoProfil'];
  }

  static void vider() {
    token = null;
    userId = null;
    nom = '';
    alias = '';
    email = '';
    bio = '';
    photoProfil = null;
  }
}

class ApiService {
  // Pour tester sur un VRAI telephone : mettre ici l'adresse IP de l'ordinateur
  // qui fait tourner le backend (ex : '192.168.1.20'), voir README.md.
  // Laisser null pour l'emulateur Android ou Chrome.
  static const String? ipOrdinateur = null;

  static String get baseUrl {
    if (ipOrdinateur != null) {
      return 'http://$ipOrdinateur:8080/api'; // vrai telephone, meme Wi-Fi que l'ordinateur
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080/api'; // emulateur Android
    }
    return 'http://localhost:8080/api'; // Chrome
  }

  static String imageUrl(String nomFichier) =>
      '${baseUrl.replaceAll('/api', '')}/uploads/$nomFichier';

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (Session.token != null) 'Authorization': 'Bearer ${Session.token}',
      };

  // Erreurs : 401 = jeton expire, sinon message du serveur
  static void _verifier(http.Response response, String messageParDefaut) {
    if (response.statusCode == 401) {
      throw Exception('Session expirée, reconnectez-vous.');
    }
    if (response.statusCode >= 400) {
      String message = messageParDefaut;
      try {
        final data = json.decode(utf8.decode(response.bodyBytes));
        message = data['message'] ?? messageParDefaut;
      } catch (_) {}
      throw Exception(message);
    }
  }

  static dynamic _json(http.Response r) => json.decode(utf8.decode(r.bodyBytes));

  // ---------- Authentification ----------

  static Future<void> login(String email, String motDePasse) async {
    final response = await http
        .post(Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'email': email, 'motDePasse': motDePasse}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Email ou mot de passe incorrect.');
    final data = _json(response);
    Session.token = data['token'];
    Session.remplir(data);
  }

  // ---------- Profil ----------

  static Future<void> updateProfil(String nom, String alias, String email, String bio) async {
    final response = await http
        .put(Uri.parse('$baseUrl/users/${Session.userId}'),
            headers: _headers,
            body: json.encode({'nom': nom, 'alias': alias, 'email': email, 'bio': bio}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la modification du profil');
    Session.remplir(_json(response));
  }

  static Future<void> changePassword(String ancien, String nouveau) async {
    final response = await http
        .put(Uri.parse('$baseUrl/users/${Session.userId}/password'),
            headers: _headers, body: json.encode({'ancien': ancien, 'nouveau': nouveau}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors du changement de mot de passe');
  }

  static Future<void> uploadPhotoProfil(XFile fichier) async {
    final data = await _envoyerFichier('$baseUrl/users/${Session.userId}/photo', fichier, (_) {});
    Session.remplir(data);
  }

  static Future<void> register({
    required String nom,
    required String alias,
    required String email,
    required String motDePasse,
  }) async {
    final response = await http
        .post(Uri.parse('$baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'nom': nom,
              'alias': alias,
              'email': email,
              'motDePasse': motDePasse,
            }))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de l\'inscription');
  }

  // ---------- Photos ----------

  static Future<List<Photo>> getPhotos() async {
    final response = await http
        .get(Uri.parse('$baseUrl/photos?userId=${Session.userId}'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger les photos');
    return (_json(response) as List).map((e) => Photo.fromJson(e)).toList();
  }

  static Future<List<Photo>> searchPhotos(String mot) async {
    final response = await http
        .get(
            Uri.parse('$baseUrl/photos/search?userId=${Session.userId}'
                '&mot=${Uri.encodeQueryComponent(mot)}'),
            headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la recherche');
    return (_json(response) as List).map((e) => Photo.fromJson(e)).toList();
  }

  static Future<void> updatePhoto(int id, String description, String motsCles) async {
    final response = await http
        .put(Uri.parse('$baseUrl/photos/$id'),
            headers: _headers,
            body: json.encode({'description': description, 'motsCles': motsCles}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la modification');
  }

  static Future<void> deletePhoto(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/photos/$id'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la suppression');
  }

  static Future<void> setPhotoAlbum(int photoId, int? albumId) async {
    final response = await http
        .put(Uri.parse('$baseUrl/photos/$photoId/album'),
            headers: _headers, body: json.encode({'albumId': albumId}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors du changement d\'album');
  }

  static MediaType _typeImage(String nom) {
    final n = nom.toLowerCase();
    if (n.endsWith('.png')) return MediaType('image', 'png');
    if (n.endsWith('.gif')) return MediaType('image', 'gif');
    if (n.endsWith('.webp')) return MediaType('image', 'webp');
    if (n.endsWith('.heic')) return MediaType('image', 'heic');
    return MediaType('image', 'jpeg');
  }

  // Envoie un fichier en multipart et appelle onProgression(0..1) pendant l'envoi
  static Future<Map<String, dynamic>> _envoyerFichier(
      String url, XFile fichier, void Function(double) onProgression) async {
    final octets = await fichier.readAsBytes();
    final multipart = http.MultipartRequest('POST', Uri.parse(url))
      ..files.add(http.MultipartFile.fromBytes('file', octets,
          filename: fichier.name, contentType: _typeImage(fichier.name)));

    final total = multipart.contentLength;
    final flux = multipart.finalize();
    final requete = http.StreamedRequest('POST', Uri.parse(url))
      ..headers.addAll(multipart.headers)
      ..contentLength = total;
    if (Session.token != null) {
      requete.headers['Authorization'] = 'Bearer ${Session.token}';
    }

    final reponseFuture = requete.send();
    int envoye = 0;
    await for (final morceau in flux) {
      envoye += morceau.length;
      onProgression(total > 0 ? envoye / total : 1);
      requete.sink.add(morceau);
    }
    await requete.sink.close();

    final response = await http.Response.fromStream(await reponseFuture)
        .timeout(const Duration(seconds: 60));
    _verifier(response, 'Erreur lors de l\'envoi');
    return _json(response);
  }

  // albumId (facultatif) : la photo est ajoutee directement dans cet album
  static Future<Photo> uploadPhoto(XFile fichier, void Function(double) onProgression,
      {int? albumId}) async {
    String url = '$baseUrl/photos?userId=${Session.userId}';
    if (albumId != null) {
      url = '$url&albumId=$albumId';
    }
    final data = await _envoyerFichier(url, fichier, onProgression);
    return Photo.fromJson(data);
  }

  // Recherche par metadonnees (Sprint 2) : dates au format AAAA-MM-JJ, champs vides = ignores
  static Future<List<Photo>> searchByMetadata(String dateDebut, String dateFin, String format) async {
    String url = '$baseUrl/photos/metadonnees?userId=${Session.userId}';
    if (dateDebut.isNotEmpty) {
      url = '$url&dateDebut=$dateDebut';
    }
    if (dateFin.isNotEmpty) {
      url = '$url&dateFin=$dateFin';
    }
    if (format.isNotEmpty) {
      url = '$url&format=$format';
    }
    final response = await http
        .get(Uri.parse(url), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la recherche');
    return (_json(response) as List).map((e) => Photo.fromJson(e)).toList();
  }

  // ---------- Albums ----------

  static Future<List<Album>> getAlbums() async {
    final response = await http
        .get(Uri.parse('$baseUrl/albums?userId=${Session.userId}'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger les albums');
    return (_json(response) as List).map((e) => Album.fromJson(e)).toList();
  }

  static Future<void> createAlbum(String nom) async {
    final response = await http
        .post(Uri.parse('$baseUrl/albums?userId=${Session.userId}'),
            headers: _headers, body: json.encode({'nom': nom}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la création de l\'album');
  }

  static Future<void> renameAlbum(int id, String nom) async {
    final response = await http
        .put(Uri.parse('$baseUrl/albums/$id'),
            headers: _headers, body: json.encode({'nom': nom}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors du changement de nom');
  }

  static Future<void> deleteAlbum(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/albums/$id'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors de la suppression');
  }

  static Future<List<Photo>> getAlbumPhotos(int albumId) async {
    final response = await http
        .get(Uri.parse('$baseUrl/albums/$albumId/photos'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger les photos');
    return (_json(response) as List).map((e) => Photo.fromJson(e)).toList();
  }

  static Future<void> setAlbumCover(int albumId, XFile fichier) async {
    await _envoyerFichier('$baseUrl/albums/$albumId/cover', fichier, (_) {});
  }

  static Future<void> resetAlbumCover(int albumId) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/albums/$albumId/cover'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Erreur lors du changement de couverture');
  }

  // ---------- Sprint 3 : partage d'un album ----------

  // Un album avec son proprietaire et la liste des personnes invitees
  static Future<Album> getAlbum(int id) async {
    final response = await http
        .get(Uri.parse('$baseUrl/albums/$id'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger l\'album');
    return Album.fromJson(_json(response));
  }

  // Les albums que les autres m'ont partages
  static Future<List<Album>> getSharedAlbums() async {
    final response = await http
        .get(Uri.parse('$baseUrl/albums/partages'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger les albums partagés');
    return (_json(response) as List).map((e) => Album.fromJson(e)).toList();
  }

  static Future<void> shareAlbum(int albumId, String email) async {
    final response = await http
        .post(Uri.parse('$baseUrl/albums/$albumId/partager'),
            headers: _headers, body: json.encode({'email': email}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de partager l\'album');
  }

  static Future<void> unshareAlbum(int albumId, int inviteId) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/albums/$albumId/partager/$inviteId'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de retirer le partage');
  }

  // ---------- Sprint 3 : commentaires ----------

  static Future<List<Commentaire>> getComments(int photoId) async {
    final response = await http
        .get(Uri.parse('$baseUrl/photos/$photoId/commentaires'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de charger les commentaires');
    return (_json(response) as List).map((e) => Commentaire.fromJson(e)).toList();
  }

  static Future<void> addComment(int photoId, String texte) async {
    final response = await http
        .post(Uri.parse('$baseUrl/photos/$photoId/commentaires'),
            headers: _headers, body: json.encode({'texte': texte}))
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible d\'ajouter le commentaire');
  }

  static Future<void> deleteComment(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/commentaires/$id'), headers: _headers)
        .timeout(const Duration(seconds: 10));
    _verifier(response, 'Impossible de supprimer le commentaire');
  }
}
