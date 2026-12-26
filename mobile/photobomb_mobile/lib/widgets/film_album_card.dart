import 'dart:math';
import 'package:flutter/material.dart';
import '../models/album.dart';
import '../services/api_service.dart';
import '../theme.dart';

// Carte d'album "pellicule" : quand on garde le doigt dessus, la carte monte un peu
// et une bande de film monte depuis le bas de la couverture en faisant defiler
// les photos de l'album (des couleurs si l'album est vide).
class FilmAlbumCard extends StatefulWidget {
  final Album album;
  final Color fondVide;
  final VoidCallback onTap;
  final Widget menu;

  const FilmAlbumCard({
    super.key,
    required this.album,
    required this.fondVide,
    required this.onTap,
    required this.menu,
  });

  @override
  State<FilmAlbumCard> createState() => _FilmAlbumCardState();
}

class _FilmAlbumCardState extends State<FilmAlbumCard> with TickerProviderStateMixin {
  late final AnimationController _sortie; // la bande sort / rentre
  late final Animation<double> _courbe; // courbe "easy ease"
  late final AnimationController _defile; // les images avancent

  @override
  void initState() {
    super.initState();
    _sortie = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _courbe = CurvedAnimation(parent: _sortie, curve: Curves.easeInOutCubic);
    _defile = AnimationController(vsync: this, duration: const Duration(seconds: 14));
  }

  @override
  void dispose() {
    _sortie.dispose();
    _defile.dispose();
    super.dispose();
  }

  void _appui() {
    _sortie.forward();
    _defile.repeat();
  }

  void _relache() {
    _sortie.reverse();
    _defile.stop();
  }

  // Nombre de cases dans une suite : au moins 6, et un multiple du nombre de photos
  // (sinon on verrait un saut quand la bande recommence)
  int get _nbCases {
    final nb = widget.album.apercu.isNotEmpty ? widget.album.apercu.length : Couleurs.teintes.length;
    int total = nb;
    while (total < 6) {
      total += nb;
    }
    return total;
  }

  // Une case de la pellicule : vraie photo ou couleur
  Widget _case(int i, double largeur, double hauteur) {
    final photos = widget.album.apercu;
    final couleur = Couleurs.teintes[i % Couleurs.teintes.length];
    Widget contenu;
    if (photos.isNotEmpty) {
      contenu = Image.network(
        ApiService.imageUrl(photos[i % photos.length]),
        fit: BoxFit.cover,
        errorBuilder: (c, e, s) => Container(color: couleur),
      );
    } else {
      contenu = Container(color: couleur);
    }
    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: SizedBox(width: largeur, height: hauteur, child: contenu),
      ),
    );
  }

  // Les petits trous de la pellicule
  Widget _trous() {
    return Row(
      children: List.generate(
        30,
        (_) => Container(
          width: 6,
          height: 4,
          margin: const EdgeInsets.only(right: 7),
          color: const Color(0xBFF8FAFB),
        ),
      ),
    );
  }

  Widget _pellicule(double hauteurBande) {
    final hauteurCase = max(4.0, hauteurBande - 26);
    final largeurCase = hauteurCase * 4 / 3;
    final nbCases = _nbCases;
    final tour = nbCases * (largeurCase + 5); // largeur d'une suite de cases

    return Container(
      height: hauteurBande,
      decoration: const BoxDecoration(color: Color(0xEB0D1A2E)),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          Positioned(left: 0, top: 5, child: _trous()),
          Positioned(left: 0, bottom: 5, child: _trous()),
          Positioned(
            left: 0,
            top: 13,
            child: AnimatedBuilder(
              animation: _defile,
              builder: (context, child) =>
                  Transform.translate(offset: Offset(-_defile.value * tour, 0), child: child),
              // 2 fois la suite : quand la premiere est passee, on recommence sans saut
              child: Row(
                children: [for (int i = 0; i < nbCases * 2; i++) _case(i, largeurCase, hauteurCase)],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _couverture() {
    final album = widget.album;
    if (album.couverture == null) {
      return Container(
        color: widget.fondVide,
        alignment: Alignment.center,
        child: const Icon(Icons.photo_album_outlined, color: Colors.white, size: 36),
      );
    }
    return Image.network(
      ApiService.imageUrl(album.couverture!),
      fit: BoxFit.cover,
      errorBuilder: (c, e, s) => Container(color: widget.fondVide),
    );
  }

  // Couverture + pellicule qui monte depuis le bas (a l'interieur de la couverture)
  Widget _haut() {
    return LayoutBuilder(
      builder: (context, taille) {
        final hauteurBande = taille.maxHeight * 0.36;
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _courbe,
                  builder: (context, child) =>
                      Transform.scale(scale: 1 + 0.05 * _courbe.value, child: child),
                  child: _couverture(),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedBuilder(
                  animation: _courbe,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, hauteurBande * 1.1 * (1 - _courbe.value)),
                    child: child,
                  ),
                  child: _pellicule(hauteurBande),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Nom de l'album, nombre de photos et menu "..."
  Widget _bas() {
    final album = widget.album;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 4, top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(album.nom,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${album.photoCount} photo${album.photoCount > 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 12, color: Couleurs.texteDoux)),
              ],
            ),
          ),
        ),
        widget.menu,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final carte = Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Couleurs.bord),
      ),
      padding: const EdgeInsets.all(5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _haut()),
          _bas(),
        ],
      ),
    );

    // Listener : doigt pose = la pellicule sort, doigt leve = elle rentre.
    // Appui court = ouvrir l'album. Appui long = juste regarder la pellicule.
    return Listener(
      onPointerDown: (_) => _appui(),
      onPointerUp: (_) => _relache(),
      onPointerCancel: (_) => _relache(),
      child: GestureDetector(
        onTap: widget.onTap,
        onLongPress: () {},
        child: AnimatedBuilder(
          animation: _courbe,
          builder: (context, child) {
            final v = _courbe.value;
            // toute la carte monte un peu et grandit legerement
            return Transform.translate(
              offset: Offset(0, -6 * v),
              child: Transform.scale(
                scale: 1 + 0.025 * v,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Color.fromRGBO(20, 40, 75, 0.16 * v),
                        blurRadius: 26 * v,
                        offset: Offset(0, 12 * v),
                      ),
                    ],
                  ),
                  child: child,
                ),
              ),
            );
          },
          child: carte,
        ),
      ),
    );
  }
}
