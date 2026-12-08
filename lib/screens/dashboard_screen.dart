import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import '../widgets/product_card.dart';
import '../widgets/summary_kpi_card.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onOpenInventory,
  });

  final InventoryStore store;
  final void Function({StockStatus? statusFilter}) onOpenInventory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final attentionList = store.attentionProducts;
        final lowCount = store.lowStockProducts.length;
        final outCount = store.outOfStockProducts.length;
        final expiringCount = store.expiringSoonProducts.length;

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final columns = width >= 900 ? 4 : (width >= 540 ? 3 : 2);
            const spacing = 12.0;
            final horizontalPadding = width >= 840 ? 24.0 : 16.0;
            final availableWidth =
                (width - horizontalPadding * 2 - spacing * (columns - 1))
                    .clamp(120.0, double.infinity);
            final cardWidth = availableWidth / columns;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                16,
                horizontalPadding,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WelcomeBanner(
                    onAddProduct: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductFormScreen(store: store),
                        ),
                      );
                    },
                    onOpenAll: () => onOpenInventory(),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: SummaryKpiCard(
                          title: 'Total Produk',
                          value: '${store.totalSku} SKU',
                          subtitle: '${store.totalUnits} total unit',
                          icon: Icons.inventory_2_outlined,
                          accentColor: theme.colorScheme.primary,
                          onTap: () => onOpenInventory(),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: SummaryKpiCard(
                          title: 'Stok Menipis',
                          value: '$lowCount barang',
                          subtitle: 'Perlu segera restok',
                          icon: Icons.warning_amber_rounded,
                          accentColor: const Color(0xFFB06000),
                          onTap: () => onOpenInventory(
                            statusFilter: StockStatus.menipis,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: SummaryKpiCard(
                          title: 'Stok Habis',
                          value: '$outCount barang',
                          subtitle: 'Kosong di rak toko',
                          icon: Icons.error_outline,
                          accentColor: const Color(0xFFC5221F),
                          onTap: () => onOpenInventory(
                            statusFilter: StockStatus.habis,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: SummaryKpiCard(
                          title: 'Nilai Modal Stok',
                          value: formatRupiah(store.totalInventoryValue),
                          subtitle: '$expiringCount mendekati kadaluarsa',
                          icon: Icons.account_balance_wallet_outlined,
                          accentColor: const Color(0xFF137333),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Perlu Perhatian Segera (${attentionList.length})',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => onOpenInventory(),
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (attentionList.isEmpty)
                    Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              color: Color(0xFF137333),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Semua stok minimarket dalam kondisi aman.',
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    Column(
                      children: [
                        for (final product in attentionList) ...[
                          ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailScreen(
                                    store: store,
                                    productId: product.id,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.onAddProduct,
    required this.onOpenAll,
  });

  final VoidCallback onAddProduct;
  final VoidCallback onOpenAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primaryContainer,
            theme.colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Minimarket Berkah Jaya',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pantau stok rak, cegah kehabisan barang laris, dan catat keluar-masuk barang harian.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: onAddProduct,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Barang'),
              ),
              FilledButton.tonalIcon(
                onPressed: onOpenAll,
                icon: const Icon(Icons.list_alt),
                label: const Text('Kelola Inventaris'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
