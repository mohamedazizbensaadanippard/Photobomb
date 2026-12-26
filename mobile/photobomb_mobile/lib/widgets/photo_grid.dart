import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../screens/photo_viewer_screen.dart';
import 'photo_tile.dart';

// Grille de photos reutilisee par : toutes les photos, un album, la recherche
class PhotoGrid extends StatelessWidget {
  final List<Photo> photos;
  final String heroPrefix;
  final Set<int> nouvelles;
  final VoidCallback onChange; // appele au retour de la visionneuse
  final bool dansListe; // vrai quand la grille est dans une liste (tableau de bord)
  final bool lectureSeule; // Sprint 3 : album partage avec moi

  const PhotoGrid({
    super.key,
    required this.photos,
    required this.heroPrefix,
    required this.onChange,
    this.nouvelles = const {},
    this.dansListe = false,
    this.lectureSeule = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      // dans une liste : la grille prend juste sa place et ne defile pas toute seule
      shrinkWrap: dansListe,
      physics: dansListe ? const NeverScrollableScrollPhysics() : null,
      padding: dansListe ? const EdgeInsets.fromLTRB(12, 8, 12, 8) : const EdgeInsets.fromLTRB(12, 16, 12, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 14,
        childAspectRatio: 0.85,
      ),
      itemCount: photos.length,
      itemBuilder: (context, i) => PhotoTile(
        key: ValueKey('${photos[i].id}-${nouvelles.contains(photos[i].id)}'),
        photo: photos[i],
        heroPrefix: heroPrefix,
        nouvelle: nouvelles.contains(photos[i].id),
        onTap: () async {
          // au retour on recharge (la photo a pu etre modifiee, rangee ou supprimee)
          await ouvrirVisionneuse(context, photos, i, heroPrefix, lectureSeule: lectureSeule);
          onChange();
        },
      ),
    );
  }
}
