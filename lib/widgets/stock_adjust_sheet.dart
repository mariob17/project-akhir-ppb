import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/product.dart';

Future<void> showStockAdjustSheet({
  required BuildContext context,
  required Product product,
  required MovementType initialType,
  required String? Function({
    required String productId,
    required MovementType type,
    required int quantity,
    required String note,
  }) onSubmit,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _StockAdjustSheetContent(
      product: product,
      initialType: initialType,
      onSubmit: onSubmit,
    ),
  );
}

class _StockAdjustSheetContent extends StatefulWidget {
  const _StockAdjustSheetContent({
    required this.product,
    required this.initialType,
    required this.onSubmit,
  });

  final Product product;
  final MovementType initialType;
  final String? Function({
    required String productId,
    required MovementType type,
    required int quantity,
    required String note,
  }) onSubmit;

  @override
  State<_StockAdjustSheetContent> createState() =>
      _StockAdjustSheetContentState();
}

class _StockAdjustSheetContentState extends State<_StockAdjustSheetContent> {
  final _formKey = GlobalKey<FormState>();
  final _qtyController = TextEditingController(text: '1');
  final _noteController = TextEditingController();
  late MovementType _selectedType;
  String? _serverError;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _handleSave() {
    setState(() => _serverError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final qty = int.parse(_qtyController.text.trim());
    final error = widget.onSubmit(
      productId: widget.product.id,
      type: _selectedType,
      quantity: qty,
      note: _noteController.text,
    );

    if (error != null) {
      setState(() => _serverError = error);
      return;
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${_selectedType.label} $qty ${widget.product.unit} dicatat.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Mutasi Stok Barang',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${widget.product.name} • Stok saat ini: ${widget.product.stock} ${widget.product.unit}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              SegmentedButton<MovementType>(
                segments: const [
                  ButtonSegment(
                    value: MovementType.masuk,
                    icon: Icon(Icons.add_circle_outline),
                    label: Text('Stok Masuk'),
                  ),
                  ButtonSegment(
                    value: MovementType.keluar,
                    icon: Icon(Icons.remove_circle_outline),
                    label: Text('Stok Keluar'),
                  ),
                ],
                selected: {_selectedType},
                onSelectionChanged: (selection) {
                  setState(() {
                    _selectedType = selection.first;
                    _serverError = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Jumlah (${widget.product.unit})',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.numbers),
                ),
                validator: (value) {
                  final parsed = int.tryParse((value ?? '').trim());
                  if (parsed == null || parsed <= 0) {
                    return 'Masukkan jumlah minimal 1';
                  }
                  if (_selectedType == MovementType.keluar &&
                      parsed > widget.product.stock) {
                    return 'Melebihi stok tersedia (${widget.product.stock})';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _noteController,
                maxLength: 80,
                decoration: InputDecoration(
                  labelText: 'Catatan (opsional)',
                  hintText: _selectedType == MovementType.masuk
                      ? 'Misal: Restok dari supplier'
                      : 'Misal: Penjualan harian / rusak',
                  border: const OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.notes_outlined),
                ),
              ),
              if (_serverError != null) ...[
                const SizedBox(height: 8),
                Text(
                  _serverError!,
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _handleSave,
                icon: const Icon(Icons.save_outlined),
                label: Text('Simpan ${_selectedType.label}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
