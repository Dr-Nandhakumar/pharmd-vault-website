import 'dart:math';
import 'package:flutter/material.dart';

const cyan = Color(0xFF59E8EF),
    violet = Color(0xFFBAA0FF),
    pink = Color(0xFFFF6CBA);
const background = Color(0xFF080C17), panel = Color(0xFF141C2C);
ThemeData neuroTheme() => ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: cyan,
    brightness: Brightness.dark,
    surface: panel,
  ),
  fontFamily: 'sans-serif',
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 40,
      fontWeight: FontWeight.w900,
      letterSpacing: -1.5,
    ),
    headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
    titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: Color(0xFFB2BFD4)),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 56),
      backgroundColor: cyan,
      foregroundColor: background,
      textStyle: const TextStyle(
        fontFamily: 'sans-serif',
        fontSize: 15,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 52),
      foregroundColor: Colors.white,
      side: const BorderSide(color: Color(0xFF34425B)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  ),
);

class NeuroBackdrop extends StatefulWidget {
  final Widget child;
  final bool reducedMotion;
  const NeuroBackdrop({
    super.key,
    required this.child,
    this.reducedMotion = false,
  });
  @override
  State<NeuroBackdrop> createState() => _NeuroBackdropState();
}

class _NeuroBackdropState extends State<NeuroBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();
  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: NeuralPainter(
              animation,
              widget.reducedMotion || MediaQuery.disableAnimationsOf(context),
            ),
          ),
        ),
      ),
      widget.child,
    ],
  );
}

class NeuralPainter extends CustomPainter {
  final Animation<double> animation;
  final bool reduced;
  NeuralPainter(this.animation, this.reduced)
    : super(repaint: reduced ? null : animation);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(.7, -.5),
          radius: 1.1,
          colors: [Color(0xFF18203C), background],
        ).createShader(Offset.zero & size),
    );
    final t = reduced ? 0.0 : animation.value * 2 * pi;
    final points = List.generate(
      28,
      (i) => Offset(
        (sin(i * 17.3) * .48 + .5) * size.width + sin(t + i) * 9,
        (cos(i * 11.7) * .48 + .5) * size.height + cos(t + i * .3) * 12,
      ),
    );
    final p = Paint()
      ..color = cyan.withValues(alpha: .06)
      ..strokeWidth = .8;
    for (var i = 0; i < points.length; i++) {
      for (var j = i + 1; j < points.length; j++) {
        if ((points[i] - points[j]).distance < 95) {
          canvas.drawLine(points[i], points[j], p);
        }
      }
      canvas.drawCircle(
        points[i],
        1.6,
        Paint()..color = cyan.withValues(alpha: .22),
      );
    }
  }

  @override
  bool shouldRepaint(covariant NeuralPainter old) => old.reduced != reduced;
}

class SurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: panel.withValues(alpha: .88),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFF2A354E)),
    ),
    child: child,
  );
}

class Eyebrow extends StatelessWidget {
  final String text;
  final Color color;
  const Eyebrow(this.text, {super.key, this.color = cyan});
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: color,
      fontSize: 11,
      fontWeight: FontWeight.w800,
      letterSpacing: 2.4,
    ),
  );
}

class Metric extends StatelessWidget {
  final String label, value;
  const Metric(this.label, this.value, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      const SizedBox(height: 3),
      Text(
        label,
        style: const TextStyle(fontSize: 11, color: Color(0xFF9EACC4)),
      ),
    ],
  );
}

class PageShell extends StatelessWidget {
  final String title;
  final Widget child;
  const PageShell({super.key, required this.title, required this.child});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), backgroundColor: background),
    body: NeuroBackdrop(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              children: [child],
            ),
          ),
        ),
      ),
    ),
  );
}
