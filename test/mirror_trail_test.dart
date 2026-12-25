import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zihin_tuzaklari/screens/mirror_trail.dart';

void main() {
  test('Every trail stays connected and distinct across all mirror rules', () {
    final rng = Random(123);
    for (int n = 0; n < 300; n++) {
      final path = makeTrail(3 + n % 6, rng);
      expect(path.toSet().length, 3 + n % 6);
      for (int r = 0; r < 3; r++) {
        final rotated = path.map((i) => transformTile(i, r)).toList();
        expect(rotated.toSet().length, path.length);
        expect(rotated, everyElement(inInclusiveRange(0, 15)));
        for (int j = 1; j < rotated.length; j++) {
          final a = rotated[j - 1], b = rotated[j];
          expect((a % 4 - b % 4).abs() + (a ~/ 4 - b ~/ 4).abs(), 1);
        }
      }
    }
    expect(transformTile(1, 0), 2);
    expect(transformTile(1, 1), 13);
    expect(transformTile(1, 2), 7);
  });
  testWidgets('Six playable rounds and reset on a narrow phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: MirrorTrail()));
    Future<void> hit(Finder f) async {
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    for (int round = 0; round < 6; round++) {
      final targets = <int>[];
      for (int k = 1; k <= 3 + round; k++) {
        final tile = tester.widget<InkWell>(
          find
              .ancestor(of: find.text('$k'), matching: find.byType(InkWell))
              .first,
        );
        targets.add(
          transformTile(
            int.parse((tile.key as ValueKey<String>).value.split('-').last),
            round % 3,
          ),
        );
      }
      await hit(find.text('Hide trail'));
      for (final i in targets) {
        await hit(find.byKey(ValueKey('mirror-$i')));
      }
      expect(find.text('Perfect trail!'), findsOneWidget);
      await hit(find.text(round == 5 ? 'Play again' : 'Next trail'));
    }
    expect(find.textContaining('Correct  0'), findsOneWidget);
  });
}
