import 'package:flutter/material.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'product_form_screen.dart';

class InventoryListScreen extends StatefulWidget {
  const InventoryListScreen({
    super.key,
    required this.store,
    this.initialStatusFilter,
  });

  final InventoryStore store;
  final StockStatus? initialStatusFilter;

  @override
  State<InventoryListScreen> createState() => _InventoryListScreenState();
}

class _InventoryListScreenState extends State<InventoryListScreen> {
  final _searchController = TextEditingController();
  ProductCategory? _selectedCategory;
  StockStatus? _selectedStatus;
  String? _selectedProductId;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatusFilter;
  }

  @override
  void didUpdateWidget(covariant InventoryListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialStatusFilter != oldWidget.initialStatusFilter &&
        widget.initialStatusFilter != null) {
      _selectedStatus = widget.initialStatusFilter;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filterProducts(List<Product> all) {
    final query = _searchController.text.trim().toLowerCase();
    return all.where((p) {
      final matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.sku.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == null || p.category == _selectedCategory;
      final matchesStatus =
          _selectedStatus == null || p.status == _selectedStatus;
      return matchesQuery && matchesCategory && matchesStatus;
    }).toList(growable: false);
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedCategory = null;
      _selectedStatus = null;
    });
  }

  Future<void> _openCreateProduct() async {
    final createdId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ProductFormScreen(store: widget.store),
      ),
    );
    if (createdId != null && mounted) {
      setState(() => _selectedProductId = createdId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final filtered = _filterProducts(widget.store.products);

        return LayoutBuilder(
          builder: (context, constraints) {
            final isSplitMasterDetail = constraints.maxWidth >= 840;

            Product? selectedProduct;
            if (isSplitMasterDetail && filtered.isNotEmpty) {
              selectedProduct = filtered.firstWhere(
                (p) => p.id == _selectedProductId,
                orElse: () => filtered.first,
              );
            }

            final listPane = Column(
              children: [
                _buildFilterHeader(context, filtered.length),
                Expanded(
                  child: filtered.isEmpty
                      ? _EmptyInventoryState(onReset: _resetFilters)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final product = filtered[index];
                            final isSelected = isSplitMasterDetail &&
                                selectedProduct?.id == product.id;

                            return ProductCard(
                              product: product,
                              isSelected: isSelected,
                              onTap: () {
                                if (isSplitMasterDetail) {
                                  setState(
                                    () => _selectedProductId = product.id,
                                  );
                                } else {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetailScreen(
                                        store: widget.store,
                                        productId: product.id,
                                      ),
                                    ),
                                  );
                                }
                              },
                            );
                          },
                        ),
                ),
              ],
            );

            return Scaffold(
              body: isSplitMasterDetail
                  ? Row(
                      children: [
                        SizedBox(width: 400, child: listPane),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: selectedProduct == null
                              ? const Center(
                                  child: Text(
                                    'Pilih barang untuk melihat detailnya.',
                                  ),
                                )
                              : ProductDetailContent(
                                  store: widget.store,
                                  product: selectedProduct,
                                  showInlineActions: true,
                                  onDeleted: () {
                                    setState(() => _selectedProductId = null);
                                  },
                                ),
                        ),
                      ],
                    )
                  : listPane,
              floatingActionButton: FloatingActionButton.extended(
                onPressed: _openCreateProduct,
                icon: const Icon(Icons.add),
                label: const Text('Tambah Barang'),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterHeader(BuildContext context, int resultCount) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Cari nama barang atau kode SKU...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'Bersihkan pencarian',
                      onPressed: () =>
                          setState(() => _searchController.clear()),
                      icon: const Icon(Icons.close),
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              isDense: true,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua Status'),
                  selected: _selectedStatus == null,
                  onSelected: (_) => setState(() => _selectedStatus = null),
                ),
                const SizedBox(width: 8),
                for (final status in StockStatus.values) ...[
                  FilterChip(
                    label: Text(status.label),
                    selected: _selectedStatus == status,
                    onSelected: (selected) => setState(
                      () => _selectedStatus = selected ? status : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                PopupMenuButton<ProductCategory?>(
                  tooltip: 'Filter kategori',
                  onSelected: (category) =>
                      setState(() => _selectedCategory = category),
                  itemBuilder: (context) => [
                    const PopupMenuItem<ProductCategory?>(
                      value: null,
                      child: Text('Semua Kategori'),
                    ),
                    ...ProductCategory.values.map(
                      (c) => PopupMenuItem<ProductCategory?>(
                        value: c,
                        child: Text(c.label),
                      ),
                    ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.category_outlined, size: 18),
                    label: Text(
                      _selectedCategory?.label ?? 'Semua Kategori',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Menampilkan $resultCount barang',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyInventoryState extends StatelessWidget {
  const _EmptyInventoryState({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              'Tidak ada barang yang cocok',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Coba ubah kata kunci pencarian atau reset filter kategori/status.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onReset,
              icon: const Icon(Icons.refresh),
              label: const Text('Reset Filter'),
            ),
          ],
        ),
      ),
    );
  }
}
