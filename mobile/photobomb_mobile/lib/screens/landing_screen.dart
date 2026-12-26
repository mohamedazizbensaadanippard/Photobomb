import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/collage_background.dart';

// Page d'accueil : collage anime, titre lettre par lettre, deux boutons
class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  static const _titre = 'PhotoBOMB!'; // "Photo" en blanc, "BOMB!" en orange

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  // Animation d'un element entre debut et fin (0..1 de l'intro) : fondu + montee
  Widget _apparition(double debut, double fin, Widget child, {double distance = 30}) {
    final anim = CurvedAnimation(
        parent: _intro, curve: Interval(debut, fin, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: anim,
      builder: (context, child) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, distance * (1 - anim.value)), child: child),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CollageBackground(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // icone du logo
                _apparition(0, 0.35, Image.asset('assets/photobomb-icone.png', width: 110)),
                const SizedBox(height: 12),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < _titre.length; i++)
                      _apparition(
                        i * 0.05,
                        i * 0.05 + 0.35,
                        Text(_titre[i],
                            style: TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.w700,
                                color: i < 5 ? Colors.white : Couleurs.orange)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _apparition(
                  0.45,
                  0.75,
                  const Text('Capture. Organize. Share.',
                      style: TextStyle(color: Couleurs.clair, fontSize: 17)),
                  distance: 14,
                ),
                const SizedBox(height: 30),
                _apparition(
                  0.6,
                  1,
                  Column(
                    children: [
                      SizedBox(
                        width: 240,
                        child: FilledButton(
                          onPressed: () => Navigator.pushNamed(context, '/login'),
                          child: const Text('Se connecter'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 240,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white70),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: const StadiumBorder(),
                          ),
                          onPressed: () => Navigator.pushNamed(context, '/signup'),
                          child: const Text('Créer un compte'),
                        ),
                      ),
                    ],
                  ),
                  distance: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
