import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ministok/data/inventory_store.dart';
import 'package:ministok/screens/auth_screen.dart';
import 'package:ministok/screens/home_shell.dart';

void main() {
  testWidgets('dashboard stays usable in portrait, landscape and tablet', (
    tester,
  ) async {
    final store = InventoryStore();
    addTearDown(() {
      store.close();
      store.dispose();
    });
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in [
      const Size(390, 844),
      const Size(844, 390),
      const Size(1100, 800),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: const TextScaler.linear(1.5),
          ),
          child: MaterialApp(home: HomeShell(store: store)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('MiniStok — Ringkasan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('sign-in form explains invalid email input', (tester) async {
    final store = InventoryStore();
    addTearDown(() {
      store.close();
      store.dispose();
    });
    await tester.pumpWidget(MaterialApp(home: AuthScreen(store: store)));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan alamat email yang valid.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
