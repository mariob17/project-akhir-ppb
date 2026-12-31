import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../utils/device_actions.dart';
import 'dashboard_screen.dart';
import 'inventory_list_screen.dart';
import 'stock_log_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final InventoryStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;
  StockStatus? _inventoryFilter;

  static const _titles = [
    'MiniStok — Ringkasan',
    'MiniStok — Daftar Barang',
    'MiniStok — Riwayat Mutasi',
  ];

  void _openInventory({StockStatus? statusFilter}) {
    setState(() {
      _inventoryFilter = statusFilter;
      _selectedIndex = 1;
    });
  }

  Future<void> _signOut() async {
    try {
      await widget.store.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tidak dapat keluar dengan aman: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWideTablet = size.width >= 840;
    final useRail =
        size.width >= 600 || (size.height < 500 && size.width >= 480);

    final pages = [
      DashboardScreen(store: widget.store, onOpenInventory: _openInventory),
      InventoryListScreen(
        store: widget.store,
        initialStatusFilter: _inventoryFilter,
      ),
      StockLogScreen(store: widget.store),
    ];

    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: 'Ringkasan',
      ),
      NavigationDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: 'Inventaris',
      ),
      NavigationDestination(
        icon: Icon(Icons.swap_vert_circle_outlined),
        selectedIcon: Icon(Icons.swap_vert_circle),
        label: 'Mutasi',
      ),
    ];

    const railDestinations = [
      NavigationRailDestination(
        icon: Icon(Icons.dashboard_outlined),
        selectedIcon: Icon(Icons.dashboard),
        label: Text('Ringkasan'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.inventory_2_outlined),
        selectedIcon: Icon(Icons.inventory_2),
        label: Text('Inventaris'),
      ),
      NavigationRailDestination(
        icon: Icon(Icons.swap_vert_circle_outlined),
        selectedIcon: Icon(Icons.swap_vert_circle),
        label: Text('Mutasi'),
      ),
    ];

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(
            _titles[_selectedIndex],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: 'Sinkronkan data',
              onPressed: widget.store.synchronize,
              icon: Badge(
                isLabelVisible: widget.store.pendingChanges > 0,
                label: Text('${widget.store.pendingChanges}'),
                child: const Icon(Icons.sync),
              ),
            ),
            IconButton(
              tooltip: 'Ekspor inventaris',
              onPressed: () => shareInventory(context, widget.store),
              icon: const Icon(Icons.ios_share),
            ),
            IconButton(
              tooltip: 'Keluar',
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              if (widget.store.statusMessage != null)
                MaterialBanner(
                  content: Text(widget.store.statusMessage!),
                  actions: [
                    TextButton(
                      onPressed: widget.store.clearStatusMessage,
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              Expanded(
                child: useRail
                    ? Row(
                        children: [
                          NavigationRail(
                            selectedIndex: _selectedIndex,
                            extended: isWideTablet,
                            labelType: isWideTablet
                                ? NavigationRailLabelType.none
                                : NavigationRailLabelType.all,
                            onDestinationSelected: (index) {
                              setState(() {
                                if (index != 1) _inventoryFilter = null;
                                _selectedIndex = index;
                              });
                            },
                            destinations: railDestinations,
                          ),
                          const VerticalDivider(width: 1),
                          Expanded(
                            child: IndexedStack(
                              index: _selectedIndex,
                              children: pages,
                            ),
                          ),
                        ],
                      )
                    : IndexedStack(index: _selectedIndex, children: pages),
              ),
            ],
          ),
        ),
        bottomNavigationBar: useRail
            ? null
            : NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: (index) {
                  setState(() {
                    if (index != 1) _inventoryFilter = null;
                    _selectedIndex = index;
                  });
                },
                destinations: destinations,
              ),
      ),
    );
  }
}
