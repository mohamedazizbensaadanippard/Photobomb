import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'token_storage.dart';

/// Erreur renvoyée par l'API (ou réseau : status 0). Le message est prêt à afficher.
class ApiException implements Exception {
  const ApiException(this.status, this.message);

  final int status;
  final String message;

  @override
  String toString() => message;
}

/// Requête multipart qui signale la progression de l'envoi (octets envoyés / total).
class _ProgressMultipartRequest extends http.MultipartRequest {
  _ProgressMultipartRequest(super.method, super.url, this.onProgress);

  final void Function(int envoyes, int total)? onProgress;

  @override
  http.ByteStream finalize() {
    final flux = super.finalize();
    if (onProgress == null) return flux;
    final total = contentLength;
    var envoyes = 0;
    return http.ByteStream(flux.transform(
      StreamTransformer<List<int>, List<int>>.fromHandlers(
        handleData: (data, sink) {
          envoyes += data.length;
          sink.add(data);
          onProgress!(envoyes, total);
        },
      ),
    ));
  }
}

/// Seul point d'accès au réseau : ajoute le token Bearer, lit les erreurs `{message}`
/// et déclenche la déconnexion automatique sur un 401 hors `/auth`.
class ApiClient {
  ApiClient({
    required this.tokenStorage,
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? apiBaseUrl;

  final TokenStorage tokenStorage;
  final http.Client _client;
  final String _baseUrl;

  /// Appelé quand une route protégée répond 401 (session expirée).
  void Function()? onUnauthorized;

  static const _timeout = Duration(seconds: 30);
  static const _timeoutUpload = Duration(minutes: 3);

  Future<dynamic> get(String path) => _json('GET', path);

  Future<dynamic> post(String path, [Object? body]) => _json('POST', path, body);

  Future<dynamic> put(String path, [Object? body]) => _json('PUT', path, body);

  Future<dynamic> delete(String path) => _json('DELETE', path);

  Future<dynamic> _json(String method, String path, [Object? body]) {
    final requete = http.Request(method, Uri.parse(_baseUrl + path));
    if (body != null) {
      requete.headers['Content-Type'] = 'application/json; charset=utf-8';
      requete.body = jsonEncode(body);
    }
    return _envoyer(requete, path, _timeout);
  }

  /// Envoi multipart (le Content-Type avec boundary est géré par http).
  Future<dynamic> multipart(
    String path, {
    required http.MultipartFile fichier,
    Map<String, String> champs = const {},
    void Function(double progression)? onProgress,
  }) {
    final requete = _ProgressMultipartRequest(
      'POST',
      Uri.parse(_baseUrl + path),
      onProgress == null
          ? null
          : (envoyes, total) => onProgress(total <= 0 ? 0 : (envoyes / total).clamp(0.0, 1.0)),
    );
    requete.fields.addAll(champs);
    requete.files.add(fichier);
    return _envoyer(requete, path, _timeoutUpload);
  }

  Future<dynamic> _envoyer(http.BaseRequest requete, String path, Duration delai) async {
    final token = await tokenStorage.readToken();
    if (token != null) requete.headers['Authorization'] = 'Bearer $token';
    requete.headers['Accept'] = 'application/json';

    final http.Response reponse;
    try {
      final flux = await _client.send(requete).timeout(delai);
      reponse = await http.Response.fromStream(flux);
    } on Exception {
      throw const ApiException(0, 'Impossible de contacter le serveur');
    }

    final donnees = _decoder(reponse);
    final message = donnees is Map<String, dynamic> ? donnees['message'] as String? : null;

    // Session expirée (sauf /auth : là, c'est un mauvais mot de passe)
    if (reponse.statusCode == 401 && !path.startsWith('/auth')) {
      onUnauthorized?.call();
      throw ApiException(401, message ?? 'Session expirée, veuillez vous reconnecter');
    }
    if (reponse.statusCode < 200 || reponse.statusCode >= 300) {
      throw ApiException(reponse.statusCode, message ?? 'Erreur du serveur');
    }
    return donnees;
  }

  // On décode en UTF-8 nous-mêmes : sans charset, http suppose latin-1 et casse les accents.
  dynamic _decoder(http.Response reponse) {
    if (reponse.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(reponse.bodyBytes, allowMalformed: true));
    } catch (_) {
      return null;
    }
  }
}
