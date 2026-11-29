import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:neuro_rush/services/share_service.dart';
import 'package:neuro_rush/game/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neuro_rush/core/theme.dart';
import 'package:neuro_rush/screens/pages.dart';
import 'package:neuro_rush/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('sharing generates a real PNG and invokes the Android sheet channel', (tester) async {
    MethodCall? call;
    const channel = MethodChannel('com.pharmdvault.neurorush/share');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (value) async { call = value; return null; });
    await tester.runAsync(() => ShareService.share(RunResult(score: 1200, longestCombo: 8, survival: 30, categories: {}, bestReaction: .3)));
    expect(call?.method, 'share');
    final bytes = (call!.arguments as Map)['bytes'] as Uint8List;
    expect(bytes.take(8), [137, 80, 78, 71, 13, 10, 26, 10]);
    final data = ByteData.sublistView(bytes);
    expect(data.getUint32(16), 1080); expect(data.getUint32(20), 1350);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });
  testWidgets('tutorial advances and saves completion', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final s = StorageService(await SharedPreferences.getInstance());
    await tester.pumpWidget(
      MaterialApp(
        theme: neuroTheme(),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => TutorialScreen(storage: s),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.ensureVisible(find.text('NEXT'));
    await tester.pump();
    await tester.tap(find.text('NEXT'));
    await tester.pump();
    await tester.ensureVisible(find.text('NEXT'));
    await tester.pump();
    await tester.tap(find.text('NEXT'));
    await tester.pump();
    await tester.ensureVisible(find.text('READY TO RUSH'));
    await tester.pump();
    await tester.tap(find.text('READY TO RUSH'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(s.tutorialComplete, true);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'empty stats show real empty state at narrow width and large text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      final s = StorageService(await SharedPreferences.getInstance());
      await tester.pumpWidget(
        MaterialApp(
          theme: neuroTheme(),
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: const TextScaler.linear(1.3)),
            child: child!,
          ),
          home: StatsScreen(storage: s),
        ),
      );
      await tester.pump();
      expect(find.text('0'), findsWidgets);
      expect(tester.takeException(), isNull);
    },
  );
}


