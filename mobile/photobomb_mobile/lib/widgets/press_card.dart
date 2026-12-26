import 'package:flutter/material.dart';

// Sur telephone il n'y a pas de survol : quand on appuie sur la carte,
// elle monte et grandit doucement (courbe "easy ease"), puis redescend quand on relache.
class PressCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  const PressCard({super.key, required this.child, this.onTap});

  @override
  State<PressCard> createState() => _PressCardState();
}

class _PressCardState extends State<PressCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _courbe;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _courbe = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _courbe,
        builder: (context, child) {
          final v = _courbe.value;
          return Transform.translate(
            offset: Offset(0, -6 * v),
            child: Transform.scale(
              scale: 1 + 0.03 * v,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(20, 40, 75, 0.16 * v),
                      blurRadius: 30 * v,
                      offset: Offset(0, 16 * v),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          );
        },
        child: widget.child,
      ),
    );
  }
}
