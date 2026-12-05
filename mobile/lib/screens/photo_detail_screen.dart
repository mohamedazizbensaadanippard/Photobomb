import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/photo.dart';
import '../providers/photos_provider.dart';
import '../services/api_client.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'gallery_screen.dart' show formaterDateGroupe;

/// US-M07 (plein écran), US-M08 (description), US-M09 (modifier), US-M10 (supprimer).
class PhotoDetailScreen extends StatelessWidget {
  const PhotoDetailScreen({super.key, required this.photoId});

  final int photoId;

  Future<void> _modifier(BuildContext context, Photo photo) async {
    final provider = context.read<PhotosProvider>();
    final resultat = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FeuilleModification(photo: photo),
    );
    if (resultat == null) return;
    try {
      await provider.modifier(photo.id, resultat.$1, resultat.$2);
      notifier('Photo modifiée');
    } on ApiException catch (e) {
      notifier(e.message, erreur: true);
    }
  }

  Future<void> _supprimer(BuildContext context, Photo photo) async {
    final provider = context.read<PhotosProvider>();
    final navigator = Navigator.of(context);
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette photo ?'),
        content: const Text('Cette action est définitive.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirme != true) return;
    try {
      await provider.supprimer(photo.id);
      notifier('Photo supprimée');
      navigator.pop();
    } on ApiException catch (e) {
      notifier(e.message, erreur: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final photo = context.select<PhotosProvider, Photo?>((p) => p.parId(photoId));
    if (photo == null) {
      // Supprimée : écran vide le temps que la navigation se ferme
      return const Scaffold(body: SizedBox.shrink());
    }

    final texte = Theme.of(context).textTheme;
    final description = (photo.description ?? '').trim();
    final motsCles = photo.listeMotsCles;
    final date = photo.dateGroupe;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Modifier',
            onPressed: () => _modifier(context, photo),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Supprimer',
            onPressed: () => _supprimer(context, photo),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Hero(
                  tag: 'photo-${photo.id}',
                  child: CachedNetworkImage(
                    imageUrl: photoUrl(photo.nomFichier),
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                    placeholder: (_, _) => const Center(child: CircularProgressIndicator()),
                    errorWidget: (_, _, _) =>
                        const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 64),
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            color: Colors.black,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    description.isEmpty ? 'Aucune description' : description,
                    style: texte.bodyLarge?.copyWith(
                      color: description.isEmpty ? Colors.white54 : Colors.white,
                      fontStyle: description.isEmpty ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                  if (motsCles.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final m in motsCles)
                          Chip(label: Text(m), visualDensity: VisualDensity.compact),
                      ],
                    ),
                  ],
                  if (date.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      formaterDateGroupe(date),
                      style: texte.bodySmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Feuille de modification de la description et des mots-clés (max 255 caractères).
class _FeuilleModification extends StatefulWidget {
  const _FeuilleModification({required this.photo});

  final Photo photo;

  @override
  State<_FeuilleModification> createState() => _FeuilleModificationState();
}

class _FeuilleModificationState extends State<_FeuilleModification> {
  final _formKey = GlobalKey<FormState>();
  late final _description = TextEditingController(text: widget.photo.description ?? '');
  late final _motsCles = TextEditingController(text: widget.photo.motsCles ?? '');

  @override
  void dispose() {
    _description.dispose();
    _motsCles.dispose();
    super.dispose();
  }

  void _valider() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop((_description.text.trim(), _motsCles.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Modifier la photo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextFormField(
              controller: _description,
              maxLength: Validators.maxTexte,
              maxLines: 3,
              minLines: 1,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: Validators.description,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _motsCles,
              maxLength: Validators.maxTexte,
              decoration: const InputDecoration(labelText: 'Mots-clés', hintText: 'plage, été'),
              validator: Validators.motsCles,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: FilledButton(onPressed: _valider, child: const Text('Enregistrer'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
