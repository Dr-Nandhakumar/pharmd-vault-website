import 'package:flutter/foundation.dart';
import 'share_download_stub.dart' if (dart.library.html) 'share_download_web.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/models.dart';

class ShareService {
  static const _channel = MethodChannel('com.pharmdvault.neurorush/share');
  static Future<void> share(RunResult result) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rect = const Rect.fromLTWH(0, 0, 1080, 1350);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF071522), Color(0xFF21113B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );
    final line = Paint()
      ..color = const Color(0xFF54E5EA).withValues(alpha: .15)
      ..strokeWidth = 2;
    for (double x = 0; x < 1080; x += 60) {
      canvas.drawLine(Offset(x, 0), Offset(x, 1350), line);
    }
    void text(String value, double y, double size, Color color) {
      final p = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            fontSize: size,
            color: color,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: 960);
      p.paint(canvas, Offset((1080 - p.width) / 2, y));
    }

    text('N E U R O  /  R U S H', 110, 55, const Color(0xFF54E5EA));
    text('THINK BEFORE TIME DIES', 200, 26, Colors.white70);
    text(
      result.practice ? 'PRACTICE SCORE' : 'NEURO SCORE',
      360,
      32,
      Colors.white70,
    );
    text(scoreLabel(result.score), 425, 145, Colors.white);
    text(
      PlayerRank.forScore(result.score).name,
      620,
      44,
      const Color(0xFFC2A4FF),
    );
    text(
      'ACCURACY  ${(result.accuracy * 100).round()}%',
      780,
      38,
      Colors.white,
    );
    text(
      'BEST REACTION  ${result.bestReaction == null ? '—' : '${result.bestReaction!.toStringAsFixed(3)} SEC'}',
      860,
      38,
      Colors.white,
    );
    text('LONGEST COMBO  ${result.longestCombo}', 940, 38, Colors.white);
    text('CAN YOU BEAT MY NEURO SCORE?', 1160, 32, const Color(0xFF54E5EA));
    final picture = recorder.endRecording();
    final image = await picture.toImage(1080, 1350);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    if (bytes == null) {
      throw StateError('Unable to create share card');
    }
    if (kIsWeb) {
      downloadScore(bytes.buffer.asUint8List());
      return;
    }
    await _channel.invokeMethod<void>('share', {
      'bytes': bytes.buffer.asUint8List(),
      'text':
          'I scored ${scoreLabel(result.score)} in Neuro Rush. Can you beat my Neuro Score?',
    });
  }
}
