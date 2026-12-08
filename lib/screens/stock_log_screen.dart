import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import 'product_detail_screen.dart';

class StockLogScreen extends StatefulWidget {
  const StockLogScreen({super.key, required this.store});

  final InventoryStore store;

  @override
  State<StockLogScreen> createState() => _StockLogScreenState();
}

class _StockLogScreenState extends State<StockLogScreen> {
  MovementType? _filterType;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final movements = widget.store.movements.where((m) {
          return _filterType == null || m.type == _filterType;
        }).toList(growable: false);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('Semua Mutasi'),
                      selected: _filterType == null,
                      onSelected: (_) => setState(() => _filterType = null),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Stok Masuk'),
                      selected: _filterType == MovementType.masuk,
                      onSelected: (selected) => setState(
                        () => _filterType = selected ? MovementType.masuk : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Stok Keluar'),
                      selected: _filterType == MovementType.keluar,
                      onSelected: (selected) => setState(
                        () =>
                            _filterType = selected ? MovementType.keluar : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: movements.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Belum ada catatan mutasi stok.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                      itemCount: movements.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final movement = movements[index];
                        final isMasuk = movement.type == MovementType.masuk;
                        final existingProduct =
                            widget.store.getById(movement.productId);

                        return Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: ListTile(
                            onTap: existingProduct == null
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          store: widget.store,
                                          productId: existingProduct.id,
                                        ),
                                      ),
                                    );
                                  },
                            leading: CircleAvatar(
                              backgroundColor: isMasuk
                                  ? const Color(0xFFE6F4EA)
                                  : const Color(0xFFFCE8E6),
                              child: Icon(
                                isMasuk
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: isMasuk
                                    ? const Color(0xFF137333)
                                    : const Color(0xFFC5221F),
                              ),
                            ),
                            title: Text(
                              movement.productName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '${movement.note}\n${formatDateTime(movement.timestamp)}',
                            ),
                            isThreeLine: true,
                            trailing: Text(
                              '${isMasuk ? '+' : '-'}${movement.quantity}',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isMasuk
                                    ? const Color(0xFF137333)
                                    : const Color(0xFFC5221F),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
