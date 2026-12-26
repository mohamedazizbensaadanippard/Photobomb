import 'package:flutter/material.dart';
import '../models/album.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';
import '../widgets/commentaires_sheet.dart';

// Ouvre la visionneuse. Renvoie true si une photo a ete modifiee.
// lectureSeule = true pour un album partage avec moi (pas de modifier / supprimer).
Future<bool> ouvrirVisionneuse(
    BuildContext context, List<Photo> photos, int index, String heroPrefix,
    {bool lectureSeule = false}) async {
  final resultat = await Navigator.push<bool>(
    context,
    PageRouteBuilder(
      opaque: false,
      transitionDuration: const Duration(milliseconds: 450),
      reverseTransitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) =>
          PhotoViewerScreen(
              photos: photos, index: index, heroPrefix: heroPrefix, lectureSeule: lectureSeule),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ),
  );
  return resultat ?? false;
}

// Visionneuse : la photo entiere (Hero depuis la grille), glisser pour changer de photo,
// toucher pour fermer. En haut : modifier, ranger dans un album, supprimer.
class PhotoViewerScreen extends StatefulWidget {
  final List<Photo> photos;
  final int index;
  final String heroPrefix;
  final bool lectureSeule;

  const PhotoViewerScreen(
      {super.key,
      required this.photos,
      required this.index,
      required this.heroPrefix,
      this.lectureSeule = false});

  @override
  State<PhotoViewerScreen> createState() => _PhotoViewerScreenState();
}

class _PhotoViewerScreenState extends State<PhotoViewerScreen> {
  late final PageController _pages;
  late int _index;
  bool _modifie = false;

  Photo get _photo => widget.photos[_index];

  @override
  void initState() {
    super.initState();
    _index = widget.index;
    _pages = PageController(initialPage: _index);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _fermer() => Navigator.pop(context, _modifie);

  // Sprint 3 : ouvre les commentaires de la photo en bas de l'ecran
  void _commentaires() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // la feuille remonte au-dessus du clavier
      builder: (ctx) => CommentairesSheet(photoId: _photo.id),
    );
  }

  // Les mots-cles affiches comme des tags : "plage, ete" -> #plage #ete
  List<String> _tags() {
    if (_photo.motsCles == null) return [];
    final List<String> tags = [];
    for (final mot in _photo.motsCles!.split(',')) {
      if (mot.trim().isNotEmpty) {
        tags.add('#${mot.trim()}');
      }
    }
    return tags;
  }

  Future<void> _modifier() async {
    final description = TextEditingController(text: _photo.description ?? '');
    final motsCles = TextEditingController(text: _photo.motsCles ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Modifier la photo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: description, decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 10),
            TextField(controller: motsCles, decoration: const InputDecoration(labelText: 'Mots-clés (plage, été)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiService.updatePhoto(_photo.id, description.text.trim(), motsCles.text.trim());
      _modifie = true;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo modifiée')));
      _fermer();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _changerAlbum() async {
    List<Album> albums;
    try {
      albums = await ApiService.getAlbums();
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
      return;
    }
    if (!mounted) return;
    // -1 = aucun album
    final choix = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ranger dans un album'),
        children: [
          SimpleDialogOption(onPressed: () => Navigator.pop(ctx, -1), child: const Text('Aucun album')),
          for (final a in albums)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, a.id),
              child: Text(a.nom,
                  style: TextStyle(
                      fontWeight: a.id == _photo.albumId ? FontWeight.bold : FontWeight.normal)),
            ),
        ],
      ),
    );
    if (choix == null) return;
    try {
      await ApiService.setPhotoAlbum(_photo.id, choix == -1 ? null : choix);
      _modifie = true;
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(choix == -1 ? 'Photo retirée de l\'album' : 'Photo rangée')));
    } catch (e) {
      if (mounted) _showErrorDialog(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _supprimer() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette photo ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiService.deletePhoto(_photo.id);
      _modifie = true;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Photo supprimée')));
      _fermer();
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
        backgroundColor: const Color(0xF00A1424),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          leading: IconButton(icon: const Icon(Icons.close), onPressed: _fermer),
          actions: [
            IconButton(
                icon: const Icon(Icons.chat_bubble_outline),
                tooltip: 'Commentaires',
                onPressed: _commentaires),
            // album partage avec moi : on peut seulement regarder et commenter
            if (!widget.lectureSeule) ...[
              IconButton(icon: const Icon(Icons.edit_outlined), tooltip: 'Modifier', onPressed: _modifier),
              IconButton(icon: const Icon(Icons.photo_album_outlined), tooltip: 'Album', onPressed: _changerAlbum),
              IconButton(icon: const Icon(Icons.delete_outline), tooltip: 'Supprimer', onPressed: _supprimer),
            ],
          ],
        ),
        body: Stack(
          children: [
            PageView.builder(
              controller: _pages,
              itemCount: widget.photos.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final p = widget.photos[i];
                return GestureDetector(
                  onTap: _fermer,
                  child: Center(
                    child: Hero(
                      tag: '${widget.heroPrefix}-${p.id}',
                      child: Image.network(
                        ApiService.imageUrl(p.nomFichier),
                        fit: BoxFit.contain, // photo entiere, pas coupee
                        errorBuilder: (c, e, s) =>
                            const Icon(Icons.broken_image, color: Colors.white54, size: 60),
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Column(
                children: [
                  Text(_photo.titre,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 19, color: Colors.white)),
                  if (_tags().isNotEmpty)
                    Text(_tags().join('  '), style: const TextStyle(color: Couleurs.clair)),
                  if (widget.photos.length > 1)
                    Text('${_index + 1} / ${widget.photos.length}',
                        style: const TextStyle(color: Couleurs.clair, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
    );
  }
}
