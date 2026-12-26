import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/album.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/fond_aurore.dart';
import 'album_detail_screen.dart';

// Sprint 3 : les albums que d'autres utilisateurs ont partages avec moi
class AlbumsPartagesScreen extends StatefulWidget {
  const AlbumsPartagesScreen({super.key});

  @override
  State<AlbumsPartagesScreen> createState() => _AlbumsPartagesScreenState();
}

class _AlbumsPartagesScreenState extends State<AlbumsPartagesScreen> {
  List<Album> _albums = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  // Charge la liste des albums partages avec moi
  Future<void> _loadAlbums() async {
    try {
      final albums = await ApiService.getSharedAlbums();
      if (!mounted) return;
      setState(() {
        _albums = albums;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Partagés avec moi')),
      body: FondAurore(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _albums.isEmpty
                ? const Center(child: Text('Personne ne vous a encore partagé d\'album.'))
                : RefreshIndicator(
                    onRefresh: _loadAlbums,
                    child: ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _albums.length,
                      itemBuilder: (context, i) {
                        final album = _albums[i];
                        return Card(
                          child: ListTile(
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 56,
                                height: 56,
                                child: album.couverture != null
                                    ? Image.network(ApiService.imageUrl(album.couverture!),
                                        fit: BoxFit.cover,
                                        errorBuilder: (c, e, s) => const Icon(Icons.broken_image))
                                    : Container(
                                        color: Couleurs.turquoiseClair,
                                        child: const Icon(Icons.photo_album_outlined)),
                              ),
                            ),
                            title: Text(album.nom),
                            subtitle: Text('Partagé par ${album.proprietaireNom} · ${album.photoCount} photo(s)'),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
      ),
    );
  }
}
