import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../game/challenge.dart';
import '../game/models.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';

class ChallengesScreen extends StatelessWidget {
  final void Function(ChallengeType) onPlay;
  const ChallengesScreen({super.key, required this.onPlay});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'The challenge lab',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('PRACTICE / FIND YOUR RHYTHM'),
        const SizedBox(height: 12),
        const Text(
          'Train one skill at a time. Practice runs do not change your records.',
        ),
        const SizedBox(height: 24),
        for (final type in ChallengeType.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    '${(type.index + 1).toString().padLeft(2, '0')} / ${type.domain.toUpperCase()}',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    type.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(type.description),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onPlay(type);
                    },
                    child: const Text('PRACTICE'),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class TutorialScreen extends StatefulWidget {
  final StorageService storage;
  const TutorialScreen({super.key, required this.storage});
  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int step = 0;
  static const titles = [
    'One rule. One quick move.',
    'Remember. Then respond.',
    'Three hearts. Keep the streak.',
  ];
  static const bodies = [
    'Tap the correct tile or swipe across the arrow. Read every instruction: RULE REVERSED means swipe the opposite way. Hold the reaction pad while waiting, then release when it says TAP NOW—or simply tap it then.',
    'Memorize the symbols while they are visible. The response timer starts after they disappear. In Stroop, choose the WORD or the INK color according to the instruction.',
    'A wrong answer or timeout costs one heart. Correct answers build your combo; fast answers earn bonus points. The timer shrinks as you progress. Pause any time with the pause button.',
  ];
  Future<void> finish() async {
    widget.storage.tutorialComplete = true;
    await widget.storage.save();
    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PageShell(
    title: 'How to play',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Eyebrow('QUICK START / ${step + 1} OF 3'),
            TextButton(onPressed: finish, child: const Text('Skip')),
          ],
        ),
        const SizedBox(height: 36),
        Center(
          child: Icon(
            [
              Icons.touch_app_outlined,
              Icons.psychology_outlined,
              Icons.favorite_outline,
            ][step],
            size: 100,
            color: cyan,
          ),
        ),
        const SizedBox(height: 38),
        Text(titles[step], style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        Text(bodies[step], style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: 30),
        Row(
          children: List.generate(
            3,
            (i) => Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.only(right: 8),
                color: i <= step ? cyan : panel,
              ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              if (step < 2) {
                setState(() => step++);
              } else {
                finish();
              }
            },
            child: Text(step == 2 ? 'READY TO RUSH' : 'NEXT'),
          ),
        ),
      ],
    ),
  );
}

class StatsScreen extends StatelessWidget {
  final StorageService storage;
  const StatsScreen({super.key, required this.storage});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Your neural record',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Eyebrow('ON THIS DEVICE'),
        const SizedBox(height: 16),
        SurfaceCard(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Metric('BEST SCORE', scoreLabel(storage.bestScore)),
                  ),
                  Expanded(
                    child: Metric('RUNS PLAYED', '${storage.totalGames}'),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Metric('LONGEST COMBO', '${storage.highCombo}'),
                  ),
                  Expanded(
                    child: Metric(
                      'BEST REACTION',
                      storage.bestReaction == null
                          ? '—'
                          : '${storage.bestReaction!.toStringAsFixed(3)}s',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Eyebrow('CHALLENGE ACCURACY'),
        const SizedBox(height: 14),
        for (final type in ChallengeType.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(type.title)),
                    Text(
                      storage.categories[type]?.attempts == null ||
                              storage.categories[type]!.attempts == 0
                          ? '—'
                          : '${(storage.categories[type]!.accuracy * 100).round()}%',
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: storage.categories[type]?.accuracy ?? 0,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(4),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${storage.categories[type]?.attempts ?? 0} attempts',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 20),
        const Eyebrow('LOCAL TOP 10'),
        const SizedBox(height: 12),
        if (storage.leaderboard.isEmpty)
          const Text('Your first completed run starts the leaderboard.'),
        for (var i = 0; i < storage.leaderboard.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Text(
              '${i + 1}'.padLeft(2, '0'),
              style: const TextStyle(color: violet),
            ),
            title: Text(PlayerRank.forScore(storage.leaderboard[i]).name),
            trailing: Text(scoreLabel(storage.leaderboard[i])),
          ),
        const SizedBox(height: 20),
        const Text(
          'These are gameplay statistics, not clinical or scientifically validated measures of cognitive ability.',
        ),
      ],
    ),
  );
}

class SettingsScreen extends StatefulWidget {
  final StorageService storage;
  final AudioService audio;
  const SettingsScreen({super.key, required this.storage, required this.audio});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void update(VoidCallback change) {
    setState(change);
    unawaited(widget.storage.save());
    unawaited(widget.audio.sync());
  }

  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Settings',
    child: Column(
      children: [
        SwitchListTile(
          title: const Text('Music'),
          subtitle: const Text('Original ambient pulse'),
          value: widget.storage.music,
          onChanged: (v) => update(() => widget.storage.music = v),
        ),
        SwitchListTile(
          title: const Text('Sound effects'),
          value: widget.storage.sound,
          onChanged: (v) => update(() => widget.storage.sound = v),
        ),
        SwitchListTile(
          title: const Text('Vibration'),
          value: widget.storage.vibration,
          onChanged: (v) => update(() => widget.storage.vibration = v),
        ),
        SwitchListTile(
          title: const Text('Reduced motion'),
          subtitle: const Text(
            'Disable shake, moving targets and background motion',
          ),
          value: widget.storage.reducedMotion,
          onChanged: (v) => update(() => widget.storage.reducedMotion = v),
        ),
        const Divider(height: 36),
        ListTile(
          title: const Text('Privacy policy'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()),
          ),
        ),
        ListTile(
          title: const Text('About'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const AboutScreen()),
          ),
        ),
        const SizedBox(height: 30),
        OutlinedButton(
          onPressed: () async {
            final reset = await showDialog<bool>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('Reset your records?'),
                content: const Text(
                  'This permanently clears scores, run history and challenge statistics on this device. Your settings remain.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(c, false),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(c, true),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            );
            if (reset == true) {
              await widget.storage.resetStatistics();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Statistics reset')),
                );
              }
            }
          },
          child: const Text('RESET STATISTICS', style: TextStyle(color: pink)),
        ),
      ],
    ),
  );
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) => const PageShell(
    title: 'Privacy policy',
    child: Text(
      'NEURO RUSH · VERSION 1.0\n\nNeuro Rush works offline and requires no account. The app stores gameplay statistics, records, tutorial completion and settings locally on your device.\n\nThere are no ads, analytics SDKs or developer-operated servers in this version. The app does not request internet, location, contacts, camera, microphone or health permissions.\n\nSharing is optional. When you tap Share Score, a score-card image and message are handed to an app you choose through the Android share sheet. That app handles the shared data under its own policy. Temporary share cards are kept in the app cache.\n\nAndroid backup is disabled for this app. Use Reset Statistics to delete game records. Clear app storage or uninstall to remove all local data.\n\nGameplay percentages are entertainment statistics and are not medical assessments.\n\nPrivacy questions can be sent through the developer contact shown on the Google Play listing.',
    ),
  );
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'About Neuro Rush',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.bolt_rounded, size: 70, color: cyan),
        const SizedBox(height: 20),
        Text(
          'Think Before Time Dies.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        const Text(
          'Eight short challenges. Five intensity stages. A fresh sequence every run.\n\nMade for quick offline play, with original procedural sound and neural visuals. No ads. No account.\n\nVersion 1.0.0 (1)\nPharmD Vault',
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: () => showLicensePage(
            context: context,
            applicationName: 'Neuro Rush',
            applicationVersion: '1.0.0',
          ),
          child: const Text('Open-source licenses'),
        ),
      ],
    ),
  );
}


