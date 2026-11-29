import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../core/theme.dart';
import '../core/symbol_glyph.dart';
import '../game/challenge.dart';
import '../game/game_controller.dart';
import '../game/models.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import 'result.dart';

class GameplayScreen extends StatefulWidget {
  final StorageService storage;
  final AudioService audio;
  final ChallengeType? practice;
  const GameplayScreen({
    super.key,
    required this.storage,
    required this.audio,
    this.practice,
  });
  @override
  State<GameplayScreen> createState() => _GameplayScreenState();
}

class _GameplayScreenState extends State<GameplayScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late GameController game;
  late final Ticker ticker;
  late final HapticService haptic = HapticService(widget.storage);
  Duration? previous;
  int lastRevision = -1;
  bool navigating = false, countdownPlayed = false, holding = false;
  Offset? swipeStart;
  @override
  void initState() {
    super.initState();
    game = GameController(practice: widget.practice);
    game.addListener(_events);
    WidgetsBinding.instance.addObserver(this);
    ticker = createTicker((elapsed) {
      final delta = previous == null
          ? 0.0
          : (elapsed - previous!).inMicroseconds / 1000000;
      previous = elapsed;
      game.advance(delta);
      if (game.phase == RunPhase.answer &&
          game.remaining < .25 &&
          !countdownPlayed) {
        countdownPlayed = true;
        unawaited(widget.audio.play('countdown'));
      }
    })..start();
  }

  void _events() {
    if (lastRevision == game.revision) {
      return;
    }
    lastRevision = game.revision;
    if (game.phase == RunPhase.feedback) {
      final saved = game.feedback.startsWith('NEURO SAVE');
      unawaited(
        widget.audio.play(
          saved
              ? 'save'
              : game.lastCorrect
              ? (game.scoring.combo % 5 == 0 ? 'combo' : 'correct')
              : 'wrong',
        ),
      );
      game.lastCorrect ? haptic.correct() : haptic.wrong();
    } else if (game.phase == RunPhase.levelUp) {
      unawaited(widget.audio.play('level'));
      haptic.level();
    } else if (game.phase == RunPhase.ended && !navigating) {
      navigating = true;
      unawaited(widget.audio.play('game_over'));
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final result = game.result, previousBest = widget.storage.bestScore;
        await widget.storage.record(result);
        if (!mounted) {
          return;
        }
        await Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => ResultScreen(
              result: result,
              previousBest: previousBest,
              storage: widget.storage,
              audio: widget.audio,
              practice: widget.practice,
            ),
          ),
        );
      });
    } else if (game.phase == RunPhase.answer ||
        game.phase == RunPhase.preview) {
      countdownPlayed = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      holding = false;
      swipeStart = null;
      game.pause();
    }
    previous = null;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ticker.dispose();
    game.removeListener(_events);
    game.dispose();
    super.dispose();
  }

  void restart() {
    game.removeListener(_events);
    game.dispose();
    game = GameController(practice: widget.practice);
    game.addListener(_events);
    previous = null;
    lastRevision = -1;
    countdownPlayed = false;
    holding = false;
    swipeStart = null;
    setState(() {});
  }

  bool get reduced =>
      widget.storage.reducedMotion || MediaQuery.disableAnimationsOf(context);
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop) {
        game.pause();
      }
    },
    child: Scaffold(
      body: NeuroBackdrop(
        reducedMotion: reduced,
        child: SafeArea(
          child: AnimatedBuilder(
            animation: game,
            builder: (context, _) {
              final shake =
                  !reduced &&
                      game.phase == RunPhase.feedback &&
                      !game.lastCorrect
                  ? sin(game.phaseElapsed * 70) *
                        7 *
                        (1 - game.phaseElapsed / .68)
                  : 0.0;
              return Stack(
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Semantics(
                                    label: '${game.hearts} hearts remaining',
                                    child: Row(
                                      children: List.generate(
                                        3,
                                        (i) => Padding(
                                          padding: const EdgeInsets.only(
                                            right: 5,
                                          ),
                                          child: Icon(
                                            i < game.hearts
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 24,
                                            color: i < game.hearts
                                                ? pink
                                                : const Color(0xFF46516A),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Eyebrow(
                                      'NEURO SCORE',
                                      color: Color(0xFF94A7C3),
                                    ),
                                    Text(
                                      scoreLabel(game.scoring.score),
                                      style: const TextStyle(
                                        fontSize: 25,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  tooltip: 'Pause',
                                  onPressed: game.pause,
                                  icon: const Icon(Icons.pause_rounded),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Eyebrow(
                                  '0${game.level} / ${levelNames[game.level - 1]}',
                                ),
                                AnimatedScale(
                                  scale:
                                      game.phase == RunPhase.feedback &&
                                          game.lastCorrect &&
                                          !reduced
                                      ? 1.12
                                      : 1,
                                  duration: const Duration(milliseconds: 180),
                                  child: Eyebrow(
                                    'COMBO ×${game.scoring.combo}',
                                    color: violet,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            LinearProgressIndicator(
                              value:
                                  game.phase == RunPhase.answer ||
                                      game.phase == RunPhase.save
                                  ? game.remaining
                                  : 1,
                              minHeight: 7,
                              borderRadius: BorderRadius.circular(8),
                              color: game.remaining < .25 ? pink : cyan,
                              backgroundColor: panel,
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: Transform.translate(
                                offset: Offset(shake, 0),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 140),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    color: game.phase == RunPhase.feedback
                                        ? (game.lastCorrect ? cyan : pink)
                                              .withValues(alpha: .065)
                                        : Colors.transparent,
                                  ),
                                  child: LayoutBuilder(
                                    builder: (context, constraints) =>
                                        SingleChildScrollView(
                                          child: ConstrainedBox(
                                            constraints: BoxConstraints(
                                              minHeight: constraints.maxHeight,
                                            ),
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 16,
                                                  ),
                                              child: _content(),
                                            ),
                                          ),
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              widget.practice == null
                                  ? '${durationLabel(game.survival)}  /  TRUST THE INSTRUCTION'
                                  : 'PRACTICE  /  ${widget.practice!.title.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 10,
                                letterSpacing: 1.2,
                                color: Color(0xFF8092AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (game.paused)
                    Positioned.fill(
                      child: ColoredBox(
                        color: background.withValues(alpha: .97),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 350),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Center(child: Eyebrow('TAKE A BREATH')),
                                  const SizedBox(height: 16),
                                  const Center(
                                    child: Text(
                                      'PAUSED',
                                      style: TextStyle(
                                        fontSize: 42,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 30),
                                  FilledButton(
                                    onPressed: () {
                                      previous = null;
                                      game.resume();
                                    },
                                    child: const Text('RESUME'),
                                  ),
                                  const SizedBox(height: 12),
                                  OutlinedButton(
                                    onPressed: restart,
                                    child: const Text('RESTART'),
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: const Text('HOME'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
  Widget _message(
    String eyebrow,
    String title, {
    String? subtitle,
    Color color = cyan,
  }) => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Eyebrow(eyebrow, color: color),
      const SizedBox(height: 26),
      Icon(
        color == pink ? Icons.close_rounded : Icons.bolt_rounded,
        size: 68,
        color: color,
      ),
      const SizedBox(height: 20),
      Text(
        title,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 34,
          height: 1.1,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 20),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22),
        ),
      ],
    ],
  );
  Widget _content() {
    switch (game.phase) {
      case RunPhase.feedback:
        return _message(
          game.lastCorrect ? 'SIGNAL RECEIVED' : 'RESET YOUR FOCUS',
          game.feedback,
          subtitle: game.lastCorrect && game.lastPoints > 0
              ? '+${game.lastPoints}'
              : (game.lastCorrect ? null : '${game.hearts} HEARTS LEFT'),
          color: game.lastCorrect ? cyan : pink,
        );
      case RunPhase.levelUp:
        return _message(
          'INTENSITY RISING',
          levelNames[game.level - 1],
          subtitle: 'LEVEL ${game.level}',
          color: violet,
        );
      case RunPhase.fakeOver:
        return _message(
          'SIGNAL LOST',
          'GAME OVER',
          subtitle: 'Score: ${scoreLabel(game.scoring.score)}',
          color: pink,
        );
      case RunPhase.save:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _message(
              'DON’T BELIEVE EVERYTHING YOU SEE.',
              'TAP NOW!',
              subtitle: 'One more chance.',
              color: violet,
            ),
            const SizedBox(height: 28),
            FilledButton(
              onPressed: () => game.answer('tap'),
              child: const Text('NEURO SAVE'),
            ),
          ],
        );
      case RunPhase.ended:
        return _message('RUN COMPLETE', 'NEURO RUSH');
      case RunPhase.preview:
      case RunPhase.answer:
        break;
    }
    final c = game.challenge;
    if (c.type == ChallengeType.reaction) {
      final waiting = game.phase == RunPhase.preview;
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Eyebrow('REACTION TARGET'),
          const SizedBox(height: 20),
          Text(
            waiting ? 'WAIT…' : 'TAP NOW!',
            style: TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.w900,
              color: waiting ? violet : cyan,
            ),
          ),
          const SizedBox(height: 32),
          Semantics(
            button: true,
            label: waiting ? 'Wait. Do not tap yet.' : 'Tap now',
            onTap: () => game.answer('tap'),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => game.answer('tap'),
              onLongPressStart: (_) => holding = true,
              onLongPressEnd: (_) {
                if (holding) {
                  holding = false;
                  game.answer('tap');
                }
              },
              onLongPressCancel: () => holding = false,
              child: Container(
                width: 240,
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(38),
                  color: (waiting ? violet : cyan).withValues(alpha: .12),
                  border: Border.all(color: waiting ? violet : cyan, width: 2),
                ),
                child: Icon(
                  waiting
                      ? Icons.hourglass_empty_rounded
                      : Icons.touch_app_rounded,
                  size: 82,
                  color: waiting ? violet : cyan,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Tap when the signal changes.\nOr hold, then release on TAP NOW.',
            textAlign: TextAlign.center,
          ),
        ],
      );
    }
    if (c.type == ChallengeType.memory && game.phase == RunPhase.preview) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Eyebrow('MEMORY SEQUENCE'),
          const SizedBox(height: 20),
          const Text(
            'REMEMBER',
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 32),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 12,
            children: [
              for (var i = 0; i < c.sequence.length; i++)
                SurfaceCard(
                  padding: const EdgeInsets.all(13),
                  child: Column(
                    children: [
                      SymbolGlyph(c.sequence[i], color: cyan),
                      Text('${i + 1}'),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Text('The answer clock starts after the preview.'),
        ],
      );
    }
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Eyebrow(c.type.title.toUpperCase(), color: violet),
        const SizedBox(height: 20),
        Text(
          c.instruction,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 28,
            height: 1.15,
            fontWeight: FontWeight.w900,
          ),
        ),
        if (c.prompt.isNotEmpty && c.type != ChallengeType.swipe) ...[
          const SizedBox(height: 22),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              c.prompt,
              style: TextStyle(
                fontSize: 46,
                fontWeight: FontWeight.w900,
                color: c.ink == null ? Colors.white : Color(c.ink!),
              ),
            ),
          ),
        ],
        const SizedBox(height: 28),
        if (c.type == ChallengeType.swipe) ...[
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (d) => swipeStart = d.localPosition,
            onPanCancel: () => swipeStart = null,
            onPanEnd: (_) => swipeStart = null,
            onPanUpdate: (d) {
              if (swipeStart == null) {
                return;
              }
              final delta = d.localPosition - swipeStart!;
              if (delta.distance > 36) {
                swipeStart = null;
                game.answer(
                  delta.dx.abs() > delta.dy.abs()
                      ? (delta.dx > 0 ? 'RIGHT' : 'LEFT')
                      : (delta.dy > 0 ? 'DOWN' : 'UP'),
                );
              }
            },
            child: SurfaceCard(
              child: SizedBox(
                height: 150,
                width: double.infinity,
                child: Center(
                  child: Text(
                    c.prompt,
                    style: const TextStyle(fontSize: 110, color: cyan),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Swipe the pad, or use a direction below.'),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final d in directions)
                IconButton.filledTonal(
                  tooltip: d,
                  onPressed: () => game.answer(d),
                  icon: Icon(
                    [
                      Icons.arrow_back,
                      Icons.arrow_forward,
                      Icons.arrow_upward,
                      Icons.arrow_downward,
                    ][directions.indexOf(d)],
                  ),
                ),
            ],
          ),
        ] else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: c.choices.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: c.type == ChallengeType.odd
                  ? (c.choices.length == 16 ? 4 : 3)
                  : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: c.type == ChallengeType.odd ? 1.15 : 1.65,
            ),
            itemBuilder: (context, i) {
              final choice = c.choices[i],
                  tint = choice.color == null ? cyan : Color(choice.color!);
              final movement = c.moving && !reduced
                  ? sin(game.phaseElapsed * 2.5 + i) * 4
                  : 0.0;
              return Transform.translate(
                offset: Offset(movement, 0),
                child: Semantics(
                  label: c.type == ChallengeType.odd
                      ? 'Shape ${i + 1}: ${choice.label}'
                      : choice.label,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: tint.withValues(alpha: .13),
                      foregroundColor: tint,
                      padding: const EdgeInsets.all(6),
                      side: BorderSide(color: tint.withValues(alpha: .55)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    onPressed: () => game.answer(
                      c.type == ChallengeType.odd ? '$i' : choice.label,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: c.type == ChallengeType.odd || c.type == ChallengeType.memory
                        ? SymbolGlyph(choice.label, color: tint)
                        : Text(choice.label, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
