import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ministok/main.dart';

void main() {
  testWidgets('MiniStok renders adaptively on portrait and wider screens', (
    WidgetTester tester,
  ) async {
    // Default test surface (800x600) uses NavigationRail.
    await tester.pumpWidget(const MiniStokApp());
    expect(find.text('MiniStok — Ringkasan'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);

    // Compact portrait phone (390x844) uses NavigationBar.
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MiniStokApp());
    await tester.pumpAndSettle();
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
