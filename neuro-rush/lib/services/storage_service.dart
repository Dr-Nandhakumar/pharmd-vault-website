import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../game/challenge.dart';
import '../game/models.dart';

class StorageService extends ChangeNotifier {
  final SharedPreferences preferences;
  int bestScore = 0, totalGames = 0, highCombo = 0;
  double? bestReaction;
  bool tutorialComplete = false,
      music = true,
      sound = true,
      vibration = true,
      reducedMotion = false;
  String? error;
  final Map<ChallengeType, CategoryStats> categories = {};
  final List<int> leaderboard = [];
  Future<void> _pending = Future.value();
  StorageService(this.preferences) {
    _load();
  }
  void _load() {
    try {
      final raw = preferences.getString('neuro.v1');
      if (raw == null) {
        return;
      }
      final j = jsonDecode(raw) as Map<String, dynamic>;
      bestScore = (j['bestScore'] as num?)?.toInt() ?? 0;
      totalGames = (j['totalGames'] as num?)?.toInt() ?? 0;
      highCombo = (j['highCombo'] as num?)?.toInt() ?? 0;
      bestReaction = (j['bestReaction'] as num?)?.toDouble();
      tutorialComplete = j['tutorial'] == true;
      music = j['music'] != false;
      sound = j['sound'] != false;
      vibration = j['vibration'] != false;
      reducedMotion = j['reducedMotion'] == true;
      final stats = j['categories'] as Map<String, dynamic>? ?? {};
      for (final type in ChallengeType.values) {
        if (stats[type.name] is Map) {
          categories[type] = CategoryStats.fromJson(
            Map<String, dynamic>.from(stats[type.name] as Map),
          );
        }
      }
      leaderboard.addAll(
        (j['leaderboard'] as List? ?? []).whereType<num>().map(
          (e) => e.toInt(),
        ),
      );
    } catch (_) {
      error = 'Saved data could not be read. New progress can still be saved.';
    }
  }

  Future<void> save() {
    final data = jsonEncode({
      'bestScore': bestScore,
      'totalGames': totalGames,
      'highCombo': highCombo,
      'bestReaction': bestReaction,
      'tutorial': tutorialComplete,
      'music': music,
      'sound': sound,
      'vibration': vibration,
      'reducedMotion': reducedMotion,
      'leaderboard': leaderboard,
      'categories': categories.map((k, v) => MapEntry(k.name, v.toJson())),
    });
    _pending = _pending.then((_) async {
      try {
        if (!await preferences.setString('neuro.v1', data)) {
          throw StateError('Write failed');
        }
        error = null;
      } catch (_) {
        error = 'Progress could not be saved. Check available device storage.';
      }
      notifyListeners();
    });
    return _pending;
  }

  Future<void> record(RunResult result) async {
    if (result.practice) {
      return;
    }
    totalGames++;
    bestScore = max(bestScore, result.score);
    highCombo = max(highCombo, result.longestCombo);
    if (result.bestReaction != null) {
      bestReaction = bestReaction == null
          ? result.bestReaction
          : min(bestReaction!, result.bestReaction!);
    }
    for (final entry in result.categories.entries) {
      final s = categories.putIfAbsent(entry.key, CategoryStats.new);
      s.attempts += entry.value.attempts;
      s.correct += entry.value.correct;
      s.totalSeconds += entry.value.totalSeconds;
    }
    leaderboard.add(result.score);
    leaderboard.sort((a, b) => b.compareTo(a));
    if (leaderboard.length > 10) {
      leaderboard.removeRange(10, leaderboard.length);
    }
    await save();
  }

  Future<void> resetStatistics() async {
    bestScore = totalGames = highCombo = 0;
    bestReaction = null;
    categories.clear();
    leaderboard.clear();
    await save();
  }
}
