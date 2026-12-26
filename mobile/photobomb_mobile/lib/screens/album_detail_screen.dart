import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/album.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/fond_aurore.dart';
import '../widgets/photo_grid.dart';

// Ecran d'un album : ses photos, renommer, couverture, ajouter des photos, partager.
// Si l'album a ete partage avec moi, je le vois en lecture seule.
class AlbumDetailScreen extends StatefulWidget {
  final Album album;
  const AlbumDetailScreen({super.key, required this.album});

  @override
  State<AlbumDetailScreen> createState() => _AlbumDetailScreenState();
}

class _AlbumDetailScreenState extends State<AlbumDetailScreen> {
  late String _nom;
  late Album _album;
  List<Photo> _photos = [];
  bool _isLoading = true;
  bool _envoi = false;

  // vrai si je suis le proprietaire (sinon l'album est partage avec moi)
  bool get _estProprietaire => _album.proprietaireId == Session.userId;

  @override
  void initState() {
    super.initState();
    _nom = widget.album.nom;
    _album = widget.album;
    _loadPhotos();
  }

  // Charge l'album (proprietaire, personnes invitees) et ses photos
  Future<void> _loadPhotos() async {
    try {
      final album = await ApiService.getAlbum(widget.album.id);
      final photos = await ApiService.getAlbumPhotos(widget.album.id);
      if (mounted) {
        setState(() {
          _album = album;
          _nom = album.nom;
          _photos = photos;
        });
      }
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

  Future<void> _renommer() async {
    final controller = TextEditingController(text: _nom);
    final nom = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Renommer l\'album'),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('OK')),
        ],
      ),
    );
    if (nom == null || nom.isEmpty) return;
    try {
      await ApiService.renameAlbum(widget.album.id, nom);
      setState(() => _nom = nom);
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _couverture() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2048, imageQuality: 85);
    if (image == null) return;
    try {
      await ApiService.setAlbumCover(widget.album.id, image);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Couverture mise à jour')));
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Le bouton + : nouvelle photo depuis la galerie, ou une photo que j'ai deja
  Future<void> _ajouter() async {
    final choix = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Nouvelles photos depuis la galerie'),
              onTap: () => Navigator.pop(ctx, 'galerie'),
            ),
            ListTile(
              leading: const Icon(Icons.collections_outlined),
              title: const Text('Une de mes photos'),
              onTap: () => Navigator.pop(ctx, 'existante'),
            ),
          ],
        ),
      ),
    );
    if (choix == 'galerie') {
      _ajouterDepuisGalerie();
    } else if (choix == 'existante') {
      _ajouterPhoto();
    }
  }

  // Envoie les photos choisies directement dans cet album
  Future<void> _ajouterDepuisGalerie() async {
    final fichiers = await ImagePicker().pickMultiImage(maxWidth: 2048, imageQuality: 85);
    if (fichiers.isEmpty) return;
    setState(() => _envoi = true);
    try {
      for (final fichier in fichiers) {
        await ApiService.uploadPhoto(fichier, (_) {}, albumId: widget.album.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${fichiers.length} photo(s) ajoutée(s)')));
      _loadPhotos();
    } on SocketException {
      if (mounted) _showErrorDialog('Serveur injoignable');
    } on TimeoutException {
      if (mounted) _showErrorDialog('Le serveur met trop de temps à répondre');
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  // Sprint 3 : partager l'album (email) et voir / retirer les personnes invitees
  Future<void> _partager() async {
    final formKey = GlobalKey<FormState>();
    final emailController = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Partager l\'album'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email de la personne'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez indiquer un email';
                  }
                  if (!RegExp(r'\S+@\S+\.\S+').hasMatch(value.trim())) {
                    return 'Veuillez introduire un email valide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text(_album.partageAvec.isEmpty
                  ? 'Partagé avec personne pour le moment.'
                  : 'Déjà partagé avec :'),
              for (final invite in _album.partageAvec)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(invite.nom),
                  subtitle: Text(invite.email),
                  trailing: IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: 'Retirer',
                    onPressed: () {
                      Navigator.pop(ctx);
                      _retirerPartage(invite.id);
                    },
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fermer')),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(ctx, emailController.text.trim());
              }
            },
            child: const Text('Partager'),
          ),
        ],
      ),
    );
    if (email == null) return;
    try {
      await ApiService.shareAlbum(widget.album.id, email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Album partagé avec $email')));
      _loadPhotos();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Ne plus partager l'album avec cette personne
  Future<void> _retirerPartage(int inviteId) async {
    try {
      await ApiService.unshareAlbum(widget.album.id, inviteId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Partage retiré')));
      _loadPhotos();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  // Ajouter une de mes photos qui n'est pas encore dans cet album
  Future<void> _ajouterPhoto() async {
    List<Photo> toutes;
    try {
      toutes = await ApiService.getPhotos();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
      return;
    }
    final disponibles = toutes.where((p) => p.albumId != widget.album.id).toList();
    if (!mounted) return;
    final choisie = await showModalBottomSheet<Photo>(
      context: context,
      builder: (ctx) => disponibles.isEmpty
          ? const Padding(padding: EdgeInsets.all(30), child: Text('Aucune photo disponible.'))
          : GridView.count(
              crossAxisCount: 3,
              padding: const EdgeInsets.all(10),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                for (final p in disponibles)
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx, p),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(ApiService.imageUrl(p.nomFichier),
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
                    ),
                  ),
              ],
            ),
    );
    if (choisie == null) return;
    try {
      await ApiService.setPhotoAlbum(choisie.id, widget.album.id);
      _loadPhotos();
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
      appBar: AppBar(
        title: Text(_nom),
        // les boutons de modification seulement pour le proprietaire
        actions: _estProprietaire
            ? [
                IconButton(icon: const Icon(Icons.share_outlined), tooltip: 'Partager', onPressed: _partager),
                IconButton(icon: const Icon(Icons.edit_outlined), tooltip: 'Renommer', onPressed: _renommer),
                IconButton(
                    icon: const Icon(Icons.image_outlined),
                    tooltip: 'Changer la couverture',
                    onPressed: _couverture),
              ]
            : [],
      ),
      floatingActionButton: _estProprietaire
          ? FloatingActionButton(
              onPressed: _envoi ? null : _ajouter,
              backgroundColor: Couleurs.orange,
              foregroundColor: Colors.white,
              tooltip: 'Ajouter des photos',
              child: _envoi
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.add_photo_alternate_outlined),
            )
          : null,
      body: FondAurore(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  if (!_estProprietaire)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text('Album partagé par ${_album.proprietaireNom}',
                          style: const TextStyle(color: Couleurs.texteDoux)),
                    ),
                  Expanded(
                    child: _photos.isEmpty
                        ? const Center(child: Text('Cet album est vide.'))
                        : PhotoGrid(
                            photos: _photos,
                            heroPrefix: 'album',
                            onChange: _loadPhotos,
                            lectureSeule: !_estProprietaire),
                  ),
                ],
              ),
      ),
    );
  }
}
