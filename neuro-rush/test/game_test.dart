import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:neuro_rush/game/challenge.dart';
import 'package:neuro_rush/game/game_controller.dart';
import 'package:neuro_rush/game/models.dart';
import 'package:neuro_rush/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void advance(GameController g, double seconds) {
  for (var i = 0; i < (seconds * 100).ceil(); i++) {
    g.advance(.01);
  }
}

void ready(GameController g) {
  if (g.phase == RunPhase.preview) {
    advance(g, g.phaseLimit + .01);
  }
}

class ZeroRandom implements Random {
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
  @override
  int nextInt(int max) => 0;
}

void main() {
  test(
    'speed, combo and difficulty reward skill; mistakes reset only current combo',
    () {
      final s = ScoreManager();
      expect(s.correct(level: 1, elapsed: 0, limit: 3), 168);
      expect(s.correct(level: 1, elapsed: 3, limit: 3), 116);
      expect(s.longestCombo, 2);
      s.wrong();
      expect(s.combo, 0);
      expect(s.longestCombo, 2);
      expect(s.score, 284);
      expect(ScoreManager().correct(level: 5, elapsed: 0, limit: 1), 370);
    },
  );
  test('rank boundaries are inclusive', () {
    expect(PlayerRank.forScore(1499).name, 'ROOKIE');
    expect(PlayerRank.forScore(1500).name, 'SHARP');
    expect(PlayerRank.forScore(25000).name, 'NEURAL MASTER');
    expect(PlayerRank.next(25000), isNull);
  });
  test(
    'difficulty uses score, combo, survival and performance and caps at five',
    () {
      final d = DifficultyManager();
      expect(d.level(score: 0, combo: 0, survival: 0, accuracy: 1), 1);
      expect(d.level(score: 10000, combo: 25, survival: 120, accuracy: 1), 5);
      expect(d.level(score: 1500, combo: 0, survival: 0, accuracy: 1), 2);
      expect(d.level(score: 1500, combo: 0, survival: 0, accuracy: 0), 1);
      expect(d.level(score: 0, combo: 18, survival: 0, accuracy: 1), 2);
      expect(d.level(score: 0, combo: 0, survival: 65, accuracy: 1), 2);
    },
  );
  test(
    'shuffle bag covers every category and prevents adjacent duplicates',
    () {
      final m = ChallengeManager(random: Random(42));
      ChallengeType? last;
      for (var bag = 0; bag < 100; bag++) {
        final seen = <ChallengeType>{};
        for (var i = 0; i < 8; i++) {
          final c = m.next(3);
          expect(c.type, isNot(last));
          seen.add(c.type);
          last = c.type;
        }
        expect(seen.length, 8);
      }
    },
  );
  test(
    'all generators have valid answers, unique choices and fair response windows',
    () {
      final m = ChallengeManager(random: Random(123));
      for (var level = 1; level <= 5; level++) {
        for (final type in ChallengeType.values) {
          for (var i = 0; i < 100; i++) {
            final c = m.next(level, practice: type);
            expect(c.responseSeconds, greaterThanOrEqualTo(1));
            expect(c.accepts(c.answer), isTrue);
            if (type == ChallengeType.odd) {
              final target = int.parse(c.answer);
              expect(
                c.choices
                    .where((v) => v.label == c.choices[target].label)
                    .length,
                1,
              );
            } else if (c.choices.isNotEmpty) {
              expect(c.choices.where((v) => v.label == c.answer).length, 1);
              expect(
                c.choices.map((v) => v.label).toSet().length,
                c.choices.length,
              );
            }
            if (type == ChallengeType.memory) {
              final position = int.parse(
                RegExp(r'\d+').firstMatch(c.instruction)![0]!,
              );
              expect(c.sequence[position - 1], c.answer);
            }
            if (type == ChallengeType.swipe) {
              final named = directions.indexWhere(
                (d) => c.instruction.endsWith(d),
              );
              expect(
                c.answer,
                directions[c.instruction.startsWith('RULE')
                    ? named ^ 1
                    : named],
              );
            }
          }
        }
      }
    },
  );
  test('three wrong answers end a run, feedback rejects double taps', () {
    final g = GameController(practice: ChallengeType.color);
    for (var h = 2; h >= 0; h--) {
      g.answer('invalid');
      g.answer('invalid');
      expect(g.hearts, h);
      advance(g, .7);
    }
    expect(g.phase, RunPhase.ended);
    expect(g.result.attempts, 3);
    g.dispose();
  });
  test('timeout loses one heart and stops during pause', () {
    final g = GameController(practice: ChallengeType.color);
    g.pause();
    advance(g, 10);
    expect(g.hearts, 3);
    expect(g.survival, 0);
    g.resume();
    advance(g, 3);
    expect(g.hearts, 2);
    expect(g.phase, RunPhase.feedback);
    g.dispose();
  });
  test('memory preview does not consume answer time and ignores selection', () {
    final g = GameController(practice: ChallengeType.memory);
    g.answer(g.challenge.answer);
    expect(g.scoring.score, 0);
    ready(g);
    expect(g.phase, RunPhase.answer);
    expect(g.phaseElapsed, lessThan(.05));
    g.answer(g.challenge.answer);
    expect(g.hearts, 3);
    expect(g.scoring.combo, 1);
    g.dispose();
  });
  test('reaction punishes early input and measures only time after cue', () {
    final g = GameController(practice: ChallengeType.reaction);
    g.answer('tap');
    expect(g.hearts, 2);
    expect(g.bestReaction, isNull);
    advance(g, .7);
    ready(g);
    advance(g, .25);
    g.answer('tap');
    expect(g.bestReaction, closeTo(.27, .03));
    g.dispose();
  });
  test(
    'surprise is gated, saves one heart, and cannot recur in the same run',
    () {
      final g = GameController(random: ZeroRandom());
      for (var i = 0; i < 10; i++) {
        ready(g);
        g.answer(g.challenge.answer);
        advance(g, .7);
        if (g.phase == RunPhase.levelUp) {
          advance(g, 1.2);
        }
      }
      for (var i = 0; i < 3; i++) {
        ready(g);
        g.answer('invalid');
        advance(g, .7);
      }
      expect(g.phase, RunPhase.fakeOver);
      advance(g, 1.1);
      expect(g.phase, RunPhase.save);
      g.answer('tap');
      expect(g.hearts, 1);
      advance(g, .7);
      ready(g);
      g.answer('invalid');
      advance(g, .7);
      expect(g.phase, RunPhase.ended);
      g.dispose();
    },
  );
  test(
    'storage persists records, settings and categories, practice excluded',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance(),
          s = StorageService(await SharedPreferences.getInstance());
      s.music = false;
      s.tutorialComplete = true;
      final r = RunResult(
        score: 1700,
        longestCombo: 8,
        survival: 30,
        bestReaction: .3,
        categories: {
          ChallengeType.color: CategoryStats(attempts: 10, correct: 8),
        },
      );
      await s.record(r);
      final loaded = StorageService(prefs);
      expect(loaded.bestScore, 1700);
      expect(loaded.music, false);
      expect(loaded.tutorialComplete, true);
      expect(loaded.categories[ChallengeType.color]!.accuracy, .8);
      expect(loaded.leaderboard, [1700]);
      await loaded.record(
        RunResult(
          score: 99999,
          longestCombo: 99,
          survival: 2,
          bestReaction: null,
          categories: {},
          practice: true,
        ),
      );
      expect(loaded.totalGames, 1);
      await loaded.resetStatistics();
      expect(loaded.bestScore, 0);
      expect(loaded.music, false);
    },
  );
  test('malformed saved data fails gracefully', () async {
    SharedPreferences.setMockInitialValues({'neuro.v1': '{bad'});
    final s = StorageService(await SharedPreferences.getInstance());
    expect(s.error, isNotNull);
    await s.save();
    expect(s.error, isNull);
  });
}
