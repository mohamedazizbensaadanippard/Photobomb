import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/album.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/film_album_card.dart';
import 'album_detail_screen.dart';

class AlbumsScreen extends StatefulWidget {
  const AlbumsScreen({super.key});

  @override
  State<AlbumsScreen> createState() => _AlbumsScreenState();
}

class _AlbumsScreenState extends State<AlbumsScreen> {
  List<Album> _albums = [];
  bool _isLoading = true;

  static const _teintes = Couleurs.teintes; // fond des albums sans photo

  @override
  void initState() {
    super.initState();
    _loadAlbums();
  }

  Future<void> _loadAlbums() async {
    try {
      final albums = await ApiService.getAlbums();
      if (mounted) setState(() => _albums = albums);
    } on SocketException {
      if (mounted) _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (mounted) _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<String?> _demanderNom(String titre, {String valeur = ''}) {
    final controller = TextEditingController(text: valeur);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nom de l\'album'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('OK')),
        ],
      ),
    );
  }

  Future<void> _creer() async {
    final nom = await _demanderNom('Nouvel album');
    if (nom == null || nom.isEmpty) return;
    try {
      await ApiService.createAlbum(nom);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Album créé')));
      _loadAlbums();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _action(Album album, String action) async {
    try {
      if (action == 'renommer') {
        final nom = await _demanderNom('Renommer l\'album', valeur: album.nom);
        if (nom == null || nom.isEmpty) return;
        await ApiService.renameAlbum(album.id, nom);
      } else if (action == 'couverture') {
        final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
        if (image == null) return;
        await ApiService.setAlbumCover(album.id, image);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Couverture mise à jour')));
      } else if (action == 'auto') {
        await ApiService.resetAlbumCover(album.id);
      } else if (action == 'supprimer') {
        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Supprimer l\'album ?'),
            content: const Text('Les photos sont gardées.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
              TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
            ],
          ),
        );
        if (ok != true) return;
        await ApiService.deleteAlbum(album.id);
      }
      _loadAlbums();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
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
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: _creer,
        backgroundColor: Couleurs.orange,
        foregroundColor: Colors.white,
        tooltip: 'Nouvel album',
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _albums.isEmpty
              ? const Center(child: Text('Créez votre premier album avec le bouton +.'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 16, 12, 100),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: _albums.length,
                  itemBuilder: (context, i) {
                    final album = _albums[i];
                    return FilmAlbumCard(
                      album: album,
                      fondVide: _teintes[album.id % _teintes.length],
                      onTap: () async {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => AlbumDetailScreen(album: album)));
                        _loadAlbums(); // le nombre de photos ou la couverture ont pu changer
                      },
                      menu: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert, size: 20),
                        onSelected: (action) => _action(album, action),
                        itemBuilder: (_) => [
                          const PopupMenuItem(value: 'renommer', child: Text('Renommer')),
                          const PopupMenuItem(value: 'couverture', child: Text('Changer la couverture')),
                          if (album.couverturePerso)
                            const PopupMenuItem(value: 'auto', child: Text('Couverture automatique')),
                          const PopupMenuItem(value: 'supprimer', child: Text('Supprimer')),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
