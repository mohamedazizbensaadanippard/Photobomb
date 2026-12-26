import 'package:flutter/material.dart';
import '../models/photo.dart';
import '../services/api_service.dart';
import '../theme.dart';
import 'press_card.dart';

// Matrice de couleur : s = 0 -> noir et blanc delave, s = 1 -> couleurs normales
List<double> _developpement(double s) {
  const r = 0.2126, g = 0.7152, b = 0.0722;
  final inv = 1 - s;
  final clair = 70 * inv; // plus clair au debut, comme une photo qui apparait
  return [
    r * inv + s, g * inv, b * inv, 0, clair,
    r * inv, g * inv + s, b * inv, 0, clair,
    r * inv, g * inv, b * inv + s, 0, clair,
    0, 0, 0, 1, 0,
  ];
}

// Miniature d'une photo dans une grille (Hero = animation vers la visionneuse)
class PhotoTile extends StatelessWidget {
  final Photo photo;
  final String heroPrefix;
  final bool nouvelle; // true juste apres l'upload : effet "developpement"
  final VoidCallback onTap;

  const PhotoTile({
    super.key,
    required this.photo,
    required this.heroPrefix,
    required this.onTap,
    this.nouvelle = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget image = Image.network(
      ApiService.imageUrl(photo.nomFichier),
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Container(
        color: Couleurs.bord,
        alignment: Alignment.center,
        child: const Icon(Icons.broken_image, color: Couleurs.texteDoux),
      ),
    );

    if (nouvelle) {
      image = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeOut,
        builder: (context, v, child) =>
            ColorFiltered(colorFilter: ColorFilter.matrix(_developpement(v)), child: child),
        child: image,
      );
    }

    return PressCard(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Couleurs.bord),
        ),
        padding: const EdgeInsets.all(5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Hero(
                tag: '$heroPrefix-${photo.id}',
                child: ClipRRect(borderRadius: BorderRadius.circular(10), child: image),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 2),
              child: Text(photo.titre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}
