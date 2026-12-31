import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ministok_backend.dart';
import 'session_storage.dart';
import '../models/product.dart';

class InventoryStore extends ChangeNotifier {
  InventoryStore({MiniStokBackend? backend, SessionStorage? sessionStorage})
    : _backend = backend ?? MiniStokBackend(),
      _sessionStorage = sessionStorage ?? const SecureSessionStorage() {
    _products.addAll(_initialProducts());
    _movements.addAll(_initialMovements());
  }

  static const _productsKey = 'ministok_products';
  static const _movementsKey = 'ministok_movements';
  static const _queueKey = 'ministok_sync_queue';
  static const _stateKey = 'ministok_state';
  static const _tokenKey = 'ministok_access_token';
  static const _userIdKey = 'ministok_user_id';
  static const _emailKey = 'ministok_email';
  static const _cacheOwnerIdKey = 'ministok_cache_owner_id';

  final MiniStokBackend _backend;
  final SessionStorage _sessionStorage;
  final List<Product> _products = [];
  final List<StockMovement> _movements = [];
  final List<Map<String, dynamic>> _pendingOperations = [];
  int _nextId = 100;
  String? _accessToken;
  String? _userId;
  String? _email;
  String? _cacheOwnerId;
  String? _statusMessage;
  bool _isInitialized = false;
  bool _isSyncing = false;
  bool _syncRequested = false;

  bool get isAuthenticated => _accessToken != null;
  bool get isInitialized => _isInitialized;
  bool get isConfigured => _backend.isConfigured;
  String? get email => _email;
  String? get statusMessage => _statusMessage;
  int get pendingChanges => _pendingOperations.length;

  void close() => _backend.close();

  void clearStatusMessage() {
    _statusMessage = null;
    notifyListeners();
  }

  Future<void> initialize() async {
    final preferences = await SharedPreferences.getInstance();
    final savedStateText = preferences.getString(_stateKey);
    final savedState = savedStateText == null
        ? null
        : jsonDecode(savedStateText) as Map<String, dynamic>;
    List<dynamic>? readList(String name, String legacyKey) {
      final current = savedState?[name];
      if (current != null) return current as List<dynamic>;
      final legacy = preferences.getString(legacyKey);
      return legacy == null ? null : jsonDecode(legacy) as List<dynamic>;
    }

    final savedProducts = readList('products', _productsKey);
    final savedMovements = readList('movements', _movementsKey);
    final savedQueue = readList('queue', _queueKey);

    if (savedProducts != null) {
      _products
        ..clear()
        ..addAll(
          savedProducts.map(
            (item) => Product.fromJson(item as Map<String, dynamic>),
          ),
        );
    }
    if (savedMovements != null) {
      _movements
        ..clear()
        ..addAll(
          savedMovements.map(
            (item) => StockMovement.fromJson(item as Map<String, dynamic>),
          ),
        );
    }
    if (savedQueue != null) {
      _pendingOperations.addAll(savedQueue.cast<Map<String, dynamic>>());
    }

    _accessToken = await _sessionStorage.read(_tokenKey);
    _userId = preferences.getString(_userIdKey);
    _email = preferences.getString(_emailKey);
    _cacheOwnerId = preferences.getString(_cacheOwnerIdKey);
    _isInitialized = true;
    notifyListeners();

    if (savedProducts == null) await _persist();
    if (isAuthenticated) unawaited(synchronize());
  }

  Future<void> signIn(String email, String password) async {
    final result = await _backend.signIn(email.trim(), password);
    await _saveSession(result, email.trim());
    await synchronize();
  }

  Future<void> signUp(String email, String password) async {
    final result = await _backend.signUp(email.trim(), password);
    if (result['access_token'] is! String || result['user'] is! Map) {
      _statusMessage =
          'Akun dibuat. Periksa email untuk konfirmasi, lalu masuk.';
      notifyListeners();
      return;
    }
    await _saveSession(result, email.trim());
    await synchronize();
  }

  Future<void> _saveSession(Map<String, dynamic> result, String email) async {
    final user = result['user'] as Map<String, dynamic>;
    final incomingUserId = user['id'] as String?;
    if (incomingUserId == null) {
      throw const BackendException(
        'Server tidak mengembalikan identitas akun.',
        BackendFailure.rejected,
      );
    }
    if (_pendingOperations.any(
      (operation) =>
          operation['ownerId'] != null &&
          operation['ownerId'] != incomingUserId,
    )) {
      throw const BackendException(
        'Perubahan offline tersimpan untuk akun lain. Masuk dengan akun asal untuk menyinkronkannya.',
        BackendFailure.rejected,
      );
    }
    if (_cacheOwnerId != null && _cacheOwnerId != incomingUserId) {
      _products.clear();
      _movements.clear();
    }
    _accessToken = result['access_token'] as String;
    _userId = incomingUserId;
    _cacheOwnerId = incomingUserId;
    _email = email;
    await _sessionStorage.write(_tokenKey, _accessToken!);
    final preferences = await SharedPreferences.getInstance();
    if (_userId != null) await preferences.setString(_userIdKey, _userId!);
    await preferences.setString(_cacheOwnerIdKey, incomingUserId);
    await preferences.setString(_emailKey, email);
    await _persist();
    _statusMessage = 'Berhasil masuk.';
    notifyListeners();
  }

  Future<void> signOut() async {
    await _sessionStorage.delete(_tokenKey);
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_userIdKey);
    await preferences.remove(_emailKey);
    _accessToken = null;
    _userId = null;
    _email = null;
    _statusMessage = null;
    notifyListeners();
  }

  Future<void> synchronize() async {
    final token = _accessToken;
    final userId = _userId;
    if (token == null || userId == null) return;
    if (_isSyncing) {
      _syncRequested = true;
      return;
    }
    _isSyncing = true;
    _syncRequested = false;
    _statusMessage = null;
    notifyListeners();
    try {
      var remoteProducts = await _backend.fetchProducts(token);
      if (remoteProducts.isEmpty &&
          _pendingOperations.isEmpty &&
          _products.isNotEmpty) {
        _pendingOperations.addAll(
          _products.map(
            (product) => {
              'type': 'save',
              'ownerId': userId,
              'product': product.toJson(),
            },
          ),
        );
        await _persist();
      }

      while (_pendingOperations.isNotEmpty) {
        final operation = _pendingOperations.first;
        if (operation['ownerId'] != null && operation['ownerId'] != userId) {
          throw const BackendException(
            'Perubahan offline tersimpan untuk akun lain. Masuk dengan akun asal untuk menyinkronkannya.',
            BackendFailure.rejected,
          );
        }
        operation['ownerId'] ??= userId;
        if (operation['type'] == 'delete') {
          await _backend.deleteProduct(token, operation['id'] as String);
        } else {
          await _backend.saveProduct(
            token,
            userId,
            operation['product'] as Map<String, Object?>,
          );
        }
        _pendingOperations.removeAt(0);
        await _persist();
      }

      if (_pendingOperations.isEmpty) {
        remoteProducts = await _backend.fetchProducts(token);
      }
      final parsedProducts = remoteProducts
          .map(_productFromBackend)
          .toList(growable: false);
      _products
        ..clear()
        ..addAll(parsedProducts);
      await _persist();
      _statusMessage = 'Data inventaris berhasil disinkronkan.';
    } on BackendException catch (error) {
      _statusMessage = error.message;
      if (error.kind == BackendFailure.expiredSession) {
        await signOut();
        _statusMessage = error.message;
      }
    } catch (error) {
      _statusMessage = 'Gagal menyimpan data lokal: $error';
    } finally {
      _isSyncing = false;
      notifyListeners();
      if (_syncRequested) {
        _syncRequested = false;
        unawaited(synchronize());
      }
    }
  }

  Product _productFromBackend(Map<String, dynamic> row) {
    final category = ProductCategory.values.where(
      (value) => value.name == row['category'],
    );
    if (category.isEmpty) {
      throw const BackendException(
        'Server mengirim kategori produk yang tidak dikenal.',
        BackendFailure.rejected,
      );
    }
    try {
      return Product(
        id: row['id'] as String,
        sku: row['sku'] as String,
        name: row['name'] as String,
        category: category.first,
        unit: row['unit'] as String,
        stock: (row['stock'] as num).toInt(),
        minStock: (row['min_stock'] as num).toInt(),
        buyPrice: (row['buy_price'] as num).toInt(),
        sellPrice: (row['sell_price'] as num).toInt(),
        supplier: row['supplier'] as String? ?? '',
        expiryDate: row['expiry_date'] == null
            ? null
            : DateTime.parse(row['expiry_date'] as String),
      );
    } on TypeError {
      throw const BackendException(
        'Server mengirim format produk yang tidak valid.',
        BackendFailure.rejected,
      );
    } on FormatException {
      throw const BackendException(
        'Server mengirim tanggal kadaluarsa yang tidak valid.',
        BackendFailure.rejected,
      );
    }
  }

  void _queueProduct(Product product) {
    _pendingOperations.add({
      'type': 'save',
      'ownerId': _userId,
      'product': product.toJson(),
    });
    unawaited(_persistAndSync());
  }

  Future<void> _persistAndSync() async {
    try {
      await _persist();
      if (isAuthenticated) await synchronize();
    } catch (error) {
      _statusMessage = 'Gagal menyimpan data lokal: $error';
      notifyListeners();
    }
  }

  Future<void> _persist() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _stateKey,
      jsonEncode({
        'products': _products.map((product) => product.toJson()).toList(),
        'movements': _movements.map((movement) => movement.toJson()).toList(),
        'queue': _pendingOperations,
      }),
    );
  }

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
    String? photoBase64,
  }) {
    final id = 'prd-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}';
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
      photoBase64: photoBase64,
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
    _queueProduct(product);
    return product;
  }

  void updateProduct(Product updated) {
    final index = _products.indexWhere((p) => p.id == updated.id);
    if (index == -1) return;
    _products[index] = updated;
    notifyListeners();
    _queueProduct(updated);
  }

  void deleteProduct(String id) {
    _products.removeWhere((p) => p.id == id);
    _pendingOperations.add({'type': 'delete', 'ownerId': _userId, 'id': id});
    unawaited(_persistAndSync());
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
    _queueProduct(_products[index]);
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
