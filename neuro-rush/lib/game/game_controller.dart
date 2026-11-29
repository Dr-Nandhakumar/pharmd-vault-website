import 'dart:math';
import 'package:flutter/foundation.dart';
import 'challenge.dart';
import 'models.dart';

enum RunPhase { preview, answer, feedback, levelUp, fakeOver, save, ended }

/// Time is supplied by the view's monotonic ticker; this class owns no timers.
class GameController extends ChangeNotifier {
  final ChallengeManager challenges;
  final DifficultyManager difficulty = DifficultyManager();
  final ScoreManager scoring = ScoreManager();
  final ChallengeType? practice;
  final Random random;
  final bool surpriseEnabled;
  late GeneratedChallenge challenge;
  RunPhase phase = RunPhase.answer;
  bool paused = false, lastCorrect = false, _surpriseUsed = false;
  int hearts = 3, level = 1, lastPoints = 0, revision = 0;
  double phaseElapsed = 0, survival = 0;
  double? bestReaction;
  String feedback = '';
  final Map<ChallengeType, CategoryStats> categories = {};
  GameController({
    ChallengeManager? challenges,
    Random? random,
    this.practice,
    this.surpriseEnabled = true,
  }) : challenges = challenges ?? ChallengeManager(),
       random = random ?? Random() {
    _next();
  }
  int get attempts => categories.values.fold(0, (s, v) => s + v.attempts);
  double get accuracy => attempts == 0
      ? 1
      : categories.values.fold(0, (s, v) => s + v.correct) / attempts;
  double get phaseLimit => switch (phase) {
    RunPhase.preview => challenge.previewSeconds,
    RunPhase.answer => challenge.responseSeconds,
    RunPhase.feedback => .68,
    RunPhase.levelUp => 1.15,
    RunPhase.fakeOver => 1.05,
    RunPhase.save => 1.6,
    RunPhase.ended => 1,
  };
  double get remaining => (1 - phaseElapsed / phaseLimit).clamp(0.0, 1.0);
  void _next() {
    challenge = challenges.next(level, practice: practice);
    phase = challenge.previewSeconds > 0 ? RunPhase.preview : RunPhase.answer;
    phaseElapsed = 0;
    revision++;
  }

  void advance(double seconds) {
    if (paused || phase == RunPhase.ended || seconds <= 0) {
      return;
    }
    // A stalled frame cannot skip a visible response window or consume multiple hearts.
    final dt = min(seconds, .1);
    survival += dt;
    phaseElapsed += dt;
    if (phaseElapsed >= phaseLimit) {
      switch (phase) {
        case RunPhase.preview:
          phase = RunPhase.answer;
          phaseElapsed = 0;
          revision++;
        case RunPhase.answer:
          _resolve(false, 'TIME OUT');
        case RunPhase.feedback:
          if (hearts <= 0) {
            if (surpriseEnabled &&
                practice == null &&
                !_surpriseUsed &&
                attempts >= 10 &&
                random.nextDouble() < .07) {
              _surpriseUsed = true;
              phase = RunPhase.fakeOver;
              phaseElapsed = 0;
              revision++;
            } else {
              phase = RunPhase.ended;
              revision++;
            }
          } else {
            final nextLevel = difficulty.level(
              score: scoring.score,
              combo: scoring.combo,
              survival: survival,
              accuracy: accuracy,
            );
            if (nextLevel > level) {
              level = nextLevel;
              phase = RunPhase.levelUp;
              phaseElapsed = 0;
              revision++;
            } else {
              _next();
            }
          }
        case RunPhase.levelUp:
          _next();
        case RunPhase.fakeOver:
          phase = RunPhase.save;
          phaseElapsed = 0;
          revision++;
        case RunPhase.save:
          phase = RunPhase.ended;
          revision++;
        case RunPhase.ended:
          break;
      }
    }
    notifyListeners();
  }

  void answer(String input) {
    if (paused) {
      return;
    }
    if (phase == RunPhase.save) {
      hearts = 1;
      lastCorrect = true;
      lastPoints = 0;
      feedback = 'NEURO SAVE!\n+1 LIFE';
      phase = RunPhase.feedback;
      phaseElapsed = 0;
      revision++;
      notifyListeners();
      return;
    }
    if (phase == RunPhase.preview && challenge.type == ChallengeType.reaction) {
      _resolve(false, 'TOO EARLY');
      notifyListeners();
      return;
    }
    if (phase != RunPhase.answer) {
      return;
    }
    final correct = challenge.accepts(input);
    _resolve(correct, correct ? 'NEURAL SYNC' : 'MISFIRE');
    notifyListeners();
  }

  void _resolve(bool correct, String message) {
    final elapsed = phaseElapsed;
    final stats = categories.putIfAbsent(challenge.type, CategoryStats.new);
    stats.attempts++;
    stats.totalSeconds += elapsed;
    lastCorrect = correct;
    feedback = message;
    lastPoints = 0;
    if (correct) {
      stats.correct++;
      lastPoints = scoring.correct(
        level: level,
        elapsed: elapsed,
        limit: challenge.responseSeconds,
      );
      if (challenge.type == ChallengeType.reaction) {
        bestReaction = bestReaction == null
            ? elapsed
            : min(bestReaction!, elapsed);
        feedback = '${elapsed.toStringAsFixed(3)} SEC';
      }
    } else {
      hearts = max(0, hearts - 1);
      scoring.wrong();
    }
    phase = RunPhase.feedback;
    phaseElapsed = 0;
    revision++;
  }

  void pause() {
    if (phase != RunPhase.ended) {
      paused = true;
      notifyListeners();
    }
  }

  void resume() {
    paused = false;
    notifyListeners();
  }

  RunResult get result => RunResult(
    score: scoring.score,
    longestCombo: scoring.longestCombo,
    survival: survival,
    categories: categories,
    bestReaction: bestReaction,
    practice: practice != null,
  );
}
