import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'screens/home.dart';
import 'services/storage_service.dart';
import 'services/audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final storage = StorageService(await SharedPreferences.getInstance());
  runApp(NeuroRushApp(storage: storage));
}

class NeuroRushApp extends StatefulWidget {
  final StorageService storage;
  const NeuroRushApp({super.key, required this.storage});
  @override
  State<NeuroRushApp> createState() => _NeuroRushAppState();
}

class _NeuroRushAppState extends State<NeuroRushApp>
    with WidgetsBindingObserver {
  late final AudioService audio = AudioService(widget.storage);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    unawaited(audio.sync(active: state == AppLifecycleState.resumed));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(audio.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Neuro Rush',
    debugShowCheckedModeBanner: false,
    theme: neuroTheme(),
    home: SplashScreen(storage: widget.storage, audio: audio),
  );
}

class SplashScreen extends StatefulWidget {
  final StorageService storage;
  final AudioService audio;
  const SplashScreen({super.key, required this.storage, required this.audio});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 1600), () {
      if (!mounted) {
        return;
      }
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              HomeScreen(storage: widget.storage, audio: widget.audio),
        ),
      );
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: NeuroBackdrop(
      child: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: .8, end: 1),
          duration: const Duration(milliseconds: 1300),
          builder: (context, value, child) => Transform.scale(
            scale: value,
            child: Opacity(opacity: value, child: child),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 90, color: cyan),
              SizedBox(height: 20),
              Text(
                'NEURO RUSH',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                ),
              ),
              SizedBox(height: 14),
              Text('Think Before Time Dies.'),
            ],
          ),
        ),
      ),
    ),
  );
}
