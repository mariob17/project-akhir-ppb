import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import '../widgets/status_badge.dart';
import '../widgets/stock_adjust_sheet.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.store,
    required this.productId,
  });

  final InventoryStore store;
  final String productId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final product = store.getById(productId);
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const Center(
              child: Text('Barang tidak ditemukan atau sudah dihapus.'),
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Barang'),
            actions: [
              IconButton(
                tooltip: 'Edit barang',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _openEdit(context, product),
              ),
              IconButton(
                tooltip: 'Hapus barang',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(
                  context,
                  product,
                  onDeleted: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: ProductDetailContent(store: store, product: product),
          ),
        );
      },
    );
  }

  Future<void> _openEdit(BuildContext context, Product product) async {
    await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) =>
            ProductFormScreen(store: store, existingProduct: product),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    Product product, {
    VoidCallback? onDeleted,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Barang?'),
        content: Text(
          'Barang "${product.name}" akan dihapus dari daftar inventaris sementara.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      store.deleteProduct(product.id);
      onDeleted?.call();
    }
  }
}

class ProductDetailContent extends StatelessWidget {
  const ProductDetailContent({
    super.key,
    required this.store,
    required this.product,
    this.showInlineActions = false,
    this.onDeleted,
  });

  final InventoryStore store;
  final Product product;
  final bool showInlineActions;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final movements = store.movementsForProduct(product.id);
    final targetStock = product.minStock <= 0 ? 10 : product.minStock * 2;
    final progress = (product.stock / targetStock).clamp(0.0, 1.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (product.photoBase64 != null) ...[
            _productPhoto(product.photoBase64!),
            const SizedBox(height: 16),
          ],
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerLow,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          categoryIcon(product.category),
                          color: theme.colorScheme.onPrimaryContainer,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'SKU: ${product.sku} • ${product.category.label}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StockStatusBadge(status: product.status),
                    ],
                  ),
                  if (showInlineActions) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => ProductFormScreen(
                                  store: store,
                                  existingProduct: product,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Edit'),
                        ),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          onPressed: () async {
                            final confirmed = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: const Text('Hapus Barang?'),
                                content: Text(
                                  'Hapus "${product.name}" dari inventaris?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(false),
                                    child: const Text('Batal'),
                                  ),
                                  FilledButton(
                                    style: FilledButton.styleFrom(
                                      backgroundColor: theme.colorScheme.error,
                                    ),
                                    onPressed: () =>
                                        Navigator.of(dialogContext).pop(true),
                                    child: const Text('Hapus'),
                                  ),
                                ],
                              ),
                            );
                            if (confirmed == true) {
                              store.deleteProduct(product.id);
                              onDeleted?.call();
                            }
                          },
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Hapus'),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Stok Tersedia', style: theme.textTheme.labelLarge),
                      Text(
                        '${product.stock} ${product.unit} (Min: ${product.minStock})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => showStockAdjustSheet(
                            context: context,
                            product: product,
                            initialType: MovementType.masuk,
                            onSubmit: store.adjustStock,
                          ),
                          icon: const Icon(Icons.add),
                          label: const Text('Stok Masuk'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: product.stock <= 0
                              ? null
                              : () => showStockAdjustSheet(
                                  context: context,
                                  product: product,
                                  initialType: MovementType.keluar,
                                  onSubmit: store.adjustStock,
                                ),
                          icon: const Icon(Icons.remove),
                          label: const Text('Stok Keluar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Informasi Harga & Pemasok',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(
                    label: 'Harga Beli (Modal)',
                    value: formatRupiah(product.buyPrice),
                  ),
                  _InfoRow(
                    label: 'Harga Jual',
                    value: formatRupiah(product.sellPrice),
                  ),
                  _InfoRow(
                    label: 'Margin per ${product.unit}',
                    value: formatRupiah(product.margin),
                  ),
                  _InfoRow(
                    label: 'Nilai Total Stok',
                    value: formatRupiah(product.stockValue),
                  ),
                  _InfoRow(
                    label: 'Pemasok',
                    value: product.supplier.isEmpty ? '-' : product.supplier,
                  ),
                  _InfoRow(
                    label: 'Kadaluarsa',
                    value: product.expiryDate == null
                        ? 'Tidak ada'
                        : formatDate(product.expiryDate!),
                    highlight: product.isExpiringSoon(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Riwayat Mutasi Barang Ini',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          if (movements.isEmpty)
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada mutasi stok untuk barang ini.'),
              ),
            )
          else
            ...movements.map(
              (m) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: m.type == MovementType.masuk
                        ? const Color(0xFFE6F4EA)
                        : const Color(0xFFFCE8E6),
                    child: Icon(
                      m.type == MovementType.masuk
                          ? Icons.arrow_downward
                          : Icons.arrow_upward,
                      color: m.type == MovementType.masuk
                          ? const Color(0xFF137333)
                          : const Color(0xFFC5221F),
                    ),
                  ),
                  title: Text(
                    '${m.type == MovementType.masuk ? '+' : '-'}${m.quantity} ${product.unit}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${m.note}\n${formatDateTime(m.timestamp)}'),
                  isThreeLine: true,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Widget _productPhoto(String encoded) {
  try {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.memory(
        base64Decode(encoded),
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const SizedBox(
          height: 80,
          child: Center(child: Text('Foto tidak dapat ditampilkan.')),
        ),
      ),
    );
  } on FormatException {
    return const Text('Data foto tidak valid.');
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: highlight ? theme.colorScheme.error : null,
            ),
          ),
        ],
      ),
    );
  }
}
