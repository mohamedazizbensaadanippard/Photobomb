import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/page_photos.dart';
import '../models/photo.dart';
import '../utils/image_utils.dart';
import 'api_client.dart';

/// Routes /photos.
class PhotoService {
  PhotoService(this._api);

  final ApiClient _api;

  Future<PagePhotos> lister(int page, {int taille = pageSize}) async {
    final data = await _api.get('/photos?page=$page&size=$taille');
    return PagePhotos.fromJson(data as Map<String, dynamic>);
  }

  /// Upload multipart : champs `fichier`, `description`, `motsCles`, `datePriseDeVue`.
  Future<Photo> envoyer({
    required String chemin,
    required String nomFichier,
    String description = '',
    String motsCles = '',
    String? datePriseDeVue,
    void Function(double progression)? onProgress,
  }) async {
    final fichier = await http.MultipartFile.fromPath(
      'fichier',
      chemin,
      filename: nomFichier,
      contentType: mediaTypeFromFilename(nomFichier), // le backend exige image/*
    );
    final data = await _api.multipart(
      '/photos',
      fichier: fichier,
      champs: {
        if (description.isNotEmpty) 'description': description,
        if (motsCles.isNotEmpty) 'motsCles': motsCles,
        'datePriseDeVue': ?datePriseDeVue,
      },
      onProgress: onProgress,
    );
    return Photo.fromJson(data as Map<String, dynamic>);
  }

  Future<Photo> modifier(int id, String description, String motsCles) async {
    final data = await _api.put('/photos/$id', {
      'description': description,
      'motsCles': motsCles,
    });
    return Photo.fromJson(data as Map<String, dynamic>);
  }

  Future<void> supprimer(int id) async {
    await _api.delete('/photos/$id');
  }
}
