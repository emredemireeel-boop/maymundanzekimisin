import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zihin_tuzaklari/data/lab.dart';
import 'package:zihin_tuzaklari/data/question_bank.dart';
import 'package:zihin_tuzaklari/models/game_state.dart';
import 'package:zihin_tuzaklari/models/question_model.dart';
import 'package:zihin_tuzaklari/screens/lab_screen.dart';
import 'package:zihin_tuzaklari/widgets/lab_art.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GameState g;
  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'totalXP': 240,
      'bestScore': 110,
      'gamesPlayed': 4,
      'soundEnabled': false,
      'dailyStreak': 2,
      'solved_questions': ['RIDDLE_017'],
    });
    g = GameState();
    await g.loadStats();
  });
  test('Six labs, valid choices and explanations, no manufactured rates', () {
    expect(catalog.length, 74);
    expect(catalog.map((q) => q.id).toSet().length, 74);
    for (final q in catalog) {
      expect(q.explanation.trim(), isNotEmpty);
      expect(q.bias, isNotEmpty);
      expect(q.options.toSet(), hasLength(4));
      expect(q.correctIndex, inInclusiveRange(0, 3));
      expect(q.trapRate, isNull);
      if (q.task == Task.ink) {
        expect(q.data.first, isNot(q.data.last));
        expect(q.options[q.correctIndex], inks[q.data.last]);
      }
    }
    expect(deck(null, []).map((q) => q.lab).toSet(), Lab.values.toSet());
  });
  test('New rounds exhaust fresh puzzles before repeating', () {
    for (final l in Lab.values) {
      final a = deck(
        l,
        [],
        trial: Trial.ink,
        rng: Random(2),
      ).map((q) => q.id).toList();
      final b = deck(l, a, trial: Trial.ink, rng: Random(2)).map((q) => q.id);
      expect({...a, ...b}, hasLength(12));
    }
  });
  test('Memory is restorable and five-digit test uses a subset', () {
    for (final n in [5, 7, 8, 9]) {
      final q = memory(n, 324);
      expect(q.data, hasLength(12));
      expect(q.data.where((v) => v > 0).toSet(), hasLength(n));
      expect(restoreLab(q.id).data, q.data);
    }
  });
  test('Old score, solved IDs and saved question remain available', () async {
    final old = QuestionBank.getAllQuestions(languageCode: 'tr').first;
    g.startGame([old]);
    await Future<void>.delayed(Duration.zero);
    final re = GameState();
    await re.loadStats();
    expect(re.totalXP, 240);
    expect(re.bestScore, 110);
    expect(re.dailyStreak, 2);
    expect(re.solvedQuestions, contains('RIDDLE_017'));
    expect(await re.resumeGame([old]), isTrue);
    expect(re.currentQuestion!.id, old.id);
  });
  test(
    'Resume keeps shuffled answers, daily state and credit exactly once',
    () async {
      g.startDailyChallenge(deck(null, []));
      expect(g.hasSavedGame, isTrue);
      final q = g.currentQuestion!;
      g.submitAnswer(q.correctIndex);
      await Future<void>.delayed(Duration.zero);
      final re = GameState();
      await re.loadStats();
      expect(await re.resumeGame([]), isTrue);
      expect(re.currentQuestion!.options, q.options);
      expect(re.isDailyChallenge, isTrue);
      expect(re.isAnswered, isTrue);
      expect(re.categoryCorrect[q.category], 1);
      re.submitAnswer(q.correctIndex);
      expect(re.totalXP, 250);
      expect(re.rate(q), (0, 1));
      expect(re.plays[3], 1);
      re.nextQuestion();
      re.submitAnswer(-1);
      expect(re.broken, 1);
      re.protect();
      expect(re.chain, 1);
      expect(re.wrongCount, 1);
      re.nextQuestion();
      expect(re.currentQuestion!.data, g.questions[2].data);
    },
  );
  test('Reward and wrong answers do not rewrite first attempts', () {
    final q = stories.first;
    g.startGame([q]);
    g.submitAnswer(-1);
    g.startGame([q]);
    g.submitAnswer(g.currentQuestion!.correctIndex);
    expect(g.rate(q), (1, 1));
    expect(g.plays[3], 2);
    expect(g.wins[3], 1);
    g.endGame();
    g.endGame();
    expect(g.gamesPlayed, 5);
    expect(g.hasSavedGame, isFalse);
  });
  Future<void> launch(WidgetTester t, Widget child) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(360, 740);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(
      ChangeNotifierProvider.value(
        value: g,
        child: MaterialApp(home: child),
      ),
    );
    await t.pump();
  }

  testWidgets('Covered at 1500 ms, only correct order earns memory points', (
    t,
  ) async {
    final q = memory(7, 9);
    g.startGame([q]);
    await launch(t, const LabRound());
    await t.tap(find.text('Hazırım'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 1499));
    expect(find.text('1'), findsOneWidget);
    await t.pump(const Duration(milliseconds: 1));
    expect(find.text('1'), findsNothing);
    final art = find.byType(LabArt);
    final rect = t.getRect(art);
    for (int i = 1; i <= 7; i++) {
      final pos = q.data.indexOf(i);
      await t.tapAt(
        rect.topLeft +
            Offset(
              rect.width * (pos % 4 + .5) / 4,
              rect.height * (pos ~/ 4 + .5) / 3,
            ),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(g.isCorrect, isTrue);
    expect(g.record, isTrue);
    expect(g.bestMs[7], isNotNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Ayumu challenge masks at 210 ms, first mistake closes trial', (
    t,
  ) async {
    final q = memory(5, 1);
    g.startGame([q]);
    await launch(t, const LabRound());
    await t.tap(find.text('Hazırım'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 210));
    final art = t.widget<LabArt>(find.byType(LabArt));
    expect(art.visible, isFalse);
    art.onTap!(q.data.reduce(max));
    await t.pump();
    expect(g.wrongCount, 1);
    expect(g.bestMs, isEmpty);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'Two wrong answers are hidden and the solution is still selectable',
    (t) async {
      g.startGame([stories.first]);
      g.hintUsed();
      await launch(t, const LabRound());
      final q = g.currentQuestion!;
      expect(
        q.options.where((s) => find.text(s).evaluate().isNotEmpty),
        hasLength(2),
      );
      expect(find.text(q.options[q.correctIndex]), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  test('All drawing keys match their geometry', () {
    for (final q in drawings) {
      final k = q.data[1];
      expect(q.correctIndex, switch (q.data[0]) {
        0 => [2, 3, 0, 1][k],
        1 => [1, 2, 3, 0][k],
        2 => [1, 0, 3, 2][k],
        _ => 0,
      });
    }
  });
  testWidgets('Stroop times out once and shows the trap', (t) async {
    g.startGame([stroop.first]);
    await launch(t, const LabRound());
    await t.tap(find.text('Hazırım'));
    await t.pump();
    await t.pump(const Duration(seconds: 4));
    await t.pumpAndSettle();
    expect(find.text('Süre doldu'), findsOneWidget);
    expect(find.text('Stroop etkisi'), findsOneWidget);
    expect(g.wrongCount, 1);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('Small phone, six labs, explanation, sharing and report', (
    t,
  ) async {
    await launch(t, LabHome(resume: () {}));
    Future<void> hit(String label) async {
      final f = find.text(label);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    for (final name in titles) {
      expect(find.text(name), findsOneWidget);
    }
    await hit('Sezgi tuzakları');
    for (int i = 0; i < 6; i++) {
      final q = g.currentQuestion!;
      await hit(q.options[q.correctIndex]);
      expect(find.text(q.explanation), findsOneWidget);
      if (i == 0) {
        await hit('Bu Soruyla Arkadaşını Sına 🐒');
        expect(find.text('Kartı paylaş'), findsOneWidget);
        final rendered = t.renderObject<RenderRepaintBoundary>(
          find.byWidgetPredicate(
            (w) =>
                w is RepaintBoundary &&
                w.child is ColoredBox &&
                (w.child! as ColoredBox).color == forest,
          ),
        );
        await t.runAsync(() async {
          final pic = await rendered.toImage(
            pixelRatio: 1080 / rendered.size.width,
          );
          try {
            expect(pic.width, 1080);
            final bytes = await pic.toByteData(format: ui.ImageByteFormat.png);
            expect(bytes!.getUint32(0), 0x89504e47);
          } finally {
            pic.dispose();
          }
        });
        Navigator.of(t.element(find.text('Kartı paylaş'))).pop();
        await t.pumpAndSettle();
      }
      await hit(i == 5 ? 'Raporu gör' : 'Sonraki tuzak →');
    }
    expect(find.byType(LabResult), findsOneWidget);
    await hit('Zeka & Yanılsama Raporu');
    expect(find.byType(LabProfile), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
