import 'dart:math';
import 'package:flutter/material.dart';

/// Geometric challenge symbols are vectors, independent of device font coverage.
class SymbolGlyph extends StatelessWidget {
  final String symbol;
  final Color color;
  final double size;
  const SymbolGlyph(this.symbol, {super.key, required this.color, this.size = 34});
  static String label(String symbol) => const {'★': 'star', '◆': 'filled diamond', '◇': 'hollow diamond',
    '●': 'filled circle', '○': 'hollow circle', '▲': 'triangle', '✚': 'cross', '■': 'square'}[symbol] ?? symbol;
  @override Widget build(BuildContext context) => Semantics(label: label(symbol),
    child: SizedBox.square(dimension: size, child: CustomPaint(painter: _GlyphPainter(symbol, color))));
}
class _GlyphPainter extends CustomPainter {
  final String symbol;
  final Color color;
  const _GlyphPainter(this.symbol, this.color);
  @override void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero), radius = size.shortestSide * .4;
    final paint = Paint()..color = color..strokeWidth = 2.5..strokeJoin = StrokeJoin.round;
    if (symbol == '○' || symbol == '◇') { paint.style = PaintingStyle.stroke; }
    if (symbol == '●' || symbol == '○') { canvas.drawCircle(center, radius, paint); return; }
    if (symbol == '■') { canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: radius * 1.7, height: radius * 1.7), const Radius.circular(2)), paint); return; }
    if (symbol == '✚') {
      canvas.drawRect(Rect.fromCenter(center: center, width: radius * .65, height: radius * 2), paint);
      canvas.drawRect(Rect.fromCenter(center: center, width: radius * 2, height: radius * .65), paint); return;
    }
    final star = symbol == '★', count = symbol == '▲' ? 3 : star ? 10 : 4;
    final path = Path();
    for (var i = 0; i < count; i++) {
      final r = star && i.isOdd ? radius * .45 : radius;
      final angle = -pi / 2 + i * 2 * pi / count;
      final point = center + Offset(cos(angle) * r, sin(angle) * r);
      if (i == 0) { path.moveTo(point.dx, point.dy); } else { path.lineTo(point.dx, point.dy); }
    }
    canvas.drawPath(path..close(), paint);
  }
  @override bool shouldRepaint(covariant _GlyphPainter old) => old.symbol != symbol || old.color != color;
}
