import 'dart:math';
import 'challenge.dart';

const levelNames = ['CALM', 'FOCUS', 'RUSH', 'OVERDRIVE', 'NEURO STORM'];

class DifficultyManager {
  int level({
    required int score,
    required int combo,
    required double survival,
    required double accuracy,
  }) {
    final progress = score / 1500 + survival / 65 + combo / 18;
    final adjusted = progress * (.65 + accuracy.clamp(0, 1) * .35);
    return (1 + adjusted.floor()).clamp(1, 5);
  }
}

class ScoreManager {
  int score = 0, combo = 0, longestCombo = 0;
  int correct({
    required int level,
    required double elapsed,
    required double limit,
  }) {
    combo++;
    longestCombo = max(longestCombo, combo);
    final speed = (1 - elapsed / limit).clamp(0.0, 1.0);
    final points =
        ((100 + speed * 60 + min(combo, 25) * 8) * (1 + (level - 1) * .3))
            .round();
    score += points;
    return points;
  }

  void wrong() {
    combo = 0;
  }
}

class PlayerRank {
  final String name;
  final int threshold;
  const PlayerRank(this.name, this.threshold);
  static const all = [
    PlayerRank('ROOKIE', 0),
    PlayerRank('SHARP', 1500),
    PlayerRank('QUICK MIND', 4000),
    PlayerRank('ELITE', 8000),
    PlayerRank('MASTERMIND', 15000),
    PlayerRank('NEURAL MASTER', 25000),
  ];
  static PlayerRank forScore(int score) =>
      all.lastWhere((r) => score >= r.threshold, orElse: () => all.first);
  static PlayerRank? next(int score) {
    for (final r in all) {
      if (score < r.threshold) {
        return r;
      }
    }
    return null;
  }
}

class CategoryStats {
  int attempts, correct;
  double totalSeconds;
  CategoryStats({this.attempts = 0, this.correct = 0, this.totalSeconds = 0});
  double get accuracy => attempts == 0 ? 0 : correct / attempts;
  Map<String, dynamic> toJson() => {
    'attempts': attempts,
    'correct': correct,
    'seconds': totalSeconds,
  };
  factory CategoryStats.fromJson(Map<String, dynamic> j) => CategoryStats(
    attempts: (j['attempts'] as num?)?.toInt() ?? 0,
    correct: (j['correct'] as num?)?.toInt() ?? 0,
    totalSeconds: (j['seconds'] as num?)?.toDouble() ?? 0,
  );
}

class RunResult {
  final int score, longestCombo;
  final double survival;
  final double? bestReaction;
  final Map<ChallengeType, CategoryStats> categories;
  final bool practice;
  RunResult({
    required this.score,
    required this.longestCombo,
    required this.survival,
    required this.categories,
    required this.bestReaction,
    this.practice = false,
  });
  int get attempts => categories.values.fold(0, (s, v) => s + v.attempts);
  int get correct => categories.values.fold(0, (s, v) => s + v.correct);
  double get accuracy => attempts == 0 ? 0 : correct / attempts;
  double? domainAccuracy(String domain) {
    final stats = categories.entries
        .where((e) => e.key.domain == domain)
        .map((e) => e.value);
    final n = stats.fold(0, (s, v) => s + v.attempts);
    return n == 0 ? null : stats.fold(0, (s, v) => s + v.correct) / n;
  }
}

String durationLabel(double seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds.toInt() % 60).toString().padLeft(2, '0')}';
String scoreLabel(int score) => score.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
  (m) => '${m[1]},',
);
