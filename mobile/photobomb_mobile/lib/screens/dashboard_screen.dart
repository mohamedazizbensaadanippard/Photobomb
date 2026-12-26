import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';

// Tableau de bord : quelques chiffres, les dernieres photos et le nombre de photos par jour.
// Toutes les photos sont dans l'onglet "Photos".
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Photo> _photos = [];
  int _nbAlbums = 0;
  int _nbPartages = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  // Charge les photos, mes albums et les albums partages avec moi
  Future<void> _loadDashboard() async {
    try {
      final photos = await ApiService.getPhotos();
      final albums = await ApiService.getAlbums();
      final partages = await ApiService.getSharedAlbums();
      if (!mounted) return;
      setState(() {
        _photos = photos;
        _nbAlbums = albums.length;
        _nbPartages = partages.length;
        _isLoading = false;
      });
    } on SocketException {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erreur'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Nombre de photos par jour : { "2026-12-21": 3, "2026-12-18": 1 }
  Map<String, int> _photosParJour() {
    final Map<String, int> parJour = {};
    for (final photo in _photos) {
      final jour = photo.date.isEmpty ? 'Sans date' : photo.date;
      parJour[jour] = (parJour[jour] ?? 0) + 1;
    }
    return parJour;
  }

  // Nombre de photos ajoutees ce mois-ci
  int _photosDuMois() {
    final maintenant = DateTime.now();
    final mois = '${maintenant.year}-${maintenant.month.toString().padLeft(2, '0')}';
    int total = 0;
    for (final photo in _photos) {
      if (photo.dateUpload != null && photo.dateUpload!.startsWith(mois)) {
        total++;
      }
    }
    return total;
  }

  // Une petite carte avec un chiffre
  Widget _chiffre(String valeur, String texte) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          child: Column(
            children: [
              Text(valeur, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(texte,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Couleurs.texteDoux)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final parJour = _photosParJour();
    final jours = parJour.keys.toList();
    jours.sort((a, b) => b.compareTo(a)); // les jours les plus recents en premier

    // la liste arrive triee de la plus recente a la plus ancienne
    final dernieres = _photos.take(6).toList();

    return RefreshIndicator(
      onRefresh: _loadDashboard,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(10, 12, 10, 30),
        children: [
          Row(
            children: [
              _chiffre('${_photos.length}', 'Photos'),
              _chiffre('$_nbAlbums', 'Albums'),
              _chiffre('$_nbPartages', 'Partagés avec moi'),
              _chiffre('${_photosDuMois()}', 'Ce mois-ci'),
            ],
          ),
          const SizedBox(height: 18),
          const Text('Dernières photos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          if (dernieres.isEmpty) const Text('Aucune photo pour le moment.'),
          if (dernieres.isNotEmpty)
            SizedBox(
              height: 90,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final photo in dernieres)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          ApiService.imageUrl(photo.nomFichier),
                          width: 90,
                          height: 90,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const SizedBox(
                              width: 90, height: 90, child: Icon(Icons.broken_image)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 18),
          if (jours.isNotEmpty)
            const Text('Photos par date', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          for (final jour in jours.take(10))
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined),
                title: Text(jour),
                trailing: Text('${parJour[jour]} photo(s)'),
              ),
            ),
        ],
      ),
    );
  }
}
