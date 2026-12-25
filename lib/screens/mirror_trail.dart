import 'dart:math';
import 'package:flutter/material.dart';

String _label(BuildContext context, String tr, String en, String es) =>
    switch (Localizations.localeOf(context).languageCode) {
      'tr' => tr,
      'es' => es,
      _ => en,
    };

const ink = Color(0xff123d35);
const mint = Color(0xffa6e5c6);

class MirrorEntry extends StatelessWidget {
  const MirrorEntry({super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xffffdf93),
    borderRadius: BorderRadius.circular(20),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      leading: const Icon(Icons.flip, size: 32, color: ink),
      title: Text(
        _label(context, 'Ayna rotası', 'Mirror trail', 'Ruta espejo'),
        style: const TextStyle(color: ink, fontWeight: FontWeight.w900),
      ),
      subtitle: Text(
        _label(
          context,
          'İzi ezberle ve dönüştür',
          'Remember and transform the trail',
          'Memoriza y transforma la ruta',
        ),
        style: const TextStyle(color: ink),
      ),
      trailing: const Icon(Icons.arrow_forward, color: ink),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const MirrorTrail())),
    ),
  );
}

// Generate a self-avoiding orthogonal walk. Backtrack if the route gets trapped.
List<int> makeTrail(int length, Random rng) {
  RangeError.checkValueInInterval(length, 1, 16);
  final path = <int>[];
  bool visit(int cell) {
    path.add(cell);
    if (path.length == length) return true;
    final adjacent = [
      if (cell >= 4) cell - 4,
      if (cell < 12) cell + 4,
      if (cell % 4 > 0) cell - 1,
      if (cell % 4 < 3) cell + 1,
    ]..shuffle(rng);
    for (final next in adjacent) {
      if (!path.contains(next) && visit(next)) return true;
    }
    path.removeLast();
    return false;
  }

  visit(rng.nextInt(16));
  return path;
}

int transformTile(int cell, int rule) {
  final x = cell % 4, y = cell ~/ 4;
  return switch (rule) {
    0 => 4 * y + 3 - x,
    1 => 4 * (3 - y) + x,
    _ => 4 * x + 3 - y,
  };
}

class MirrorTrail extends StatefulWidget {
  const MirrorTrail({super.key});
  @override
  State<MirrorTrail> createState() => _MirrorTrailState();
}

class _MirrorTrailState extends State<MirrorTrail> {
  final rng = Random();
  int round = 0, step = 0, correct = 0;
  late List<int> path = makeTrail(3, rng);
  bool studying = true;
  int? wrong;
  int get rule => round % 3;
  List<int> get solution => path.map((i) => transformTile(i, rule)).toList();
  bool get finished => wrong != null || step == path.length;
  void choose(int tile) {
    if (studying || finished) return;
    setState(() {
      if (tile != solution[step]) {
        wrong = tile;
      } else {
        step++;
        if (step == path.length) correct++;
      }
    });
  }

  void advance() => setState(() {
    if (studying) {
      studying = false;
      return;
    }
    if (round == 5) {
      round = 0;
      correct = 0;
    } else {
      round++;
    }
    path = makeTrail(3 + round, rng);
    step = 0;
    wrong = null;
    studying = true;
  });
  @override
  Widget build(BuildContext context) {
    String t(String tr, String en, String es) => _label(context, tr, en, es);
    final instructions = [
      t(
        'Sağ ve solu değiştir',
        'Swap left and right',
        'Invierte izquierda y derecha',
      ),
      t(
        'Üst ve altı değiştir',
        'Swap top and bottom',
        'Invierte arriba y abajo',
      ),
      t(
        'Saat yönünde 90° döndür',
        'Turn 90° clockwise',
        'Gira 90° a la derecha',
      ),
    ];
    final shown = studying ? path : solution;
    return Scaffold(
      backgroundColor: const Color(0xfff9f7ed),
      appBar: AppBar(
        title: Text(t('Ayna rotası', 'Mirror trail', 'Ruta espejo')),
        foregroundColor: ink,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${round + 1} / 6     •     ${t("Doğru", "Correct", "Aciertos")}  $correct',
                    style: const TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    instructions[rule],
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w900,
                      color: ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    studying
                        ? t(
                            'Sayıların yerini ezberle. Sonra dönüştürülmüş yerlerine sırayla dokun.',
                            'Memorize the numbers. Tap their transformed positions in order.',
                            'Memoriza los números. Toca las posiciones transformadas en orden.',
                          )
                        : finished
                        ? (wrong == null
                              ? t(
                                  'Kusursuz rota!',
                                  'Perfect trail!',
                                  '¡Ruta perfecta!',
                                )
                              : t(
                                  'Doğru sıra aşağıda. Çarpı, seçtiğin kare.',
                                  'Correct order below. The cross marks your tap.',
                                  'Orden correcto abajo. La cruz marca tu toque.',
                                ))
                        : '${t("Sıradaki", "Next", "Siguiente")}: ${step + 1} / ${path.length}',
                    style: const TextStyle(fontSize: 16, color: ink),
                  ),
                  const SizedBox(height: 16),
                  for (int y = 0; y < 4; y++)
                    Row(
                      children: [
                        for (int x = 0; x < 4; x++)
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: Builder(
                                  builder: (context) {
                                    final i = y * 4 + x,
                                        rank = shown.indexOf(i);
                                    final visible =
                                        rank >= 0 &&
                                        (studying || finished || rank < step);
                                    return Material(
                                      color: wrong == i
                                          ? const Color(0xffffb5a7)
                                          : visible
                                          ? (studying
                                                ? const Color(0xffffdf93)
                                                : mint)
                                          : ink,
                                      borderRadius: BorderRadius.circular(15),
                                      clipBehavior: Clip.antiAlias,
                                      child: InkWell(
                                        key: ValueKey('mirror-$i'),
                                        onTap: studying || finished
                                            ? null
                                            : () => choose(i),
                                        child: Stack(
                                          alignment: Alignment.center,
                                          children: [
                                            if (visible)
                                              Text(
                                                '${rank + 1}',
                                                style: const TextStyle(
                                                  fontSize: 24,
                                                  fontWeight: FontWeight.w900,
                                                  color: ink,
                                                ),
                                              ),
                                            if (wrong == i)
                                              const Positioned(
                                                top: 2,
                                                right: 2,
                                                child: Icon(
                                                  Icons.close,
                                                  color: ink,
                                                  size: 18,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 18),
                  if (studying || finished)
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: ink,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: advance,
                      child: Text(
                        studying
                            ? t('İzi gizle', 'Hide trail', 'Ocultar ruta')
                            : round == 5
                            ? t('Tekrar oyna', 'Play again', 'Jugar otra vez')
                            : t('Sonraki rota', 'Next trail', 'Siguiente ruta'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
