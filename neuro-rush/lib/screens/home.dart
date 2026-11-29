import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../game/challenge.dart';
import '../game/models.dart';
import '../services/storage_service.dart';
import '../services/audio_service.dart';
import 'gameplay.dart';
import 'pages.dart';

class HomeScreen extends StatefulWidget {
  final StorageService storage;
  final AudioService audio;
  const HomeScreen({super.key, required this.storage, required this.audio});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!widget.storage.tutorialComplete) {
        _open(TutorialScreen(storage: widget.storage));
      }
      unawaited(widget.audio.sync());
    });
  }

  Future<void> _open(Widget page) async {
    unawaited(widget.audio.play('tap'));
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    if (mounted) {
      setState(() {});
    }
  }

  void _play([ChallengeType? practice]) => _open(
    GameplayScreen(
      storage: widget.storage,
      audio: widget.audio,
      practice: practice,
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeuroBackdrop(
      reducedMotion: widget.storage.reducedMotion,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
              children: [
                const Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 10,
                  children: [
                    Eyebrow('NR / NEURAL ARCADE'),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.circle, size: 6, color: cyan),
                        SizedBox(width: 7),
                        Eyebrow('OFFLINE READY', color: Color(0xFF97A8C1)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Center(
                  child: Container(
                    width: 94,
                    height: 94,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: cyan.withValues(alpha: .4)),
                      gradient: const LinearGradient(
                        colors: [Color(0xFF153A4C), Color(0xFF292047)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: cyan.withValues(alpha: .12),
                          blurRadius: 40,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.bolt_rounded,
                      size: 66,
                      color: cyan,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Center(
                  child: Text(
                    'NEURO',
                    style: TextStyle(
                      fontSize: 58,
                      height: .98,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 5,
                    ),
                  ),
                ),
                const Center(
                  child: Text(
                    'RUSH',
                    style: TextStyle(
                      fontSize: 72,
                      height: 1.04,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 10,
                      color: cyan,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Eyebrow(
                    'THINK BEFORE TIME DIES',
                    color: Color(0xFFB6C2D7),
                  ),
                ),
                const SizedBox(height: 30),
                SurfaceCard(
                  child: Row(
                    children: [
                      Expanded(
                        child: Metric(
                          'PERSONAL BEST',
                          scoreLabel(widget.storage.bestScore),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 42,
                        color: const Color(0xFF34425B),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.workspace_premium_outlined,
                              color: violet,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              PlayerRank.forScore(
                                widget.storage.bestScore,
                              ).name,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _play,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('PLAY'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _open(ChallengesScreen(onPlay: _play)),
                        icon: const Icon(Icons.grid_view_rounded, size: 18),
                        label: const Text('CHALLENGES'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            _open(StatsScreen(storage: widget.storage)),
                        icon: const Icon(Icons.bar_chart_rounded, size: 18),
                        label: const Text('STATS'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    TextButton(
                      onPressed: () =>
                          _open(TutorialScreen(storage: widget.storage)),
                      child: const Text('How to play'),
                    ),
                    TextButton(
                      onPressed: () => _open(
                        SettingsScreen(
                          storage: widget.storage,
                          audio: widget.audio,
                        ),
                      ),
                      child: const Text('Settings'),
                    ),
                    TextButton(
                      onPressed: () => _open(const AboutScreen()),
                      child: const Text('About'),
                    ),
                  ],
                ),
                const Center(
                  child: Text(
                    '8 CHALLENGES  /  3 HEARTS  /  ONE SHARP MIND',
                    style: TextStyle(
                      fontSize: 9,
                      letterSpacing: 1.2,
                      color: Color(0xFF8191AC),
                    ),
                  ),
                ),
                if (widget.storage.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      widget.storage.error!,
                      style: const TextStyle(color: pink),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

