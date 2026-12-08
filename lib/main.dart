import 'package:flutter/material.dart';

import 'data/inventory_store.dart';
import 'screens/home_shell.dart';

void main() {
  runApp(const MiniStokApp());
}

class MiniStokApp extends StatefulWidget {
  const MiniStokApp({super.key});

  @override
  State<MiniStokApp> createState() => _MiniStokAppState();
}

class _MiniStokAppState extends State<MiniStokApp> {
  final InventoryStore _store = InventoryStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MiniStok',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
      ),
      home: HomeShell(store: _store),
    );
  }
}
