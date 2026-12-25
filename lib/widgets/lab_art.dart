import 'dart:math';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../data/lab.dart';

const forest = Color(0xff123a35),
    leaf = Color(0xffbdf469),
    paper = Color(0xfff6f5ea),
    coral = Color(0xffffb291),
    lilac = Color(0xffd9cdfd);
const pigment = [
  Color(0xffbc2035),
  Color(0xff155fd1),
  Color(0xff007642),
  Color(0xffffdb29),
];
TextStyle font(
  double n, [
  Color color = forest,
  FontWeight w = FontWeight.w800,
]) => TextStyle(
  fontSize: n,
  color: color,
  fontWeight: w,
  height: 1.26,
  letterSpacing: n >= 23 ? -.65 : 0,
);
Widget gap([double n = 14]) => SizedBox(height: n);
BoxDecoration panel([Color c = Colors.white]) =>
    BoxDecoration(color: c, borderRadius: BorderRadius.circular(24));

class LabArt extends StatelessWidget {
  final Question q;
  final bool visible;
  final List<int> picked;
  final ValueChanged<int>? onTap;
  const LabArt(
    this.q, {
    super.key,
    this.visible = true,
    this.picked = const [],
    this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    switch (q.task) {
      case Task.text:
        return const SizedBox.shrink();
      case Task.drawing:
        return AspectRatio(
          aspectRatio: 2,
          child: CustomPaint(painter: Diagram(q.data)),
        );
      case Task.ink:
        return Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: panel(q.data.last == 3 ? forest : Colors.white),
          child: FittedBox(
            child: Text(
              inks[q.data.first].replaceAll('i', 'İ').toUpperCase(),
              style: font(46, pigment[q.data.last]),
            ),
          ),
        );
      case Task.memory:
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 355),
            child: Column(
              children: [
                for (int row = 0; row < 3; row++)
                  Row(
                    children: [
                      for (int col = 0; col < 4; col++)
                        Expanded(child: cell(row * 4 + col)),
                    ],
                  ),
              ],
            ),
          ),
        );
    }
  }

  Widget cell(int i) {
    final n = q.data[i], done = picked.contains(n);
    return AspectRatio(
      aspectRatio: 1,
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: n == 0
            ? const SizedBox.shrink()
            : Semantics(
                label: visible || done ? '$n' : 'Kapalı kutu ${i + 1}',
                button: true,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: onTap == null || visible || done
                      ? null
                      : () => onTap!(n),
                  child: Container(
                    decoration: BoxDecoration(
                      color: done
                          ? leaf
                          : visible
                          ? forest
                          : lilac,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    alignment: Alignment.center,
                    child: done || visible
                        ? Text(
                            '$n',
                            style: font(26, done ? forest : Colors.white),
                          )
                        : const Icon(Icons.circle, size: 10, color: forest),
                  ),
                ),
              ),
      ),
    );
  }
}

class Diagram extends CustomPainter {
  final List<int> data;
  Diagram(this.data);
  @override
  void paint(Canvas c, Size size) {
    c.scale(size.width / 320);
    final p = Paint()
      ..color = forest
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    final dot = Paint()..color = const Color(0xffeb6028);
    void line(double x, double y, double a, double b) =>
        c.drawLine(Offset(x, y), Offset(a, b), p);
    void square(double x, double y, int k) {
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 46, height: 46),
          const Radius.circular(9),
        ),
        Paint()..color = forest,
      );
      c.drawCircle(
        Offset(x + (k.isEven ? -12 : 12), y + (k < 2 ? -12 : 12)),
        6,
        Paint()..color = leaf,
      );
    }

    void arrow(double x, double y, int k) {
      c.save();
      c.translate(x, y);
      c.rotate(k * pi / 2);
      line(0, 20, 0, -20);
      line(0, -20, 12, -8);
      line(0, -20, -12, -8);
      c.restore();
    }

    final kind = data.first, k = data.last;
    if (kind < 3) {
      if (kind == 1) arrow(160, 27, k);
      if (kind == 2) square(160, 27, k);
      for (int i = 0; i < 4; i++) {
        final x = 40.0 + 80 * i;
        if (kind == 1) {
          arrow(x, 91, i);
        } else {
          square(
            x,
            91,
            kind == 2
                ? i
                : i == (k + 2) % 4
                ? (k + 1) % 4
                : k,
          );
        }
        final tp = TextPainter(
          text: TextSpan(text: letters[i], style: font(17)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(c, Offset(x - tp.width / 2, 126));
      }
    } else if (kind == 3) {
      for (final y in [42.0, 114.0]) {
        line(65, y, 255, y);
        final d = y < 80 ? 24.0 : -24.0;
        for (final h in [-20.0, 20.0]) {
          line(65, y, 65 + d, y + h);
          line(255, y, 255 - d, y + h);
        }
      }
    } else {
      for (final x in [80.0, 240.0]) {
        for (int i = 0; i < 6; i++) {
          final d = x < 100 ? 32 : 51;
          c.drawCircle(
            Offset(x + d * cos(i * pi / 3), 80 + d * sin(i * pi / 3)),
            x < 100 ? 8 : 23,
            p,
          );
        }
        c.drawCircle(Offset(x, 80), 17, dot);
      }
    }
  }

  @override
  bool shouldRepaint(Diagram old) => data != old.data;
}

class Chimp extends CustomPainter {
  const Chimp();
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 120, s.height / 120);
    const dark = Color(0xff231a31),
        fur = Color(0xff76503d),
        face = Color(0xffffcc8d);
    void oval(num x, num y, num w, num h, Color color) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(x.toDouble(), y.toDouble()),
          width: w.toDouble(),
          height: h.toDouble(),
        ),
        Paint()..color = color,
      );
    }

    final stroke = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.5
      ..color = dark
      ..style = PaintingStyle.stroke;
    oval(60, 62, 104, 104, leaf);
    c.translate(60, 60);
    c.rotate(-.12);
    c.translate(-60, -60);
    for (final x in [15, 105]) {
      oval(x, 61, 30, 34, dark);
      oval(x, 61, 23, 26, face);
      oval(x, 62, 12, 14, coral);
    }
    oval(60, 58, 89, 94, dark);
    oval(60, 58, 82, 87, fur);
    c.drawPath(
      Path()
        ..moveTo(42, 22)
        ..quadraticBezierTo(52, 19, 47, 3)
        ..quadraticBezierTo(67, 5, 67, 22)
        ..close(),
      Paint()..color = fur,
    );
    for (final x in [43, 77]) {
      oval(x, 54, 39, 49, face);
    }
    oval(60, 78, 65, 45, face);
    for (final x in [43, 77]) {
      oval(x, 53, 17, 21, Colors.white);
      oval(x - 2, 54, 12, 16, dark);
      oval(x - 4, 50, 4, 4, Colors.white);
      oval(x == 43 ? 35 : 85, 70, 11, 6, coral);
    }
    c.drawLine(const Offset(35, 39), const Offset(49, 41), stroke);
    c.drawArc(const Rect.fromLTWH(69, 31, 16, 11), pi + .2, 2.7, false, stroke);
    oval(56, 67, 4, 5, dark);
    oval(64, 67, 4, 5, dark);
    c.drawPath(
      Path()
        ..moveTo(46, 80)
        ..quadraticBezierTo(63, 91, 76, 77),
      stroke,
    );
  }

  @override
  bool shouldRepaint(Chimp old) => false;
}
