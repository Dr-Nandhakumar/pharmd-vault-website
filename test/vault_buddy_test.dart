import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmd_vault_website/main.dart';

void main() {
  testWidgets('Buddy supports hover, replies and closing without overlay errors', (tester) async {
    tester.view.physicalSize = const Size(2400, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const PharmDVaultWebsite());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.text('Ask Buddy')));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Open Vault Buddy assistant'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await mouse.moveTo(Offset.zero);
    await tester.tap(find.text('Ask Buddy'));
    await tester.pumpAndSettle();
    expect(find.text('Vault Buddy'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.widgetWithText(ActionChip, 'Neuro Rush'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Play eight fast challenges'), findsOneWidget);
    await tester.tap(find.byTooltip('Close assistant'));
    await tester.pumpAndSettle();
    expect(find.text('Vault Buddy'), findsNothing);
    expect(tester.takeException(), isNull);
    await mouse.removePointer();
  });
}

