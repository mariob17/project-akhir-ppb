enum ProductCategory {
  makanan('Makanan'),
  minuman('Minuman'),
  sembako('Sembako'),
  kebersihan('Kebersihan'),
  rumahTangga('Rumah Tangga'),
  lainnya('Lainnya');

  const ProductCategory(this.label);
  final String label;
}

enum StockStatus {
  aman('Aman'),
  menipis('Menipis'),
  habis('Habis');

  const StockStatus(this.label);
  final String label;
}

enum MovementType {
  masuk('Stok Masuk'),
  keluar('Stok Keluar');

  const MovementType(this.label);
  final String label;
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unit,
    required this.stock,
    required this.minStock,
    required this.buyPrice,
    required this.sellPrice,
    this.supplier = '',
    this.expiryDate,
  });

  final String id;
  final String sku;
  final String name;
  final ProductCategory category;
  final String unit;
  final int stock;
  final int minStock;
  final int buyPrice;
  final int sellPrice;
  final String supplier;
  final DateTime? expiryDate;

  StockStatus get status {
    if (stock <= 0) return StockStatus.habis;
    if (stock <= minStock) return StockStatus.menipis;
    return StockStatus.aman;
  }

  int get stockValue => stock * buyPrice;

  int get margin => sellPrice - buyPrice;

  bool isExpiringSoon([DateTime? referenceDate]) {
    final expiry = expiryDate;
    if (expiry == null) return false;
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final limit = today.add(const Duration(days: 30));
    return !expiry.isAfter(limit);
  }

  Product copyWith({
    String? id,
    String? sku,
    String? name,
    ProductCategory? category,
    String? unit,
    int? stock,
    int? minStock,
    int? buyPrice,
    int? sellPrice,
    String? supplier,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
  }) {
    return Product(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      buyPrice: buyPrice ?? this.buyPrice,
      sellPrice: sellPrice ?? this.sellPrice,
      supplier: supplier ?? this.supplier,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
    );
  }
}

class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.type,
    required this.quantity,
    required this.note,
    required this.timestamp,
  });

  final String id;
  final String productId;
  final String productName;
  final MovementType type;
  final int quantity;
  final String note;
  final DateTime timestamp;
}
