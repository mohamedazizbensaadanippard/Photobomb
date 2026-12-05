import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/photo.dart';
import '../providers/auth_provider.dart';
import '../providers/photos_provider.dart';
import '../widgets/common.dart';
import 'photo_detail_screen.dart';
import 'profile_screen.dart';
import 'upload_screen.dart';

/// "2026-08-15" -> "15 août 2026" ; date inconnue -> "Sans date".
String formaterDateGroupe(String date) {
  final d = DateTime.tryParse(date);
  if (d == null) return 'Sans date';
  try {
    return DateFormat('d MMMM yyyy', 'fr_FR').format(d);
  } catch (_) {
    return DateFormat('d MMMM yyyy').format(d); // locale fr non initialisée (tests)
  }
}

/// US-M07 : galerie en grille, scroll infini, pull-to-refresh, tap = plein écran.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_surDefilement);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PhotosProvider>().rafraichir();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // Quand on approche du bas, on demande la page suivante de l'API
  void _surDefilement() {
    if (_scroll.position.extentAfter < 600) {
      context.read<PhotosProvider>().chargerPlus();
    }
  }

  Future<void> _deconnecter() async {
    await context.read<AuthProvider>().logout();
    notifier('Vous êtes déconnecté');
  }

  @override
  Widget build(BuildContext context) {
    final photos = context.watch<PhotosProvider>();
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('PhotoBomb!', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (user != null)
            IconButton(
              tooltip: 'Mon profil',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfileScreen()),
              ),
              icon: Avatar(user: user, rayon: 15),
            ),
          IconButton(
            tooltip: 'Se déconnecter',
            onPressed: _deconnecter,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const UploadScreen()),
        ),
        icon: const Icon(Icons.add_a_photo_outlined),
        label: const Text('Ajouter'),
      ),
      body: RefreshIndicator(
        onRefresh: photos.rafraichir,
        child: _contenu(photos),
      ),
    );
  }

  Widget _contenu(PhotosProvider photos) {
    final theme = Theme.of(context);

    if (!photos.initialise && photos.chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    // ListView pour que le pull-to-refresh fonctionne aussi quand la liste est vide
    if (photos.erreur != null && photos.photos.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 80),
          MessageErreur(photos.erreur!),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: photos.rafraichir, child: const Text('Réessayer')),
        ],
      );
    }
    if (photos.initialise && photos.photos.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 120),
          Icon(Icons.photo_library_outlined, size: 56),
          SizedBox(height: 12),
          Text('Aucune photo pour le moment.', textAlign: TextAlign.center),
        ],
      );
    }

    final groupes = grouperParDate(photos.photos);
    return CustomScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              '${photos.total} photo${photos.total > 1 ? 's' : ''}',
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
        for (final groupe in groupes) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                formaterDateGroupe(groupe.key),
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemCount: groupe.value.length,
              itemBuilder: (_, i) => _Vignette(photo: groupe.value[i]),
            ),
          ),
        ],
        SliverToBoxAdapter(child: _pied(photos)),
        const SliverToBoxAdapter(child: SizedBox(height: 88)), // place pour le bouton Ajouter
      ],
    );
  }

  Widget _pied(PhotosProvider photos) {
    if (photos.chargementPlus) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (photos.erreurPlus != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(photos.erreurPlus!),
            TextButton(onPressed: photos.chargerPlus, child: const Text('Réessayer')),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _Vignette extends StatelessWidget {
  const _Vignette({required this.photo});

  final Photo photo;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => PhotoDetailScreen(photoId: photo.id)),
      ),
      child: Hero(
        tag: 'photo-${photo.id}',
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: CachedNetworkImage(
            imageUrl: photoUrl(photo.nomFichier),
            fit: BoxFit.cover,
            memCacheWidth: 400,
            placeholder: (_, _) => ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
            errorWidget: (_, _, _) => ColoredBox(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image_outlined),
            ),
          ),
        ),
      ),
    );
  }
}
