import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'questions.dart';

void main() => runApp(const QuizUpApp());

const _violet = Color(0xFF7C3AED);
const _deep = Color(0xFF2E1065);
const _pink = Color(0xFFF472B6);
const questionsPerRound = 10;
const secondsPerQuestion = 20;

class QuizUpApp extends StatelessWidget {
  const QuizUpApp({super.key, this.skipSplash = false, this.random});
  final bool skipSplash;
  final Random? random;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _violet),
        scaffoldBackgroundColor: const Color(0xFFF6F3FF),
      ),
      home: skipSplash ? HomeScreen(random: random) : const SplashScreen(),
    );
  }
}

// ---------------------------------------------------------------- Splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, a, _) =>
            FadeTransition(opacity: a, child: const HomeScreen()),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_violet, _deep],
          ),
        ),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 1200),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  color: _pink,
                  borderRadius: BorderRadius.circular(34),
                  boxShadow: [
                    BoxShadow(
                        color: _pink.withValues(alpha: 0.6), blurRadius: 40)
                  ],
                ),
                child: const Center(
                  child: Text('?',
                      style: TextStyle(
                          fontSize: 70,
                          fontWeight: FontWeight.w900,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(height: 24),
              const Text('QuizUp',
                  style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white)),
              const Text('Think fast. Score high.',
                  style: TextStyle(color: Colors.white70)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Scores

class Scores {
  static Future<Map<String, int>> best() async {
    final p = await SharedPreferences.getInstance();
    return {
      for (final c in categories) c.name: p.getInt('quizup.best.${c.name}') ?? 0
    };
  }

  static Future<int> played() async =>
      (await SharedPreferences.getInstance()).getInt('quizup.played') ?? 0;

  /// Records a finished round. Returns true when it's a new best.
  static Future<bool> record(String category, int score) async {
    final p = await SharedPreferences.getInstance();
    await p.setInt('quizup.played', (p.getInt('quizup.played') ?? 0) + 1);
    final key = 'quizup.best.$category';
    if (score > (p.getInt(key) ?? 0)) {
      await p.setInt(key, score);
      return true;
    }
    return false;
  }
}

// ---------------------------------------------------------------- Home

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.random});
  final Random? random;
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _best = {};
  int _played = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final b = await Scores.best();
    final p = await Scores.played();
    if (mounted) {
      setState(() {
        _best = b;
        _played = p;
      });
    }
  }

  Future<void> _start(QuizCategory c) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => QuizScreen(category: c, random: widget.random)));
    _load();
  }

  static const _gradients = [
    [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
    [Color(0xFF06B6D4), Color(0xFF0E7490)],
    [Color(0xFFF472B6), Color(0xFFBE185D)],
    [Color(0xFFF59E0B), Color(0xFFB45309)],
  ];

  @override
  Widget build(BuildContext context) {
    final totalStars = _best.values.fold(0, (a, b) => a + b);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ready to play?',
                        style: TextStyle(color: Colors.black54, fontSize: 15)),
                    Text('QuizUp',
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: _deep)),
                  ],
                ),
              ),
              _Pill(icon: Icons.star_rounded, label: '$totalStars'),
              const SizedBox(width: 8),
              _Pill(icon: Icons.sports_esports_rounded, label: '$_played'),
            ]),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_violet, _deep]),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Row(children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('How it works',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18)),
                      SizedBox(height: 6),
                      Text(
                          '$questionsPerRound questions · $secondsPerQuestion seconds each.\nBeat your best score in every category.',
                          style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                ),
                Icon(Icons.emoji_events_rounded, color: _pink, size: 54),
              ]),
            ),
            const SizedBox(height: 24),
            const Text('Choose a category',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            ...List.generate(categories.length, (i) {
              final c = categories[i];
              final g = _gradients[i % _gradients.length];
              final best = _best[c.name] ?? 0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  borderRadius: BorderRadius.circular(22),
                  clipBehavior: Clip.antiAlias,
                  child: Ink(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(colors: g)),
                    child: InkWell(
                      onTap: () => _start(c),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(children: [
                          Text(c.emoji, style: const TextStyle(fontSize: 38)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800)),
                                Text(
                                    '${c.questions.length} questions · Best $best/$questionsPerRound',
                                    style: const TextStyle(
                                        color: Colors.white70)),
                              ],
                            ),
                          ),
                          const CircleAvatar(
                            backgroundColor: Colors.white24,
                            child: Icon(Icons.play_arrow_rounded,
                                color: Colors.white),
                          ),
                        ]),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 18, color: _violet),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- Quiz

class RoundQuestion {
  RoundQuestion(this.q, this.options);
  final Question q;
  final List<String> options;
  String? picked;
  bool get correct => picked == q.answer;
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.category, this.random});
  final QuizCategory category;
  final Random? random;
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<RoundQuestion> _round;
  int _index = 0;
  bool _answered = false;
  int _secondsLeft = secondsPerQuestion;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final rnd = widget.random ?? Random();
    final pool = [...widget.category.questions]..shuffle(rnd);
    _round = pool.take(questionsPerRound).map((q) {
      final opts = [q.answer, ...q.wrong]..shuffle(rnd);
      return RoundQuestion(q, opts);
    }).toList();
    _index = 0;
    _startQuestion();
  }

  void _startQuestion() {
    _answered = false;
    _secondsLeft = secondsPerQuestion;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _answer(null);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _answer(String? option) {
    if (_answered) return;
    _timer?.cancel();
    final rq = _round[_index];
    setState(() {
      rq.picked = option;
      _answered = true;
      if (option == null) _secondsLeft = 0;
    });
    rq.correct ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
  }

  Future<void> _next() async {
    if (_index < _round.length - 1) {
      setState(() {
        _index++;
        _startQuestion();
      });
      return;
    }
    final score = _round.where((r) => r.correct).length;
    final newBest = await Scores.record(widget.category.name, score);
    if (!mounted) return;
    final again = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => ResultScreen(
          category: widget.category,
          round: _round,
          score: score,
          newBest: newBest),
    ));
    if (!mounted) return;
    if (again == true) {
      setState(_newRound);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rq = _round[_index];
    final score = _round.take(_index + (_answered ? 1 : 0)).where((r) => r.correct).length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(widget.category.name),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('Score $score',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, color: _violet)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Text('Question ${_index + 1}/${_round.length}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: Colors.black54)),
                const Spacer(),
                Icon(Icons.timer_outlined,
                    size: 18,
                    color: _secondsLeft <= 5 ? Colors.red : Colors.black54),
                const SizedBox(width: 4),
                Text('${_secondsLeft}s',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color:
                            _secondsLeft <= 5 ? Colors.red : Colors.black87)),
              ]),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: (_index + (_answered ? 1 : 0)) / _round.length,
                  minHeight: 8,
                  color: _violet,
                  backgroundColor: _violet.withValues(alpha: 0.12),
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (c, a) => SlideTransition(
                    position: Tween(
                            begin: const Offset(0.15, 0), end: Offset.zero)
                        .animate(a),
                    child: FadeTransition(opacity: a, child: c),
                  ),
                  child: ListView(
                    key: ValueKey(_index),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                                color: _violet.withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 8)),
                          ],
                        ),
                        child: Text(rq.q.text,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: _deep,
                                height: 1.3)),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(rq.options.length, (i) {
                        final o = rq.options[i];
                        return _OptionTile(
                          letter: String.fromCharCode(65 + i),
                          text: o,
                          state: !_answered
                              ? OptionState.idle
                              : o == rq.q.answer
                                  ? OptionState.correct
                                  : o == rq.picked
                                      ? OptionState.wrong
                                      : OptionState.dimmed,
                          onTap: () => _answer(o),
                        );
                      }),
                      if (_answered && rq.picked == null)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text("Time's up!",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.w700)),
                        ),
                    ],
                  ),
                ),
              ),
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: _answered ? 1 : 0,
                child: FilledButton(
                  onPressed: _answered ? _next : null,
                  style: FilledButton.styleFrom(
                      backgroundColor: _violet,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))),
                  child: Text(_index == _round.length - 1
                      ? 'See results'
                      : 'Next question'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile(
      {required this.letter,
      required this.text,
      required this.state,
      required this.onTap});
  final String letter, text;
  final OptionState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (state) {
      OptionState.idle => (Colors.white, _deep, _violet.withValues(alpha: 0.15)),
      OptionState.correct => (
          const Color(0xFFDCFCE7),
          const Color(0xFF166534),
          const Color(0xFF22C55E)
        ),
      OptionState.wrong => (
          const Color(0xFFFEE2E2),
          const Color(0xFF991B1B),
          const Color(0xFFEF4444)
        ),
      OptionState.dimmed => (
          Colors.white.withValues(alpha: 0.6),
          Colors.black38,
          Colors.transparent
        ),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: state == OptionState.idle ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: border == Colors.transparent
                    ? Colors.black12
                    : border.withValues(alpha: 0.2),
                child: Text(letter,
                    style: TextStyle(color: fg, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(text,
                      style: TextStyle(
                          color: fg,
                          fontSize: 16,
                          fontWeight: FontWeight.w600))),
              if (state == OptionState.correct)
                const Icon(Icons.check_circle, color: Color(0xFF22C55E)),
              if (state == OptionState.wrong)
                const Icon(Icons.cancel, color: Color(0xFFEF4444)),
            ]),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Results

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.category,
    required this.round,
    required this.score,
    required this.newBest,
  });
  final QuizCategory category;
  final List<RoundQuestion> round;
  final int score;
  final bool newBest;

  @override
  Widget build(BuildContext context) {
    final pct = score / round.length;
    final (title, emoji) = pct == 1
        ? ('Perfect score!', '🏆')
        : pct >= 0.7
            ? ('Great job!', '🎉')
            : pct >= 0.4
                ? ('Not bad!', '👍')
                : ('Keep practising', '💪');
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (_, v, child) => Transform.scale(scale: v, child: child),
              child: Text(emoji,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 72)),
            ),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 28, fontWeight: FontWeight.w900, color: _deep)),
            const SizedBox(height: 6),
            Text('You scored',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600)),
            Text('$score / ${round.length}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 48, fontWeight: FontWeight.w900, color: _violet)),
            if (newBest)
              const Center(
                child: Chip(
                  avatar: Icon(Icons.star_rounded, color: Colors.amber),
                  label: Text('New personal best!'),
                ),
              ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context, false),
                  icon: const Icon(Icons.home_rounded),
                  label: const Text('Home'),
                  style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop(context, true),
                  icon: const Icon(Icons.replay_rounded),
                  label: const Text('Play again'),
                  style: FilledButton.styleFrom(
                      backgroundColor: _violet,
                      padding: const EdgeInsets.symmetric(vertical: 14)),
                ),
              ),
            ]),
            const SizedBox(height: 24),
            const Text('Review answers',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ...round.map((r) => Card(
                  elevation: 0,
                  color: Colors.white,
                  child: ListTile(
                    leading: Icon(
                        r.correct ? Icons.check_circle : Icons.cancel,
                        color: r.correct ? Colors.green : Colors.red),
                    title: Text(r.q.text),
                    subtitle: Text(r.correct
                        ? r.q.answer
                        : 'Your answer: ${r.picked ?? 'no answer'}\nCorrect: ${r.q.answer}'),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
