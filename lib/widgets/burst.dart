import 'dart:math';
import 'package:flutter/material.dart';

class Burst extends StatelessWidget {
  const Burst({super.key});
  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1750),
      builder: (_, t, child) => CustomPaint(
        size: Size(MediaQuery.sizeOf(context).width, 260),
        painter: _Burst(t),
      ),
    ),
  );
}

class _Burst extends CustomPainter {
  final double t;
  _Burst(this.t);
  @override
  void paint(Canvas c, Size s) {
    final r = Random(6);
    for (int i = 0; i < 42; i++) {
      c.save();
      c.translate(
        r.nextDouble() * s.width,
        (t * t * 420 - r.nextDouble() * 155),
      );
      c.rotate(t * (8 + i));
      c.drawRect(
        const Rect.fromLTWH(0, 0, 5, 11),
        Paint()
          ..color = Colors.primaries[i % Colors.primaries.length].withValues(
            alpha: 1 - t,
          ),
      );
      c.restore();
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
