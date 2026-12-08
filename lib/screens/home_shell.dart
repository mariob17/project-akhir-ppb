import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWideTablet = size.width >= 840;
    final useRail = size.width >= 600 || (size.height < 500 && size.width >= 480);

    final pages = [
      DashboardScreen(
        store: widget.store,
        onOpenInventory: _openInventory,
      ),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
      ),
      body: SafeArea(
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
            : IndexedStack(
                index: _selectedIndex,
                children: pages,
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
    );
  }
}
