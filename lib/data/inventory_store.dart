import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// Penyimpanan data lokal sementara (in-memory) untuk Gate 1.
/// Pada Gate 1 belum menggunakan database persisten maupun REST API.
class InventoryStore extends ChangeNotifier {
  InventoryStore() {
    _products.addAll(_initialProducts());
    _movements.addAll(_initialMovements());
  }

  final List<Product> _products = [];
  final List<StockMovement> _movements = [];
  int _nextId = 100;

  List<Product> get products => List.unmodifiable(_products);

  List<StockMovement> get movements => List.unmodifiable(_movements);

  int get totalSku => _products.length;

  int get totalUnits => _products.fold(0, (sum, item) => sum + item.stock);

  int get totalInventoryValue =>
      _products.fold(0, (sum, item) => sum + item.stockValue);

  List<Product> get lowStockProducts => _products
      .where((p) => p.status == StockStatus.menipis)
      .toList(growable: false);

  List<Product> get outOfStockProducts => _products
      .where((p) => p.status == StockStatus.habis)
      .toList(growable: false);

  List<Product> get attentionProducts => _products
      .where((p) => p.status != StockStatus.aman || p.isExpiringSoon())
      .toList(growable: false);

  List<Product> get expiringSoonProducts =>
      _products.where((p) => p.isExpiringSoon()).toList(growable: false);

  Product? getById(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<StockMovement> movementsForProduct(String productId) {
    return _movements
        .where((m) => m.productId == productId)
        .toList(growable: false);
  }

  Product addProduct({
    required String sku,
    required String name,
    required ProductCategory category,
    required String unit,
    required int stock,
    required int minStock,
    required int buyPrice,
    required int sellPrice,
    String supplier = '',
    DateTime? expiryDate,
  }) {
    final id = 'prd-${_nextId++}';
    final product = Product(
      id: id,
      sku: sku.trim().toUpperCase(),
      name: name.trim(),
      category: category,
      unit: unit,
      stock: stock,
      minStock: minStock,
      buyPrice: buyPrice,
      sellPrice: sellPrice,
      supplier: supplier.trim(),
      expiryDate: expiryDate,
    );
    _products.insert(0, product);

    if (stock > 0) {
      _movements.insert(
        0,
        StockMovement(
          id: 'mov-${_nextId++}',
          productId: product.id,
          productName: product.name,
          type: MovementType.masuk,
          quantity: stock,
          note: 'Stok awal barang baru',
          timestamp: DateTime.now(),
        ),
      );
    }

    notifyListeners();
    return product;
  }

  void updateProduct(Product updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    _products[index] = updated;
    notifyListeners();
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  /// Mengubah jumlah stok barang. Mengembalikan pesan error jika tidak valid,
  /// atau null jika berhasil.
  String? adjustStock({
    required String productId,
    required MovementType type,
    required int quantity,
    String note = '',
  }) {
    if (quantity <= 0) {
      return 'Jumlah perubahan stok harus lebih dari 0.';
    }
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) {
      return 'Barang tidak ditemukan.';
    }

    final current = _products[index];
    if (type == MovementType.keluar && quantity > current.stock) {
      return 'Stok keluar ($quantity) melebihi stok tersedia (${current.stock}).';
    }

    final newStock = type == MovementType.masuk
        ? current.stock + quantity
        : current.stock - quantity;

    _products[index] = current.copyWith(stock: newStock);
    _movements.insert(
      0,
      StockMovement(
        id: 'mov-${_nextId++}',
        productId: current.id,
        productName: current.name,
        type: type,
        quantity: quantity,
        note: note.trim().isEmpty
            ? (type == MovementType.masuk
                ? 'Penambahan stok'
                : 'Pengurangan stok')
            : note.trim(),
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return null;
  }

  static List<Product> _initialProducts() {
    final now = DateTime.now();
    return [
      Product(
        id: 'prd-1',
        sku: 'SMB-001',
        name: 'Beras Pandan Wangi 5 kg',
        category: ProductCategory.sembako,
        unit: 'karung',
        stock: 14,
        minStock: 5,
        buyPrice: 68000,
        sellPrice: 75000,
        supplier: 'UD Sumber Makmur',
        expiryDate: now.add(const Duration(days: 180)),
      ),
      Product(
        id: 'prd-2',
        sku: 'SMB-002',
        name: 'Minyak Goreng Sawit 2 L',
        category: ProductCategory.sembako,
        unit: 'pouch',
        stock: 4,
        minStock: 6,
        buyPrice: 33000,
        sellPrice: 37500,
        supplier: 'PT Pangan Sejahtera',
        expiryDate: now.add(const Duration(days: 240)),
      ),
      Product(
        id: 'prd-3',
        sku: 'MKN-001',
        name: 'Mie Instan Goreng Original',
        category: ProductCategory.makanan,
        unit: 'bungkus',
        stock: 42,
        minStock: 15,
        buyPrice: 2700,
        sellPrice: 3500,
        supplier: 'Distributor Jaya',
        expiryDate: now.add(const Duration(days: 120)),
      ),
      Product(
        id: 'prd-4',
        sku: 'MNM-001',
        name: 'Air Mineral Botol 600 ml',
        category: ProductCategory.minuman,
        unit: 'botol',
        stock: 3,
        minStock: 12,
        buyPrice: 2200,
        sellPrice: 3500,
        supplier: 'CV Tirta Segar',
        expiryDate: now.add(const Duration(days: 300)),
      ),
      Product(
        id: 'prd-5',
        sku: 'MNM-002',
        name: 'Susu UHT Full Cream 250 ml',
        category: ProductCategory.minuman,
        unit: 'kotak',
        stock: 18,
        minStock: 10,
        buyPrice: 5200,
        sellPrice: 6500,
        supplier: 'PT Susu Nusantara',
        expiryDate: now.add(const Duration(days: 14)),
      ),
      Product(
        id: 'prd-6',
        sku: 'SMB-003',
        name: 'Gula Pasir Putih 1 kg',
        category: ProductCategory.sembako,
        unit: 'bungkus',
        stock: 0,
        minStock: 8,
        buyPrice: 15500,
        sellPrice: 18000,
        supplier: 'UD Sumber Makmur',
        expiryDate: now.add(const Duration(days: 365)),
      ),
      Product(
        id: 'prd-7',
        sku: 'KBR-001',
        name: 'Sabun Mandi Cair 450 ml',
        category: ProductCategory.kebersihan,
        unit: 'pouch',
        stock: 9,
        minStock: 4,
        buyPrice: 19500,
        sellPrice: 24000,
        supplier: 'PT Bersih Selalu',
      ),
      Product(
        id: 'prd-8',
        sku: 'KBR-002',
        name: 'Deterjen Bubuk 800 g',
        category: ProductCategory.kebersihan,
        unit: 'bungkus',
        stock: 5,
        minStock: 5,
        buyPrice: 17000,
        sellPrice: 21000,
        supplier: 'PT Bersih Selalu',
      ),
      Product(
        id: 'prd-9',
        sku: 'MKN-002',
        name: 'Roti Tawar Kupas',
        category: ProductCategory.makanan,
        unit: 'bungkus',
        stock: 6,
        minStock: 4,
        buyPrice: 12000,
        sellPrice: 15000,
        supplier: 'Bakery Harmoni',
        expiryDate: now.add(const Duration(days: 4)),
      ),
      Product(
        id: 'prd-10',
        sku: 'RMT-001',
        name: 'Tisu Wajah 250 Sheets',
        category: ProductCategory.rumahTangga,
        unit: 'kotak',
        stock: 16,
        minStock: 6,
        buyPrice: 9500,
        sellPrice: 12500,
        supplier: 'Distributor Jaya',
      ),
    ];
  }

  static List<StockMovement> _initialMovements() {
    final now = DateTime.now();
    return [
      StockMovement(
        id: 'mov-1',
        productId: 'prd-2',
        productName: 'Minyak Goreng Sawit 2 L',
        type: MovementType.keluar,
        quantity: 6,
        note: 'Penjualan harian kasir',
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      StockMovement(
        id: 'mov-2',
        productId: 'prd-3',
        productName: 'Mie Instan Goreng Original',
        type: MovementType.masuk,
        quantity: 40,
        note: 'Restok mingguan 1 dus',
        timestamp: now.subtract(const Duration(hours: 5)),
      ),
      StockMovement(
        id: 'mov-3',
        productId: 'prd-6',
        productName: 'Gula Pasir Putih 1 kg',
        type: MovementType.keluar,
        quantity: 8,
        note: 'Terjual habis pagi ini',
        timestamp: now.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
