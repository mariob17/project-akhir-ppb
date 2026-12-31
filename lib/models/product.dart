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
    this.photoBase64,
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
  final String? photoBase64;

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
    String? photoBase64,
    bool clearExpiryDate = false,
    bool clearPhoto = false,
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
      photoBase64: clearPhoto ? null : (photoBase64 ?? this.photoBase64),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'sku': sku,
    'name': name,
    'category': category.name,
    'unit': unit,
    'stock': stock,
    'minStock': minStock,
    'buyPrice': buyPrice,
    'sellPrice': sellPrice,
    'supplier': supplier,
    'expiryDate': expiryDate?.toIso8601String(),
    'photoBase64': photoBase64,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    sku: json['sku'] as String,
    name: json['name'] as String,
    category: ProductCategory.values.firstWhere(
      (value) => value.name == json['category'],
    ),
    unit: json['unit'] as String,
    stock: (json['stock'] as num).toInt(),
    minStock: (json['minStock'] as num).toInt(),
    buyPrice: (json['buyPrice'] as num).toInt(),
    sellPrice: (json['sellPrice'] as num).toInt(),
    supplier: json['supplier'] as String? ?? '',
    expiryDate: json['expiryDate'] == null
        ? null
        : DateTime.parse(json['expiryDate'] as String),
    photoBase64: json['photoBase64'] as String?,
  );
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

  Map<String, Object?> toJson() => {
    'id': id,
    'productId': productId,
    'productName': productName,
    'type': type.name,
    'quantity': quantity,
    'note': note,
    'timestamp': timestamp.toIso8601String(),
  };

  factory StockMovement.fromJson(Map<String, dynamic> json) => StockMovement(
    id: json['id'] as String,
    productId: json['productId'] as String,
    productName: json['productName'] as String,
    type: MovementType.values.firstWhere((value) => value.name == json['type']),
    quantity: (json['quantity'] as num).toInt(),
    note: json['note'] as String,
    timestamp: DateTime.parse(json['timestamp'] as String),
  );
}
