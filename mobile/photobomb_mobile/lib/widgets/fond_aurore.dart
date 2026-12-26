import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';

// Fond "aurore" : de grandes taches de couleur floues (couleurs du logo)
// qui bougent tres lentement derriere l'ecran.
class FondAurore extends StatefulWidget {
  final Widget child;
  const FondAurore({super.key, required this.child});

  @override
  State<FondAurore> createState() => _FondAuroreState();
}

class _FondAuroreState extends State<FondAurore> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // couleur, position de depart (0 a 1), vitesse
  static const _taches = [
    [Color(0x331AA6A6), 0.75, 0.05, 1.0],
    [Color(0x29F39A2B), 0.15, 0.55, 0.8],
    [Color(0x1A173A6B), 0.85, 0.75, 0.6],
    [Color(0x293CC8AA), 0.05, 0.10, 0.9],
  ];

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

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final angle = _controller.value * 2 * pi;
                return LayoutBuilder(
                  builder: (context, taille) {
                    final rayon = taille.maxWidth * 0.8;
                    return Stack(
                      children: [
                        for (int i = 0; i < _taches.length; i++)
                          Positioned(
                            left: taille.maxWidth * (_taches[i][1] as double) +
                                sin(angle * (_taches[i][3] as double) + i) * 40 - rayon / 2,
                            top: taille.maxHeight * (_taches[i][2] as double) +
                                cos(angle * (_taches[i][3] as double) + i * 2) * 50 - rayon / 2,
                            child: Container(
                              width: rayon,
                              height: rayon,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [_taches[i][0] as Color, const Color(0x00FFFFFF)],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          Positioned.fill(child: widget.child),
        ],
      ),
    );
  }
}
