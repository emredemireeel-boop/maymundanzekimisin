import 'mirror_trail.dart' show MirrorEntry;
import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:share_plus/share_plus.dart';
import 'package:in_app_review/in_app_review.dart';
import '../models/game_state.dart';
import '../models/question_model.dart';
import '../data/lab.dart';
import '../l10n/app_text.dart';
import '../widgets/lab_art.dart';
import '../widgets/burst.dart';
import '../widgets/banner_ad_widget.dart';
import '../config/ad_config.dart';
import '../services/ad_service.dart';
import 'quiz_screen.dart';
import 'multiplayer_setup_screen.dart';
import 'settings_screen.dart';

const colors = [
  Color(0xffffde8c),
  lilac,
  leaf,
  Color(0xffa8e4e6),
  coral,
  Color(0xfff8bfd6),
];
const icons = [
  Icons.bolt_rounded,
  Icons.manage_search,
  Icons.grid_view_rounded,
  Icons.account_tree_outlined,
  Icons.change_history,
  Icons.fingerprint,
];
const labels = [
  'İlk cevaba dikkat',
  'Kelime avı',
  'Hafıza ve Stroop',
  'İpuçlarını birleştir',
  'Çizgiler ve aynalar',
  'Mini gizemler',
];
Widget action(
  String title,
  VoidCallback? fn, {
  Color bg = forest,
  Color fg = Colors.white,
  IconData? icon,
}) => FilledButton(
  style: FilledButton.styleFrom(
    backgroundColor: bg,
    foregroundColor: fg,
    minimumSize: const Size(0, 54),
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17)),
  ),
  onPressed: fn,
  child: Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (icon != null) ...[Icon(icon, size: 21), const SizedBox(width: 9)],
      Flexible(
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: font(16, fn == null ? Colors.black45 : fg),
        ),
      ),
    ],
  ),
);
Widget sheet(List<Widget> children, {ScrollController? scroll}) => SafeArea(
  child: Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SingleChildScrollView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  ),
);
Future<void> open(BuildContext c, Widget w) =>
    Navigator.of(c).push<void>(MaterialPageRoute(builder: (_) => w));

class LabHome extends StatelessWidget {
  final VoidCallback resume;
  const LabHome({super.key, required this.resume});
  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    Future<void> start(Lab? lab, [Trial? trial]) async {
      final now = DateTime.now();
      if (g.hasSavedGame) {
        final replace = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Yeni tur başlasın mı?'),
            content: const Text(
              'Yarım kalan turun yerine yeni tur kaydedilecek. Kazandığın XP sende kalır.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('Geri'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Yeni tur'),
              ),
            ],
          ),
        );
        if (replace != true || !context.mounted) return;
      }
      if (lab == null) {
        g.startDailyChallenge(
          deck(
            null,
            g.recent,
            rng: Random(now.year * 10000 + now.month * 100 + now.day),
          ),
        );
      } else {
        g.startGame(deck(lab, g.recent, trial: trial));
      }
      await open(context, const QuizScreen());
    }

    void choose(Lab l) {
      if (l != Lab.reflex) {
        start(l);
        return;
      }
      showModalBottomSheet<Trial>(
        context: context,
        backgroundColor: paper,
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Refleks laboratuvarı', style: font(25)),
                gap(),
                action(
                  'Şempanze  •  7 → 9 sayı',
                  () => Navigator.pop(c, Trial.memory),
                ),
                gap(9),
                action(
                  'Stroop  •  Mürekkebi seç',
                  () => Navigator.pop(c, Trial.ink),
                  bg: lilac,
                  fg: forest,
                ),
                gap(9),
                action(
                  'Ayumu  •  210 ms',
                  () => Navigator.pop(c, Trial.ayumu),
                  bg: leaf,
                  fg: forest,
                ),
                gap(),
                Text(benchmark, style: font(14, forest, FontWeight.w500)),
              ],
            ),
          ),
        ),
      ).then((t) {
        if (t != null && context.mounted) start(l, t);
      });
    }

    return Scaffold(
      backgroundColor: paper,
      body: sheet([
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                'assets/logo.png',
                width: 48,
                height: 48,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text('Maymundan\nZeki Misin?', style: font(19))),
            IconButton(
              tooltip: 'Ayarlar',
              onPressed: () => open(context, const SettingsScreen()),
              icon: const Icon(Icons.tune_rounded, color: forest),
            ),
          ],
        ),
        gap(19),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: panel(forest),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 8,
                children: [
                  Text('🔥 ${g.dailyStreak} gün', style: font(14, leaf)),
                  Text('${g.totalXP} XP', style: font(14, leaf)),
                ],
              ),
              gap(12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      g.todayDone
                          ? 'Bugünün turu tamam!'
                          : 'İlk fikrine ne kadar güveniyorsun?',
                      style: font(24, Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const CustomPaint(size: Size.square(90), painter: Chimp()),
                ],
              ),
              gap(8),
              Text(
                g.todayDone
                    ? 'Yarın yeni bir düello var.'
                    : '6 tuzak  •  6 farklı etap',
                style: font(15, Colors.white70),
              ),
              gap(16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: leaf,
                  padding: const EdgeInsets.all(15),
                ),
                onPressed: g.todayDone
                    ? () => open(context, const LabProfile())
                    : () => start(null),
                child: AppText(
                  g.todayDone ? 'Raporumu aç' : '🧬 Günün Zihin Düellosu',
                  style: font(16),
                ),
              ),
            ],
          ),
        ),
        if (g.hasSavedGame) ...[
          gap(10),
          action('Kaldığın yerden devam et', resume, icon: Icons.play_arrow),
        ],
        const SizedBox(height:12),
        const MirrorEntry(),
        gap(22),
        Text('Tuzak seç', style: font(23)),
        gap(12),
        LayoutBuilder(
          builder: (context, box) {
            final cols =
                box.maxWidth < 300 ||
                    MediaQuery.textScalerOf(context).scale(16) > 20
                ? 1
                : 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final l in Lab.values)
                  SizedBox(
                    width: (box.maxWidth - 10 * (cols - 1)) / cols,
                    child: Material(
                      color: colors[l.index],
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => choose(l),
                        child: Padding(
                          padding: const EdgeInsets.all(15),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Icon(icons[l.index], size: 30, color: forest),
                                  const Icon(
                                    Icons.north_east_rounded,
                                    color: forest,
                                    size: 18,
                                  ),
                                ],
                              ),
                              gap(18),
                              Text(titles[l.index], style: font(17)),
                              gap(4),
                              Text(
                                labels[l.index],
                                style: font(13, forest, FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        gap(),
        action(
          'Zeka & Yanılsama Raporu',
          () => open(context, const LabProfile()),
          icon: Icons.bar_chart_rounded,
        ),
        gap(10),
        action(
          'Arkadaşlarla oyna',
          () => open(context, const MultiplayerSetupScreen()),
          bg: Colors.white,
          fg: forest,
          icon: Icons.people_alt_outlined,
        ),
      ]),
    );
  }
}

const benchmark =
    'Ayumu, beş sayının 210 ms gösterildiği deneyde yaklaşık %79 başarıya ulaştı. Bu tek bir şempanzenin sonucu. Ekran ve alıştırma koşulları farklı olabilir. Kaynak • Silberberg ve Kearns, 2009, PMID 19115068.';

class LabProfile extends StatelessWidget {
  const LabProfile({super.key});
  @override
  Widget build(BuildContext context) {
    final g = context.watch<GameState>();
    const names = [
      'Dikkat',
      'Mantık',
      'Görsel hafıza',
      'Tuzak sezgisi',
      'Soğukkanlılık',
    ];
    const detail = [
      'Sözcük ve şekil ayrıntıları',
      'Çıkarım ve gizemler',
      'Sayıları sırayla açma',
      'Otomatik yanıta direnme',
      'Süreli Stroop turları',
    ];
    final tried =
        [
          for (int i = 0; i < 5; i++)
            if (g.plays[i] > 0) i,
        ]..sort(
          (a, b) => (g.wins[a] * g.plays[b]).compareTo(g.wins[b] * g.plays[a]),
        );
    return Scaffold(
      backgroundColor: paper,
      body: sheet([
        Row(
          children: [
            const BackButton(color: forest),
            Expanded(child: Text('Zeka & Yanılsama Raporu', style: font(22))),
          ],
        ),
        gap(),
        Container(
          decoration: panel(forest),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${g.totalXP} XP  •  ${g.gamesPlayed} oyun',
                style: font(21, leaf),
              ),
              gap(5),
              Text(
                'En iyi puan  ${g.bestScore}   /   Günlük seri  ${g.dailyStreak}',
                style: font(14, Colors.white),
              ),
              gap(),
              Text(
                tried.isEmpty
                    ? 'İlk turunu tamamla ve güçlü yanlarını gör.'
                    : 'Bir sonraki antrenman için öneri: ${detail[tried.first]}.',
                style: font(16, Colors.white),
              ),
            ],
          ),
        ),
        for (int i = 0; i < 5; i++) ...[
          gap(12),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: panel(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 12,
                  children: [
                    Text(names[i], style: font(18)),
                    Text(
                      g.plays[i] == 0
                          ? 'Henüz oynanmadı'
                          : '%${(100 * g.wins[i] / g.plays[i]).round()}  ·  ${g.wins[i]}/${g.plays[i]}',
                      style: font(15),
                    ),
                  ],
                ),
                gap(9),
                LinearProgressIndicator(
                  value: g.plays[i] == 0 ? 0 : g.wins[i] / g.plays[i],
                  minHeight: 10,
                  borderRadius: BorderRadius.circular(10),
                  color: forest,
                  backgroundColor: colors[i],
                ),
                gap(6),
                Text(detail[i], style: font(13, forest, FontWeight.w500)),
              ],
            ),
          ),
        ],
        if (g.bestMs.isNotEmpty) ...[
          gap(),
          Text('En hızlı doğru sıraların', style: font(19)),
          for (final n in [5, 7, 8, 9])
            if (g.bestMs.containsKey(n))
              Text(
                '$n sayı   ·   ${seconds(g.bestMs[n]!)} sn',
                style: font(16),
              ),
        ],
        gap(),
        Text(
          'Yüzdeler yeni modlardaki doğru cevaplarını gösterir. Bu bir klinik değerlendirme veya IQ ölçümü değildir.',
          style: font(14, forest, FontWeight.w500),
        ),
        if (g.history.isNotEmpty) ...[
          gap(),
          Text('Son oyunlar', style: font(20)),
          for (final h in g.history.take(6))
            Text(
              '${h.date.day}.${h.date.month}  ·  ${h.correct}/${h.total} doğru  ·  ${h.score} puan',
              style: font(15),
            ),
        ],
      ]),
    );
  }
}

String seconds(int ms) => (ms / 1000).toStringAsFixed(2).replaceAll('.', ',');

class LabRound extends StatefulWidget {
  const LabRound({super.key});
  @override
  State<LabRound> createState() => _Round();
}

class _Round extends State<LabRound> with WidgetsBindingObserver {
  final scroll = ScrollController();
  final picked = <int>[];
  final clock = Stopwatch();
  Timer? timer;
  bool busy = false, preview = false, started = false;
  int left = 4000;
  GameState get g => context.read<GameState>();
  Question get q => g.currentQuestion!;
  bool get memoryTask => q.task == Task.memory;
  bool get speed => q.task == Task.ink;
  int get showMs => g.size == 5 ? 210 : 1500;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AdService.instance.rewardReady.addListener(_updateRewards);
    clock.start();
  }

  void _updateRewards() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AdService.instance.rewardReady.removeListener(_updateRewards);
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted || g.isAnswered) return;
    if (state != AppLifecycleState.resumed) {
      clock.stop();
      if (started) {
        timer?.cancel();
        setState(() {
          started = preview = false;
          picked.clear();
          left = 4000;
        });
      }
    } else if (!started) {
      clock.start();
    }
  }

  void play() {
    if (started || g.isAnswered) return;
    if (scroll.hasClients) scroll.jumpTo(0);
    setState(() {
      started = true;
      preview = memoryTask;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !started) return;
      clock
        ..reset()
        ..start();
      if (memoryTask) {
        timer = Timer(Duration(milliseconds: showMs), () {
          if (!mounted) return;
          setState(() => preview = false);
          clock.reset();
        });
      } else {
        timer = Timer.periodic(const Duration(milliseconds: 50), (tick) {
          if (!mounted) return;
          final remaining = max<int>(
            0,
            4000 - max<int>(clock.elapsedMilliseconds, tick.tick * 50),
          );
          if (remaining == 0) {
            answer(-1);
          } else {
            setState(() => left = remaining);
          }
        });
      }
    });
  }

  void answer(int index) {
    if (g.isAnswered || busy) return;
    timer?.cancel();
    clock.stop();
    g.submitAnswer(index, elapsedMs: clock.elapsedMilliseconds);
    setState(() => started = preview = false);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void touch(int n) {
    if (!started || preview || picked.contains(n) || g.isAnswered) return;
    final sorted = q.data.where((v) => v > 0).toList()..sort();
    if (n != sorted[picked.length]) {
      answer(1);
      return;
    }
    setState(() => picked.add(n));
    if (picked.length == sorted.length) answer(0);
  }

  Future<void> reward(bool save) async {
    if (busy) return;
    final ads = AdService.instance;
    if (!ads.isRewardedInterstitialReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Şu anda reklam yok. Ücretsiz devam edebilirsin.'),
        ),
      );
      return;
    }
    setState(() => busy = true);
    clock.stop();
    final done = Completer<void>();
    bool earned = false;
    void close() {
      if (!done.isCompleted) done.complete();
    }

    try {
      ads.showRewardedInterstitialAd(
        onRewarded: () => earned = true,
        creditAnswers: false,
        onNotAvailable: close,
        onAdClosed: close,
      );
      await done.future;
    } catch (_) {
      earned = false;
    }
    if (!mounted) return;
    if (earned) {
      if (save) {
        g.protect();
      } else {
        g.hintUsed();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reklam tamamlanmadı. Ödül verilmedi.')),
      );
    }
    if (!g.isAnswered) clock.start();
    setState(() => busy = false);
  }

  Future<void> next() async {
    if (busy || !g.isAnswered) return;
    if (!g.isLastQuestion) {
      g.nextQuestion();
      picked.clear();
      left = 4000;
      clock
        ..reset()
        ..start();
      if (scroll.hasClients) scroll.jumpTo(0);
      setState(() {});
      return;
    }
    setState(() => busy = true);
    final game = g;
    game.endGame();
    void finish() {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LabResult()),
        );
      }
    }

    if (game.gamesPlayed % 3 == 0 &&
        !game.usedReward &&
        !game.record &&
        game.correctCount < game.questionCount) {
      AdService.instance.showInterstitialAtBreak(onComplete: finish);
    } else {
      finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();
    final mq = q;
    final flash = memoryTask || speed;
    final solved = game.isAnswered;
    final (errors, total) = game.rate(q);
    final eliminated = [
      for (int i = 0; i < q.options.length; i++)
        if (i != q.correctIndex) i,
    ]..shuffle(Random(q.id.codeUnits.fold<int>(0, (a, b) => a * 31 + b)));
    final sorted = q.data.where((v) => v > 0).toList()..sort();
    final prefix = memoryTask
        ? 'Şempanze'
        : speed
        ? 'Stroop'
        : titles[q.lab!.index];
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        backgroundColor: paper,
        bottomNavigationBar: flash
            ? null
            : ValueListenableBuilder(
                valueListenable: AdService.instance.adsReady,
                builder: (_, ready, child) => ready
                    ? const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: 18),
                          Divider(height: 1),
                          SizedBox(height: 12),
                          BannerAdWidget(placement: BannerPlacement.soloQuiz),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
        body: sheet([
          Row(
            children: [
              IconButton(
                tooltip: 'Kaydet ve çık',
                icon: const Icon(Icons.close, color: forest),
                onPressed: busy ? null : () => Navigator.pop(context),
              ),
              Expanded(child: Text(prefix, style: font(17))),
              Text(
                '${game.currentIndex + 1} / ${game.questionCount}',
                style: font(16),
              ),
            ],
          ),
          gap(4),
          Row(
            children: [
              for (int i = 0; i < game.questionCount; i++)
                Expanded(
                  child: Container(
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: panel(
                      i <= game.currentIndex ? forest : const Color(0xffdaddd5),
                    ),
                  ),
                ),
            ],
          ),
          gap(),
          if (!started)
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 10,
              children: [
                Text('🍌 ${game.totalScore} puan', style: font(15)),
                Text('🔥 ${game.chain} seri', style: font(15)),
              ],
            ),
          gap(12),
          if (!solved) ...[
            Text(
              q.scenario,
              style: font(
                flash
                    ? 20
                    : q.scenario.length > 130
                    ? 20
                    : 24,
              ),
            ),
            gap(16),
            if (flash && !started) ...[
              Container(
                decoration: panel(colors[2]),
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      memoryTask
                          ? Icons.grid_view_rounded
                          : Icons.palette_outlined,
                      size: 46,
                      color: forest,
                    ),
                    gap(),
                    Text(
                      memoryTask
                          ? '${g.size} sayı   /   ${g.size == 5 ? "210 ms" : "1,5 sn"}'
                          : '4 saniye',
                      style: font(27),
                    ),
                    gap(8),
                    Text(
                      memoryTask
                          ? g.size == 5
                                ? '1–9 arasından beş sayı göreceksin. Arada eksik sayılar olabilir.'
                                : '1’den ${g.size}’a kadar sayıların yerini hatırla. Kutular kapanınca 1 ile başla.'
                          : 'Okuduğun sözcüğü değil, harflerin rengini işaretle.',
                      style: font(16),
                    ),
                  ],
                ),
              ),
              gap(),
              action('Hazırım', play, icon: Icons.play_arrow_rounded),
            ] else ...[
              if (speed) ...[
                LinearProgressIndicator(
                  value: left / 4000,
                  minHeight: 8,
                  color: left < 1200 ? Colors.red : forest,
                  backgroundColor: Colors.white,
                ),
                gap(6),
              ],
              if (memoryTask)
                Text(
                  preview
                      ? 'Yerlerine dikkat et'
                      : '${picked.length} / ${g.size} kutu açıldı',
                  textAlign: TextAlign.center,
                  style: font(16),
                ),
              LabArt(mq, visible: preview, picked: picked, onTap: touch),
              if (q.task != Task.text) gap(10),
              if (!memoryTask)
                for (final e in q.options.indexed) ...[
                  if (!(game.hint && eliminated.take(2).contains(e.$1))) ...[
                    action(
                      e.$2,
                      busy ? null : () => answer(e.$1),
                      bg: Colors.white,
                      fg: forest,
                    ),
                    gap(9),
                  ],
                ],
              if (!flash &&
                  !game.hint &&
                  !kIsWeb &&
                  AdService.instance.rewardReady.value)
                TextButton.icon(
                  onPressed: busy ? null : () => reward(false),
                  icon: const Icon(Icons.ondemand_video, color: forest),
                  label: Text(
                    'Ödüllü reklam izle • 2 yanlış şıkkı ele',
                    style: font(14),
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ] else ...[
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 260),
              builder: (_, v, child) => Transform.translate(
                offset: Offset(0, 12 * (1 - v)),
                child: Opacity(opacity: v, child: child),
              ),
              child: Container(
                decoration: panel(game.isCorrect ? leaf : coral),
                padding: const EdgeInsets.all(19),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      game.isCorrect
                          ? 'Tuzağı aştın!'
                          : game.selectedIndex < 0
                          ? 'Süre doldu'
                          : 'Ters köşe!',
                      style: font(25),
                    ),
                    gap(8),
                    Text(
                      memoryTask
                          ? sorted.join(' → ')
                          : 'Doğru cevap • ${q.options[q.correctIndex]}',
                      style: font(18),
                    ),
                    if (flash &&
                        clock.elapsedMilliseconds > 0 &&
                        started == false &&
                        game.selectedIndex >= 0)
                      Text(
                        '${seconds(clock.elapsedMilliseconds)} sn',
                        style: font(16),
                      ),
                  ],
                ),
              ),
            ),
            gap(12),
            Container(
              decoration: panel(),
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    game.isCorrect
                        ? '🧠 Hangi tuzağı aştın?'
                        : '🧠 Beynin Hangi Tuzağa Düştü?',
                    style: font(19),
                  ),
                  gap(9),
                  Text(q.bias, style: font(17, const Color(0xff7149ac))),
                  gap(6),
                  Text(q.explanation, style: font(17, forest, FontWeight.w500)),
                  if (q.task != Task.text) ...[gap(), LabArt(q)],
                  gap(),
                  Text(
                    q.trapRate == null
                        ? 'İlk denemelerin • $total soruda $errors hata${total > 0 ? " (%${(100 * errors / total).round()})" : ""}'
                        : 'İlk denemede yanılma • %${q.trapRate}',
                    style: font(14),
                  ),
                ],
              ),
            ),
            gap(),
            if (!kIsWeb &&
                AdService.instance.rewardReady.value &&
                game.broken > 0 &&
                !game.savedChain &&
                !game.isLastQuestion) ...[
              action(
                'Ödüllü reklam izle • ${game.broken} doğru serini kurtar',
                busy ? null : () => reward(true),
                bg: lilac,
                fg: forest,
                icon: Icons.ondemand_video,
              ),
              gap(9),
            ],
            action(
              game.isLastQuestion ? 'Raporu gör' : 'Sonraki tuzak →',
              busy ? null : next,
            ),
            gap(9),
            action(
              'Bu Soruyla Arkadaşını Sına 🐒',
              busy ? null : () => challenge(context, mq),
              bg: Colors.white,
              fg: forest,
            ),
          ],
        ], scroll: scroll),
      ),
    );
  }
}

class LabResult extends StatefulWidget {
  const LabResult({super.key});
  @override
  State<LabResult> createState() => _Result();
}

class _Result extends State<LabResult> {
  Timer? review;
  @override
  void initState() {
    super.initState();
    final g = context.read<GameState>();
    if (!kIsWeb &&
        [
          TargetPlatform.android,
          TargetPlatform.iOS,
        ].contains(defaultTargetPlatform) &&
        (g.record || g.correctCount == g.questionCount)) {
      review = Timer(const Duration(seconds: 3), () async {
        try {
          final prefs = await SharedPreferences.getInstance();
          final now = DateTime.now().millisecondsSinceEpoch;
          if (now - (prefs.getInt('lab_review') ?? 0) <
              const Duration(days: 90).inMilliseconds) {
            return;
          }
          if (await InAppReview.instance.isAvailable() &&
              mounted &&
              ModalRoute.of(context)?.isCurrent == true) {
            await prefs.setInt('lab_review', now);
            if (mounted && ModalRoute.of(context)?.isCurrent == true) {
              await InAppReview.instance.requestReview();
            }
          }
        } catch (e) {
          debugPrint('Review: $e');
        }
      });
    }
  }

  @override
  void dispose() {
    review?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = context.read<GameState>();
    final pct = (g.correctCount * 100 / g.questionCount).round();
    final ayumu = g.questions.first.task == Task.memory && g.size == 5;
    return Scaffold(
      backgroundColor: paper,
      body: Stack(
        children: [
          sheet([
            gap(26),
            Text(
              g.isDailyChallenge ? 'GÜNÜN ZİHİN DÜELLOSU' : 'TUR RAPORU',
              style: font(15),
            ),
            gap(),
            Container(
              decoration: panel(forest),
              padding: const EdgeInsets.all(23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('%$pct', style: font(56, leaf)),
                  Text(
                    '${g.correctCount} doğru  •  ${g.wrongCount} tuzak',
                    style: font(21, Colors.white),
                  ),
                  gap(),
                  Text(
                    '+${g.totalScore} XP   /   Toplam ${g.totalXP}',
                    style: font(17, Colors.white),
                  ),
                  if (g.record) ...[
                    gap(),
                    Text('Yeni hafıza rekoru!', style: font(19, leaf)),
                  ],
                ],
              ),
            ),
            gap(),
            if (ayumu) ...[
              Text('Sen %$pct   •   Ayumu ≈ %79', style: font(21)),
              gap(8),
              Text(benchmark, style: font(15, forest, FontWeight.w500)),
              gap(),
            ],
            for (final l in Lab.values)
              if (g.questions.any((q) => q.lab == l))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(titles[l.index], style: font(16))),
                      Text(
                        '${g.categoryCorrect[QuestionCategory.values[l.index]] ?? 0} / ${g.questions.where((q) => q.lab == l).length}',
                        style: font(16),
                      ),
                    ],
                  ),
                ),
            gap(),
            action(
              'Zeka & Yanılsama Raporu',
              () => open(context, const LabProfile()),
            ),
            gap(10),
            action(
              'Yeni bir tuzak seç',
              () => Navigator.pop(context),
              bg: leaf,
              fg: forest,
            ),
          ]),
          if (pct >= 80 || g.record) const Burst(),
        ],
      ),
    );
  }
}

Future<void> challenge(BuildContext context, Question q) async {
  final key = GlobalKey();
  var busy = false;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: paper,
    builder: (c) => SafeArea(
      child: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RepaintBoundary(
                    key: key,
                    child: ColoredBox(
                      color: forest,
                      child: Padding(
                        padding: const EdgeInsets.all(19),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.asset(
                                    'assets/logo.png',
                                    height: 41,
                                    width: 41,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Maymundan Zeki Misin?',
                                    style: font(18, leaf),
                                  ),
                                ),
                              ],
                            ),
                            gap(22),
                            Text(q.scenario, style: font(21, Colors.white)),
                            gap(),
                            if (q.task != Task.text)
                              Container(
                                decoration: panel(paper),
                                padding: const EdgeInsets.all(8),
                                child: LabArt(q),
                              ),
                            if (q.task == Task.memory)
                              Text(
                                'Karta bak, sonra kapatıp sıralamayı çiz.',
                                style: font(17, Colors.white),
                              )
                            else if (q.task != Task.drawing ||
                                q.data.first >= 3)
                              for (final e in q.options.indexed)
                                Padding(
                                  padding: const EdgeInsets.only(top: 9),
                                  child: Text(
                                    '${letters[e.$1]}   ${e.$2}',
                                    style: font(16, Colors.white),
                                  ),
                                ),
                            gap(20),
                            Text(
                              'İlk cevabına güveniyor musun?',
                              style: font(17, leaf),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  gap(),
                  action('Kartı paylaş', () async {
                    if (busy) return;
                    busy = true;
                    try {
                      await WidgetsBinding.instance.endOfFrame;
                      if (!c.mounted) return;
                      final box =
                          key.currentContext!.findRenderObject()!
                              as RenderRepaintBoundary;
                      final image = await box.toImage(
                        pixelRatio: 1080 / box.size.width,
                      );
                      try {
                        final bytes = await image.toByteData(
                          format: ui.ImageByteFormat.png,
                        );
                        if (bytes == null || !c.mounted) return;
                        await SharePlus.instance.share(
                          ShareParams(
                            text:
                                'Bu tuzağı aşabilir misin? 🐒 Maymundan Zeki Misin? https://play.google.com/store/apps/details?id=com.zihintuzaklari.zihin_tuzaklari',
                            files: [
                              XFile.fromData(
                                bytes.buffer.asUint8List(),
                                mimeType: 'image/png',
                              ),
                            ],
                            fileNameOverrides: ['akil-tuzagi.png'],
                            sharePositionOrigin:
                                box.localToGlobal(Offset.zero) & box.size,
                          ),
                        );
                      } finally {
                        image.dispose();
                      }
                    } catch (e) {
                      if (c.mounted) {
                        Navigator.pop(c);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Paylaşım açılamadı. Lütfen tekrar dene.',
                            ),
                          ),
                        );
                      }
                    } finally {
                      busy = false;
                    }
                  }, icon: Icons.ios_share_rounded),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
