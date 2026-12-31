import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../data/inventory_store.dart';
import '../models/product.dart';
import '../utils/formatters.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({
    super.key,
    required this.store,
    this.existingProduct,
  });

  final InventoryStore store;
  final Product? existingProduct;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _skuController;
  late final TextEditingController _stockController;
  late final TextEditingController _minStockController;
  late final TextEditingController _buyPriceController;
  late final TextEditingController _sellPriceController;
  late final TextEditingController _supplierController;

  late ProductCategory _category;
  late String _unit;
  DateTime? _expiryDate;
  String? _photoBase64;

  static const List<String> _unitOptions = [
    'pcs',
    'bungkus',
    'botol',
    'kotak',
    'pouch',
    'karung',
    'kg',
    'liter',
    'dus',
  ];

  bool get _isEdit => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingProduct;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _skuController = TextEditingController(text: existing?.sku ?? '');
    _stockController = TextEditingController(
      text: existing != null ? '${existing.stock}' : '0',
    );
    _minStockController = TextEditingController(
      text: existing != null ? '${existing.minStock}' : '5',
    );
    _buyPriceController = TextEditingController(
      text: existing != null ? '${existing.buyPrice}' : '',
    );
    _sellPriceController = TextEditingController(
      text: existing != null ? '${existing.sellPrice}' : '',
    );
    _supplierController = TextEditingController(text: existing?.supplier ?? '');

    _category = existing?.category ?? ProductCategory.makanan;
    _unit = existing?.unit ?? 'pcs';
    if (!_unitOptions.contains(_unit)) {
      _unit = 'pcs';
    }
    _expiryDate = existing?.expiryDate;
    _photoBase64 = existing?.photoBase64;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _stockController.dispose();
    _minStockController.dispose();
    _buyPriceController.dispose();
    _sellPriceController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initial = _expiryDate ?? now.add(const Duration(days: 90));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _pickPhoto() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 70,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (mounted) setState(() => _photoBase64 = base64Encode(bytes));
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Galeri tidak dapat dibuka (izin ditolak atau tidak didukung): ${error.message ?? error.code}',
          ),
        ),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Fitur galeri tidak tersedia di perangkat ini.'),
        ),
      );
    } on Exception catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Foto tidak dapat dibaca: $error')),
      );
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final stock = int.parse(_stockController.text.trim());
    final minStock = int.parse(_minStockController.text.trim());
    final buyPrice = int.parse(_buyPriceController.text.trim());
    final sellPrice = int.parse(_sellPriceController.text.trim());

    if (_isEdit) {
      final updated = widget.existingProduct!.copyWith(
        sku: _skuController.text.trim().toUpperCase(),
        name: _nameController.text.trim(),
        category: _category,
        unit: _unit,
        stock: stock,
        minStock: minStock,
        buyPrice: buyPrice,
        sellPrice: sellPrice,
        supplier: _supplierController.text.trim(),
        expiryDate: _expiryDate,
        clearExpiryDate: _expiryDate == null,
        photoBase64: _photoBase64,
        clearPhoto: _photoBase64 == null,
      );
      widget.store.updateProduct(updated);
      Navigator.of(context).pop(updated.id);
    } else {
      final created = widget.store.addProduct(
        sku: _skuController.text,
        name: _nameController.text,
        category: _category,
        unit: _unit,
        stock: stock,
        minStock: minStock,
        buyPrice: buyPrice,
        sellPrice: sellPrice,
        supplier: _supplierController.text,
        expiryDate: _expiryDate,
        photoBase64: _photoBase64,
      );
      Navigator.of(context).pop(created.id);
    }
  }

  String? _validateNonNegativeInt(String? value, String fieldName) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return '$fieldName wajib diisi';
    final parsed = int.tryParse(trimmed);
    if (parsed == null || parsed < 0) {
      return '$fieldName harus berupa angka >= 0';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Barang' : 'Tambah Barang Baru'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 640;
            final formFields = _buildFieldPairs(isWide);

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ...formFields,
                        const SizedBox(height: 14),
                        _buildPhotoPicker(context),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: const Text('Batal'),
                            ),
                            const SizedBox(width: 12),
                            FilledButton.icon(
                              onPressed: _submit,
                              icon: const Icon(Icons.check),
                              label: Text(
                                _isEdit ? 'Simpan Perubahan' : 'Tambah Barang',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPhotoPicker(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (_photoBase64 != null) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            base64Decode(_photoBase64!),
            height: 180,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox(
              height: 80,
              child: Center(child: Text('Foto tidak dapat ditampilkan.')),
            ),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => _photoBase64 = null),
          child: const Text('Hapus foto'),
        ),
      ],
      OutlinedButton.icon(
        onPressed: _pickPhoto,
        icon: const Icon(Icons.photo_library_outlined),
        label: Text(
          _photoBase64 == null ? 'Pilih Foto dari Galeri' : 'Ganti Foto',
        ),
      ),
    ],
  );

  List<Widget> _buildFieldPairs(bool isWide) {
    final nameField = TextFormField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        labelText: 'Nama Barang *',
        hintText: 'Contoh: Minyak Goreng 2 L',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if ((value ?? '').trim().length < 2) {
          return 'Nama barang minimal 2 karakter';
        }
        return null;
      },
    );

    final skuField = TextFormField(
      controller: _skuController,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(
        labelText: 'Kode SKU / Barcode *',
        hintText: 'Contoh: SMB-004',
        border: OutlineInputBorder(),
      ),
      validator: (value) {
        if ((value ?? '').trim().isEmpty) {
          return 'Kode SKU wajib diisi';
        }
        return null;
      },
    );

    final categoryField = DropdownButtonFormField<ProductCategory>(
      initialValue: _category,
      decoration: const InputDecoration(
        labelText: 'Kategori',
        border: OutlineInputBorder(),
      ),
      items: ProductCategory.values
          .map((cat) => DropdownMenuItem(value: cat, child: Text(cat.label)))
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => _category = value);
      },
    );

    final unitField = DropdownButtonFormField<String>(
      initialValue: _unit,
      decoration: const InputDecoration(
        labelText: 'Satuan',
        border: OutlineInputBorder(),
      ),
      items: _unitOptions
          .map((u) => DropdownMenuItem(value: u, child: Text(u)))
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => _unit = value);
      },
    );

    final stockField = TextFormField(
      controller: _stockController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Stok Saat Ini *',
        border: OutlineInputBorder(),
      ),
      validator: (v) => _validateNonNegativeInt(v, 'Stok'),
    );

    final minStockField = TextFormField(
      controller: _minStockController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Batas Minimum Stok *',
        helperText: 'Peringatan muncul jika stok <= batas ini',
        border: OutlineInputBorder(),
      ),
      validator: (v) => _validateNonNegativeInt(v, 'Batas minimum'),
    );

    final buyPriceField = TextFormField(
      controller: _buyPriceController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Harga Beli (Modal) *',
        prefixText: 'Rp ',
        border: OutlineInputBorder(),
      ),
      validator: (v) => _validateNonNegativeInt(v, 'Harga beli'),
    );

    final sellPriceField = TextFormField(
      controller: _sellPriceController,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      decoration: const InputDecoration(
        labelText: 'Harga Jual *',
        prefixText: 'Rp ',
        border: OutlineInputBorder(),
      ),
      validator: (v) => _validateNonNegativeInt(v, 'Harga jual'),
    );

    final supplierField = TextFormField(
      controller: _supplierController,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        labelText: 'Pemasok / Supplier (opsional)',
        hintText: 'Contoh: UD Sumber Makmur',
        border: OutlineInputBorder(),
      ),
    );

    final expiryTile = InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Tanggal Kadaluarsa (opsional)',
        border: OutlineInputBorder(),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _expiryDate == null ? 'Belum diatur' : formatDate(_expiryDate!),
            ),
          ),
          if (_expiryDate != null)
            IconButton(
              tooltip: 'Hapus tanggal',
              onPressed: () => setState(() => _expiryDate = null),
              icon: const Icon(Icons.clear),
            ),
          TextButton.icon(
            onPressed: _pickExpiryDate,
            icon: const Icon(Icons.calendar_today, size: 18),
            label: const Text('Pilih'),
          ),
        ],
      ),
    );

    if (!isWide) {
      return [
        nameField,
        const SizedBox(height: 14),
        skuField,
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(child: categoryField),
            const SizedBox(width: 12),
            Expanded(child: unitField),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: stockField),
            const SizedBox(width: 12),
            Expanded(child: minStockField),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: buyPriceField),
            const SizedBox(width: 12),
            Expanded(child: sellPriceField),
          ],
        ),
        const SizedBox(height: 14),
        supplierField,
        const SizedBox(height: 14),
        expiryTile,
      ];
    }

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: nameField),
          const SizedBox(width: 16),
          Expanded(child: skuField),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: categoryField),
          const SizedBox(width: 16),
          Expanded(child: unitField),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: stockField),
          const SizedBox(width: 16),
          Expanded(child: minStockField),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: buyPriceField),
          const SizedBox(width: 16),
          Expanded(child: sellPriceField),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: supplierField),
          const SizedBox(width: 16),
          Expanded(child: expiryTile),
        ],
      ),
    ];
  }
}
