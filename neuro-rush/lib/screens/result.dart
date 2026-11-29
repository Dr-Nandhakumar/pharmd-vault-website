import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../game/challenge.dart';
import '../game/models.dart';
import '../services/audio_service.dart';
import '../services/share_service.dart';
import '../services/storage_service.dart';
import 'gameplay.dart';

class ResultScreen extends StatefulWidget {
  final RunResult result;
  final int previousBest;
  final StorageService storage;
  final AudioService audio;
  final ChallengeType? practice;
  const ResultScreen({
    super.key,
    required this.result,
    required this.previousBest,
    required this.storage,
    required this.audio,
    this.practice,
  });
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool sharing = false;
  Future<void> share() async {
    setState(() => sharing = true);
    try {
      await ShareService.share(widget.result);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to open sharing. Please try again.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => sharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result,
        rank = PlayerRank.forScore(r.score),
        next = PlayerRank.next(r.score);
    return PageShell(
      title: r.practice ? 'Practice complete' : 'Run complete',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: Eyebrow('GAME OVER', color: pink)),
          const SizedBox(height: 22),
          const Center(
            child: Text(
              'NEURO SCORE',
              style: TextStyle(fontSize: 12, letterSpacing: 3),
            ),
          ),
          Center(
            child: FittedBox(
              child: Text(
                scoreLabel(r.score),
                style: const TextStyle(
                  fontSize: 76,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -3,
                ),
              ),
            ),
          ),
          Center(
            child: Text(
              rank.name,
              style: const TextStyle(
                color: violet,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              r.practice
                  ? 'PRACTICE / RECORDS UNCHANGED'
                  : r.score > widget.previousBest
                  ? 'NEW PERSONAL BEST  +${scoreLabel(r.score - widget.previousBest)}'
                  : '${scoreLabel(widget.previousBest - r.score)} TO YOUR PERSONAL BEST',
              textAlign: TextAlign.center,
              style: const TextStyle(color: cyan, fontSize: 11),
            ),
          ),
          const SizedBox(height: 24),
          if (next != null) ...[
            LinearProgressIndicator(
              value:
                  ((r.score - rank.threshold) /
                          (next.threshold - rank.threshold))
                      .clamp(0, 1),
              minHeight: 5,
              borderRadius: BorderRadius.circular(4),
              color: violet,
            ),
            const SizedBox(height: 8),
            Text(
              '${scoreLabel(next.threshold - r.score)} points to ${next.name}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
          ],
          SurfaceCard(
            child: Column(
              children: [
                for (final domain in ['Reaction', 'Memory', 'Focus', 'Logic'])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Expanded(child: Text(domain)),
                        Text(
                          r.domainAccuracy(domain) == null
                              ? '—'
                              : '${(r.domainAccuracy(domain)! * 100).round()}%',
                          style: const TextStyle(
                            color: cyan,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Metric(
                        'ACCURACY',
                        '${(r.accuracy * 100).round()}%',
                      ),
                    ),
                    Expanded(
                      child: Metric('LONGEST COMBO', '${r.longestCombo}'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Metric('SURVIVAL TIME', durationLabel(r.survival)),
                    ),
                    Expanded(
                      child: Metric(
                        'BEST REACTION',
                        r.bestReaction == null
                            ? '—'
                            : '${r.bestReaction!.toStringAsFixed(3)}s',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Gameplay accuracy by category. Unplayed categories show —. Not a clinical assessment.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11),
          ),
          if (widget.storage.error != null)
            Text(widget.storage.error!, style: const TextStyle(color: pink)),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => GameplayScreen(
                  storage: widget.storage,
                  audio: widget.audio,
                  practice: widget.practice,
                ),
              ),
            ),
            child: const Text('PLAY AGAIN'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: sharing ? null : share,
            icon: const Icon(Icons.ios_share_rounded, size: 18),
            label: Text(sharing ? 'CREATING CARD…' : 'SHARE SCORE'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('HOME'),
          ),
        ],
      ),
    );
  }
}
