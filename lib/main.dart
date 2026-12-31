import 'package:flutter/material.dart';

import 'data/inventory_store.dart';
import 'screens/auth_screen.dart';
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
    _store.close();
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
      home: _AppEntry(store: _store),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry({required this.store});

  final InventoryStore store;

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  late final Future<void> _initialization = widget.store.initialize();

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: _initialization,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Gagal memuat data lokal: ${snapshot.error}'),
            ),
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      return ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => widget.store.isAuthenticated
            ? HomeShell(store: widget.store)
            : AuthScreen(store: widget.store),
      );
    },
  );
}
