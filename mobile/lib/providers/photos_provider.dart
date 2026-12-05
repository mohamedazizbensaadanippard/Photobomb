import 'package:flutter/foundation.dart';

import '../models/photo.dart';
import '../services/api_client.dart';
import '../services/photo_service.dart';

/// Regroupe les photos par date (prise de vue, sinon upload), la plus récente d'abord.
/// Chaque entrée : (date AAAA-MM-JJ ou '' si inconnue, photos de ce jour).
List<MapEntry<String, List<Photo>>> grouperParDate(List<Photo> photos) {
  final groupes = <String, List<Photo>>{};
  for (final p in photos) {
    groupes.putIfAbsent(p.dateGroupe, () => []).add(p);
  }
  final cles = groupes.keys.toList()..sort((a, b) => b.compareTo(a));
  return [for (final c in cles) MapEntry(c, groupes[c]!)];
}

/// Liste paginée des photos (scroll infini, rafraîchissement, modification, suppression).
class PhotosProvider extends ChangeNotifier {
  PhotosProvider(this._service);

  final PhotoService _service;

  final List<Photo> _photos = [];
  int _page = -1; // dernière page chargée
  int _totalPages = 0;
  int _total = 0;
  bool _chargement = false;
  bool _chargementPlus = false;
  bool _initialise = false;
  String? _erreur;
  String? _erreurPlus;

  List<Photo> get photos => List.unmodifiable(_photos);
  int get total => _total;
  bool get chargement => _chargement;
  bool get chargementPlus => _chargementPlus;
  bool get initialise => _initialise;
  String? get erreur => _erreur;
  String? get erreurPlus => _erreurPlus;
  bool get aPlus => _page + 1 < _totalPages;

  Photo? parId(int id) {
    for (final p in _photos) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// (Re)charge depuis la première page (pull-to-refresh, après un upload).
  Future<void> rafraichir() async {
    if (_chargement) return;
    _chargement = true;
    _erreur = null;
    notifyListeners();
    try {
      final data = await _service.lister(0);
      _photos
        ..clear()
        ..addAll(data.content);
      _page = data.page;
      _totalPages = data.totalPages;
      _total = data.totalElements;
      _erreurPlus = null;
    } on ApiException catch (e) {
      _erreur = e.message;
    } finally {
      _chargement = false;
      _initialise = true;
      notifyListeners();
    }
  }

  /// Page suivante (scroll infini) selon la pagination de l'API.
  Future<void> chargerPlus() async {
    if (_chargement || _chargementPlus || !aPlus) return;
    _chargementPlus = true;
    _erreurPlus = null;
    notifyListeners();
    try {
      final data = await _service.lister(_page + 1);
      for (final p in data.content) {
        if (_photos.every((a) => a.id != p.id)) _photos.add(p);
      }
      _page = data.page;
      _totalPages = data.totalPages;
      _total = data.totalElements;
    } on ApiException catch (e) {
      _erreurPlus = e.message;
    } finally {
      _chargementPlus = false;
      notifyListeners();
    }
  }

  /// Lance une exception [ApiException] en cas d'échec (l'écran affiche le message).
  Future<void> modifier(int id, String description, String motsCles) async {
    final photo = await _service.modifier(id, description, motsCles);
    final i = _photos.indexWhere((p) => p.id == id);
    if (i >= 0) _photos[i] = photo;
    notifyListeners();
  }

  Future<void> supprimer(int id) async {
    await _service.supprimer(id);
    _photos.removeWhere((p) => p.id == id);
    if (_total > 0) _total--;
    notifyListeners();
  }

  /// Vide tout (déconnexion) pour ne pas montrer les photos au compte suivant.
  void vider() {
    _photos.clear();
    _page = -1;
    _totalPages = 0;
    _total = 0;
    _erreur = null;
    _erreurPlus = null;
    _initialise = false;
    _chargement = false;
    _chargementPlus = false;
    notifyListeners();
  }
}
