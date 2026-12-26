import 'package:flutter/material.dart';
import '../theme.dart';

// Fond anime : des colonnes de "photos" qui defilent en diagonale, dans des sens opposes
class CollageBackground extends StatefulWidget {
  final Widget child;
  const CollageBackground({super.key, required this.child});

  @override
  State<CollageBackground> createState() => _CollageBackgroundState();
}

class _CollageBackgroundState extends State<CollageBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // couleurs du logo
  static const _teintes = [
    Color(0xFF1AA6A6), Color(0xFF173A6B), Color(0xFFF39A2B), Color(0xFF3CC8AA),
    Color(0xFF6B7CAE), Color(0xFF2F7FB8), Color(0xFFE5B45A), Color(0xFF0F8F9A),
  ];
  static const _hauteurs = [130.0, 175.0, 130.0, 175.0, 130.0, 175.0];
  static const _espace = 12.0;
  static const _largeur = 110.0;

  // hauteur d'une suite de tuiles (la colonne contient 2 suites pour boucler sans saut)
  double get _hauteurSuite => _hauteurs.fold(0.0, (a, h) => a + h + _espace);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _colonne(int numero) {
    final tuiles = <Widget>[];
    for (int tour = 0; tour < 2; tour++) {
      for (int k = 0; k < _hauteurs.length; k++) {
        tuiles.add(Padding(
          padding: const EdgeInsets.only(bottom: _espace),
          child: Container(
            width: _largeur,
            height: _hauteurs[k],
            decoration: BoxDecoration(
              color: _teintes[(numero * 3 + k) % _teintes.length],
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ));
      }
    }
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final v = numero.isEven ? _controller.value : 1 - _controller.value;
        return Transform.translate(offset: Offset(0, -v * _hauteurSuite), child: child);
      },
      child: Column(mainAxisSize: MainAxisSize.min, children: tuiles),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Couleurs.sombre, // bleu nuit
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRect(
              child: OverflowBox(
                maxWidth: double.infinity,
                maxHeight: double.infinity,
                child: RepaintBoundary(
                  child: Transform.rotate(
                    angle: -0.14,
                    child: Transform.scale(
                      scale: 1.35,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < 6; i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: _espace / 2),
                              child: _colonne(i),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(child: Container(color: const Color(0xB30D1A2E))),
          Positioned.fill(child: SafeArea(child: widget.child)),
        ],
      ),
    );
  }
}
