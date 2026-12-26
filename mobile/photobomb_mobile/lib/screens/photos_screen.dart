import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/photo_grid.dart';

// Toutes les photos + upload avec barre de progression
class PhotosScreen extends StatefulWidget {
  const PhotosScreen({super.key});

  @override
  State<PhotosScreen> createState() => _PhotosScreenState();
}

class _PhotosScreenState extends State<PhotosScreen> {
  List<Photo> _photos = [];
  bool _isLoading = true;
  Set<int> _nouvelles = {};

  // progression de l'upload
  bool _envoi = false;
  String _etat = ''; // 'envoi', 'fini', 'erreur'
  String _texte = '';
  double _progression = 0;

  @override
  void initState() {
    super.initState();
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    try {
      final photos = await ApiService.getPhotos();
      if (mounted) setState(() => _photos = photos);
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

  Future<void> _upload() async {
    final fichiers = await ImagePicker().pickMultiImage(maxWidth: 2048, imageQuality: 85);
    if (fichiers.isEmpty) return;

    final ids = <int>{};
    setState(() {
      _envoi = true;
      _etat = 'envoi';
      _progression = 0;
    });
    try {
      for (int i = 0; i < fichiers.length; i++) {
        if (mounted) setState(() => _texte = 'Envoi ${i + 1}/${fichiers.length}');
        final photo = await ApiService.uploadPhoto(fichiers[i], (part) {
          if (mounted) setState(() => _progression = (i + part) / fichiers.length);
        });
        ids.add(photo.id);
      }
      if (!mounted) return; // l'ecran a ete quitte pendant l'envoi
      setState(() {
        _etat = 'fini';
        _texte = 'Terminé';
        _progression = 1;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _etat = 'erreur';
        _texte = e.toString().replaceFirst('Exception: ', '');
      });
    }

    await _loadPhotos();
    if (!mounted) return;
    setState(() => _nouvelles = ids); // effet "developpement" sur les nouvelles photos
    Future.delayed(Duration(milliseconds: _etat == 'erreur' ? 4000 : 1600), () {
      if (mounted) setState(() => _envoi = false);
    });
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _nouvelles = {});
    });
  }

  Widget _barre() {
    final couleur = _etat == 'fini'
        ? Couleurs.succes
        : _etat == 'erreur'
            ? Couleurs.danger
            : Couleurs.orange;
    return AnimatedSize(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      child: !_envoi
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: Text(_texte,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 13, color: couleur))),
                      Text('${(_progression * 100).round()}%',
                          style: const TextStyle(fontSize: 13, color: Couleurs.texteDoux)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(end: _progression),
                      duration: const Duration(milliseconds: 250),
                      builder: (context, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 5,
                        color: couleur,
                        backgroundColor: const Color(0xFFE6EDF2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _etat == 'envoi' && _envoi ? null : _upload,
        backgroundColor: Couleurs.orange,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.upload),
        label: const Text('Ajouter'),
      ),
      body: Column(
        children: [
          _barre(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _photos.isEmpty
                    ? const Center(child: Text('Ajoutez votre première photo avec le bouton Ajouter.'))
                    : RefreshIndicator(
                        onRefresh: _loadPhotos,
                        child: PhotoGrid(
                          photos: _photos,
                          heroPrefix: 'photos',
                          nouvelles: _nouvelles,
                          onChange: _loadPhotos,
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
