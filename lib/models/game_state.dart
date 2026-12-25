import 'dart:async';
import '../data/lab.dart';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zihin_tuzaklari/models/question_model.dart';
import 'package:zihin_tuzaklari/data/question_bank.dart';
import 'package:zihin_tuzaklari/services/app_language.dart';
import 'package:zihin_tuzaklari/services/sound_service.dart';

/// Geçmiş oyun sonucu
class GameResult {
  final int score;
  final int correct;
  final int wrong;
  final int total;
  final String level;
  final DateTime date;

  GameResult({
    required this.score,
    required this.correct,
    required this.wrong,
    required this.total,
    required this.level,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'score': score,
    'correct': correct,
    'wrong': wrong,
    'total': total,
    'level': level,
    'date': date.toIso8601String(),
  };

  factory GameResult.fromMap(Map<String, dynamic> m) => GameResult(
    score: m['score'] as int,
    correct: m['correct'] as int,
    wrong: m['wrong'] as int,
    total: m['total'] as int,
    level: m['level'] as String,
    date: DateTime.parse(m['date'] as String),
  );
}

class GameState extends ChangeNotifier {
  String _gameLanguageCode = 'tr';
  // ── Oyun Durumu ──
  List<Question> _questions = [];
  int _currentIndex = 0;
  int _totalScore = 0;
  int _correctCount = 0;
  int _wrongCount = 0;
  bool _isAnswered = false;
  bool _isCorrect = false;
  int _selectedIndex = -1;
  bool _isGameActive = false;
  bool _hasSavedGame = false;
  bool _magicSquareShown = false;

  // ── Zamanlayıcı ──
  Timer? _timer;
  int _timeRemaining = 45;
  int _answerTime = 0;
  double _timeProgress = 1.0;

  // ── Kategori bazlı puanlar (Radar grafik) ──
  final Map<QuestionCategory, int> _categoryScore = {};
  final Map<QuestionCategory, int> _categoryTotal = {};
  final Map<QuestionCategory, int> _categoryCorrect = {};
  final Map<QuestionCategory, int> _categorySolved = {};

  // ── İstatistikler ──
  int _totalXP = 0;
  int _gamesPlayed = 0;
  int _bestScore = 0;
  List<GameResult> _history = [];
  final Map<QuestionCategory, int> _lifetimeCorrect = {};
  final Map<QuestionCategory, int> _lifetimeSolved = {};
  bool _isDailyChallenge = false;
  int _dailyStreak = 0;
  String? _lastDailyCompleted;

  // ── Çözülmüş Sorular (Asla tekrar gösterilmez) ──
  Set<String> _solvedQuestions = {};

  // ── Getters ──
  List<Question> get questions => _questions;
  int get currentIndex => _currentIndex;
  int get totalScore => _totalScore;
  int get correctCount => _correctCount;
  int get wrongCount => _wrongCount;
  bool get isAnswered => _isAnswered;
  bool get isCorrect => _isCorrect;
  int get selectedIndex => _selectedIndex;
  bool get isGameActive => _isGameActive;
  bool get hasSavedGame => _hasSavedGame;
  int get timeRemaining => _timeRemaining;
  int get answerTime => _answerTime;
  double get timeProgress => _timeProgress;
  int get totalXP => _totalXP;
  int get gamesPlayed => _gamesPlayed;
  int get bestScore => _bestScore;
  List<GameResult> get history => _history;
  Map<QuestionCategory, int> get lifetimeCorrect => _lifetimeCorrect;
  Map<QuestionCategory, int> get lifetimeSolved => _lifetimeSolved;
  bool get todayDone => _lastDailyCompleted == _dateKey(DateTime.now());
  bool get isDailyChallenge => _isDailyChallenge;
  int get dailyStreak => _dailyStreak;
  Map<QuestionCategory, int> get categoryScore => _categoryScore;
  Map<QuestionCategory, int> get categoryTotal => _categoryTotal;
  Map<QuestionCategory, int> get categoryCorrect => _categoryCorrect;
  Map<QuestionCategory, int> get categorySolved => _categorySolved;
  Set<String> get solvedQuestions => _solvedQuestions;
  int get solvedCount => _solvedQuestions.length;

  Question? get currentQuestion =>
      _questions.isNotEmpty && _currentIndex < _questions.length
      ? _questions[_currentIndex]
      : null;

  bool get isLastQuestion => _currentIndex >= _questions.length - 1;
  int get questionCount => _questions.length;
  int get maxScore => _questions.length * 10;
  IQLevel get iqLevel => IQLevelExtension.fromScore(_totalScore);

  double getCategoryPercentage(QuestionCategory cat) {
    final total = _categoryTotal[cat] ?? 0;
    final score = _categoryScore[cat] ?? 0;
    if (total == 0) return 0;
    return (score / total).clamp(0.0, 1.0);
  }

  double getLifetimeAccuracy(QuestionCategory cat) {
    final solved = _lifetimeSolved[cat] ?? 0;
    if (solved == 0) return 0;
    return ((_lifetimeCorrect[cat] ?? 0) / solved).clamp(0.0, 1.0);
  }

  String getCategoryComment(QuestionCategory cat) {
    final pct = getCategoryPercentage(cat);
    if (pct >= 0.9) return 'Olağanüstü! Bu alanda zihnin keskin.';
    if (pct >= 0.7) return 'Güçlü performans, ama daha iyisi mümkün.';
    if (pct >= 0.5) return 'Ortalama. Biraz daha derinleşmelisin.';
    if (pct >= 0.3) return 'Burada batmışsın dostum!';
    return 'Bu alan senin kör noktanız gibi görünüyor.';
  }

  // ═══════════════════════════════════════════════════════════════════
  // ── YENİ OYUN BAŞLAT ──
  // ═══════════════════════════════════════════════════════════════════
  List<String> recent = [];
  final attempts = <String, bool>{};
  final wins = List.filled(5, 0), plays = List.filled(5, 0);
  int chain = 0, broken = 0;
  bool savedChain = false, record = false, usedReward = false, hint = false;
  final bestMs = <int, int>{};
  int get size => currentQuestion!.data.where((n) => n > 0).length;
  int axis(Question q) => switch (q.lab!) {
    Lab.intuition => 3,
    Lab.attention => 0,
    Lab.logic => 1,
    Lab.space => 0,
    Lab.mystery => 1,
    Lab.reflex => q.task == Task.ink ? 4 : 2,
  };
  String group(Question q) => '${q.task.name}_${q.lab!.name}:';
  (int, int) rate(Question q) {
    final results = attempts.entries.where((e) => e.key.startsWith(group(q)));
    return (results.where((e) => !e.value).length, results.length);
  }

  void protect() {
    if (!isAnswered || isCorrect || broken == 0 || savedChain) return;
    chain = broken;
    broken = 0;
    savedChain = true;
    usedReward = true;
    _saveCurrentGame();
    notifyListeners();
  }

  void hintUsed() {
    usedReward = true;
    hint = true;
    _saveCurrentGame();
    notifyListeners();
  }

  void remember(String id) {
    recent.remove(id);
    recent.add(id);
    if (recent.length > 200) recent.removeAt(0);
    unawaited(
      SharedPreferences.getInstance().then(
        (p) => p.setStringList('lab_recent', recent),
      ),
    );
  }

  void startGame(List<Question> questions, {bool daily = false}) {
    if (questions.isEmpty) return;
    chain = broken = 0;
    hint = savedChain = record = usedReward = false;
    _gameLanguageCode = questions.first.lab != null
        ? 'tr'
        : AppLanguage.instance.code;
    _isDailyChallenge = daily;
    final rng = Random();
    _questions = List.of(questions);
    if (questions.first.lab == null) _questions.shuffle(rng);

    // Seçenekleri karıştır
    _questions = _questions.map((q) {
      final correctOption = q.options[q.correctIndex];
      final shuffled = List<String>.from(q.options)..shuffle(rng);
      final newIndex = shuffled.indexOf(correctOption);
      return q.task == Task.memory ? q : q.ordered(shuffled, newIndex);
    }).toList();

    // Magic Square sorusunu ilk kez oynayanlar için 3. sıraya (index 2) zorla ekle
    if (!_magicSquareShown && _questions.length >= 3) {
      final magicIndex = _questions.indexWhere(
        (q) => q.id == 'MAGIC_SQUARE_001',
      );
      if (magicIndex != -1) {
        final mq = _questions.removeAt(magicIndex);
        _questions.insert(2, mq);
        _magicSquareShown = true;
        SharedPreferences.getInstance().then(
          (prefs) => prefs.setBool('magicSquareShown', true),
        );
      }
    }

    _currentIndex = 0;
    _totalScore = 0;
    _correctCount = 0;
    _wrongCount = 0;
    _isAnswered = false;
    _isCorrect = false;
    _selectedIndex = -1;
    _isGameActive = true;
    _hasSavedGame = true;
    if (currentQuestion!.lab != null) remember(currentQuestion!.id);
    _categoryScore.clear();
    _categoryTotal.clear();
    _categoryCorrect.clear();
    _categorySolved.clear();

    for (final q in _questions) {
      _categoryTotal[q.category] = (_categoryTotal[q.category] ?? 0) + 10;
    }

    _startTimer();
    notifyListeners();
    _saveCurrentGame();
  }

  /// Her gün her bilişsel alandan bir soru seçilen özgün laboratuvar modu.
  void startDailyChallenge(List<Question> questions) {
    startGame(questions, daily: true);
  }

  // ═══════════════════════════════════════════════════════════════════
  // ── KALDIĞIN YERDEN DEVAM ET ──
  // ═══════════════════════════════════════════════════════════════════
  Future<bool> resumeGame(List<Question> allQuestions) async {
    final prefs = await SharedPreferences.getInstance();
    final savedJson = prefs.getString('savedGame');
    if (savedJson == null) return false;

    try {
      final data = jsonDecode(savedJson) as Map<String, dynamic>;
      _gameLanguageCode = data['languageCode'] as String? ?? 'tr';
      // A saved game keeps its original question language even when the user
      // switches the app language. This also preserves pre-localization saves.
      final savedLanguageQuestions = QuestionBank.getAllQuestions(
        languageCode: _gameLanguageCode,
      );
      final savedIds = List<String>.from(data['questionIds'] as List);
      final savedCorrectIndices = List<int>.from(
        data['correctIndices'] as List,
      );
      final savedOptions = (data['options'] as List)
          .map((e) => List<String>.from(e as List))
          .toList();

      // Soruları kayıtlı sıraya göre yeniden oluştur
      _questions = [];
      for (int i = 0; i < savedIds.length; i++) {
        final orig = savedIds[i].startsWith('lab_')
            ? restoreLab(savedIds[i])
            : savedLanguageQuestions.firstWhere(
                (q) => q.id == savedIds[i],
                orElse: () =>
                    allQuestions.firstWhere((q) => q.id == savedIds[i]),
              );
        _questions.add(orig.ordered(savedOptions[i], savedCorrectIndices[i]));
      }

      _currentIndex = data['currentIndex'] as int;
      _totalScore = data['totalScore'] as int;
      _correctCount = data['correctCount'] as int;
      _wrongCount = data['wrongCount'] as int;
      _isDailyChallenge = data['daily'] ?? false;
      _isAnswered =
          data['answered'] ?? (_correctCount + _wrongCount > _currentIndex);
      _selectedIndex = data['picked'] ?? -1;
      _isCorrect = _isAnswered && currentQuestion!.checkAnswer(_selectedIndex);
      chain = data['chain'] ?? 0;
      broken = data['broken'] ?? 0;
      savedChain = data['savedChain'] ?? false;
      hint = data['hint'] ?? false;
      usedReward = data['reward'] ?? false;
      record = data['record'] ?? false;
      _isGameActive = true;

      // Kategori totalleri yeniden hesapla
      _categoryScore.clear();
      _categoryTotal.clear();
      _categoryCorrect.clear();
      _categorySolved.clear();
      for (final entry in {
        'scores': _categoryScore,
        'correctByCat': _categoryCorrect,
        'solvedByCat': _categorySolved,
      }.entries) {
        if (data[entry.key] != null) {
          _restoreCategoryMap(data[entry.key], entry.value);
        }
      }
      for (final q in _questions) {
        _categoryTotal[q.category] = (_categoryTotal[q.category] ?? 0) + 10;
      }

      _startTimer();
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Cevap Ver ──
  void submitAnswer(int index, {int? elapsedMs}) {
    if (_isAnswered || !_isGameActive) return;
    _timer?.cancel();
    SoundService.instance.stopTickSound();
    _selectedIndex = index;
    _isAnswered = true;
    _answerTime = (elapsedMs ?? 0) ~/ 1000;
    _isCorrect = currentQuestion!.checkAnswer(index);

    final q = currentQuestion!;
    if (q.lab != null) {
      broken = _isCorrect ? 0 : chain;
      chain = _isCorrect ? chain + 1 : 0;
      final a = axis(q);
      plays[a]++;
      if (_isCorrect) wins[a]++;
      attempts.putIfAbsent(group(q) + q.id, () => _isCorrect);
      if (_isCorrect &&
          q.task == Task.memory &&
          elapsedMs != null &&
          elapsedMs > 0 &&
          elapsedMs < (bestMs[size] ?? 1 << 30)) {
        record = true;
        bestMs[size] = elapsedMs;
      }
    }
    final cat = q.category;
    _categorySolved[cat] = (_categorySolved[cat] ?? 0) + 1;
    _lifetimeSolved[cat] = (_lifetimeSolved[cat] ?? 0) + 1;

    if (_isCorrect) {
      _correctCount++;
      final points = currentQuestion!.calculatePoints(_answerTime);
      _totalScore += points;
      _categoryScore[cat] = (_categoryScore[cat] ?? 0) + points;
      _categoryCorrect[cat] = (_categoryCorrect[cat] ?? 0) + 1;
      _lifetimeCorrect[cat] = (_lifetimeCorrect[cat] ?? 0) + 1;
      _totalXP += points;
      SoundService.instance.playCorrect();
    } else {
      _wrongCount++;
      SoundService.instance.playWrong();
    }

    // Soruyu çözülmüş olarak işaretle
    _solvedQuestions.add(currentQuestion!.id);
    if (q.lab == null) remember(q.id);
    _saveSolvedQuestions();
    unawaited(_saveStats());

    notifyListeners();
    _saveCurrentGame();
  }

  // ── Sonraki Soru ──
  void nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      hint = false;
      broken = 0;
      _currentIndex++;
      if (currentQuestion!.lab != null) remember(currentQuestion!.id);
      _isAnswered = false;
      _isCorrect = false;
      _selectedIndex = -1;
      _startTimer();
      notifyListeners();
      _saveCurrentGame();
    }
  }

  // ── Zamanlayıcı (devre dışı — süre sınırı yok) ──
  void _startTimer() {
    _timer?.cancel();
    _timeRemaining = 9999;
    _timeProgress = 1.0;
    _answerTime = 0;
    // Timer intentionally disabled — no time limit
  }

  // ── Oyunu Bitir ──
  void endGame() {
    if (!_isGameActive) return;
    _timer?.cancel();
    SoundService.instance.stopTickSound();
    _isGameActive = false;
    _hasSavedGame = false;
    _gamesPlayed++;
    if (_totalScore > _bestScore) _bestScore = _totalScore;

    // Geçmişe ekle
    _history.insert(
      0,
      GameResult(
        score: _totalScore,
        correct: _correctCount,
        wrong: _wrongCount,
        total: _questions.length,
        level: currentQuestion?.lab == null ? iqLevel.title : 'Akıl tuzakları',
        date: DateTime.now(),
      ),
    );

    if (_isDailyChallenge) {
      final today = _dateKey(DateTime.now());
      if (_lastDailyCompleted != today) {
        final yesterday = _dateKey(
          DateTime.now().subtract(const Duration(days: 1)),
        );
        _dailyStreak = _lastDailyCompleted == yesterday ? _dailyStreak + 1 : 1;
        _lastDailyCompleted = today;
      }
    }

    _clearSavedGame();
    _saveStats();
    notifyListeners();
  }

  // ═══════════════════════════════════════════════════════════════════
  // ── KAYIT SİSTEMİ ──
  // ═══════════════════════════════════════════════════════════════════
  Future<void> _saveCurrentGame() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      for (final e in {
        'scores': _categoryScore,
        'correctByCat': _categoryCorrect,
        'solvedByCat': _categorySolved,
      }.entries)
        e.key: jsonEncode({
          for (final k in e.value.entries) k.key.name: k.value,
        }),
      'languageCode': _gameLanguageCode,
      'questionIds': _questions.map((q) => q.id).toList(),
      'correctIndices': _questions.map((q) => q.correctIndex).toList(),
      'options': _questions.map((q) => q.options).toList(),
      'currentIndex': _currentIndex,
      'totalScore': _totalScore,
      'correctCount': _correctCount,
      'wrongCount': _wrongCount,
      'daily': _isDailyChallenge,
      'answered': _isAnswered,
      'picked': _selectedIndex,
      'chain': chain,
      'broken': broken,
      'savedChain': savedChain,
      'hint': hint,
      'record': record,
      'reward': usedReward,
    };
    await prefs.setString('savedGame', jsonEncode(data));
  }

  Future<void> _clearSavedGame() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('savedGame');
  }

  // ── SharedPreferences ──
  Future<void> loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    recent = prefs.getStringList('lab_recent') ?? [];
    final lab = jsonDecode(prefs.getString('lab_profile') ?? '{}') as Map;
    if (lab.isNotEmpty) {
      attempts.addAll(Map<String, bool>.from(lab['first']));
      for (int i = 0; i < 5; i++) {
        plays[i] = lab['plays'][i];
        wins[i] = lab['wins'][i];
      }
      for (final e in (lab['best'] as Map).entries) {
        bestMs[int.parse(e.key)] = e.value;
      }
    }
    _totalXP = prefs.getInt('totalXP') ?? 0;
    _gamesPlayed = prefs.getInt('gamesPlayed') ?? 0;
    _bestScore = prefs.getInt('bestScore') ?? 0;
    _hasSavedGame = prefs.getString('savedGame') != null;
    _magicSquareShown = prefs.getBool('magicSquareShown') ?? false;
    _dailyStreak = prefs.getInt('dailyStreak') ?? 0;
    _lastDailyCompleted = prefs.getString('lastDailyCompleted');

    final lifetimeCorrectJson = prefs.getString('lifetimeCorrect');
    final lifetimeSolvedJson = prefs.getString('lifetimeSolved');
    if (lifetimeCorrectJson != null) {
      _restoreCategoryMap(lifetimeCorrectJson, _lifetimeCorrect);
    }
    if (lifetimeSolvedJson != null) {
      _restoreCategoryMap(lifetimeSolvedJson, _lifetimeSolved);
    }

    // Çözülmüş soruları yükle
    final solvedList = prefs.getStringList('solved_questions');
    if (solvedList != null) {
      _solvedQuestions = solvedList.toSet();
    }

    // Geçmiş sonuçları yükle
    final historyJson = prefs.getString('gameHistory');
    if (historyJson != null) {
      final list = jsonDecode(historyJson) as List;
      _history = list
          .map((m) => GameResult.fromMap(m as Map<String, dynamic>))
          .toList();
    }

    await SoundService.instance.init();
    notifyListeners();
  }

  Future<void> _saveStats() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'lab_profile',
      jsonEncode({
        'first': attempts,
        'plays': plays,
        'wins': wins,
        'best': {for (final e in bestMs.entries) e.key.toString(): e.value},
      }),
    );
    await prefs.setInt('totalXP', _totalXP);
    await prefs.setInt('gamesPlayed', _gamesPlayed);
    await prefs.setInt('bestScore', _bestScore);
    await prefs.setInt('dailyStreak', _dailyStreak);
    if (_lastDailyCompleted != null) {
      await prefs.setString('lastDailyCompleted', _lastDailyCompleted!);
    }
    await prefs.setString(
      'lifetimeCorrect',
      jsonEncode({
        for (final entry in _lifetimeCorrect.entries)
          entry.key.name: entry.value,
      }),
    );
    await prefs.setString(
      'lifetimeSolved',
      jsonEncode({
        for (final entry in _lifetimeSolved.entries)
          entry.key.name: entry.value,
      }),
    );

    // Max 20 geçmiş kaydet
    final historyToSave = _history.take(20).toList();
    await prefs.setString(
      'gameHistory',
      jsonEncode(historyToSave.map((r) => r.toMap()).toList()),
    );
  }

  Future<void> _saveSolvedQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('solved_questions', _solvedQuestions.toList());
  }

  void _restoreCategoryMap(
    String json,
    Map<QuestionCategory, int> destination,
  ) {
    final decoded = jsonDecode(json) as Map<String, dynamic>;
    for (final category in QuestionCategory.values) {
      final value = decoded[category.name];
      if (value is int) destination[category] = value;
    }
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _timer?.cancel();
    SoundService.instance.dispose();
    super.dispose();
  }
}
