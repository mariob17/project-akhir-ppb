import 'package:flutter_test/flutter_test.dart';
import 'package:ministok/data/inventory_store.dart';
import 'package:ministok/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product product({
  String id = 'test-1',
  int stock = 5,
  int minStock = 5,
  DateTime? expiryDate,
}) => Product(
  id: id,
  sku: 'TEST-1',
  name: 'Produk Uji',
  category: ProductCategory.makanan,
  unit: 'pcs',
  stock: stock,
  minStock: minStock,
  buyPrice: 1000,
  sellPrice: 1500,
  expiryDate: expiryDate,
  photoBase64: 'ZGF0YQ==',
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('stock status distinguishes empty, low and safe levels', () {
    expect(product(stock: 0).status, StockStatus.habis);
    expect(product(stock: 5).status, StockStatus.menipis);
    expect(product(stock: 6).status, StockStatus.aman);
  });

  test('expiry warning includes the 30-day boundary only', () {
    final date = DateTime(2026, 12, 31);
    expect(
      product(expiryDate: date.add(const Duration(days: 30)))
          .isExpiringSoon(date),
      isTrue,
    );
    expect(
      product(expiryDate: date.add(const Duration(days: 31)))
          .isExpiringSoon(date),
      isFalse,
    );
  });

  test('product serialization keeps optional expiry and photo data', () {
    final original = product(expiryDate: DateTime(2027, 1, 15));
    final restored = Product.fromJson(original.toJson());
    expect(restored.expiryDate, original.expiryDate);
    expect(restored.photoBase64, original.photoBase64);
    expect(restored.status, original.status);
  });

  test('invalid and excessive stock-out changes are rejected unchanged', () {
    final store = InventoryStore();
    addTearDown(() {
      store.close();
      store.dispose();
    });

    expect(
      store.adjustStock(
        productId: 'prd-1',
        type: MovementType.masuk,
        quantity: 0,
      ),
      isNotNull,
    );
    expect(
      store.adjustStock(
        productId: 'prd-1',
        type: MovementType.keluar,
        quantity: 15,
      ),
      isNotNull,
    );
    expect(store.getById('prd-1')!.stock, 14);
    expect(store.movementsForProduct('prd-1'), isEmpty);
  });

  test('valid stock movements update stock and add a movement record', () {
    final store = InventoryStore();
    addTearDown(() {
      store.close();
      store.dispose();
    });

    expect(
      store.adjustStock(
        productId: 'prd-1',
        type: MovementType.masuk,
        quantity: 3,
      ),
      isNull,
    );
    expect(store.getById('prd-1')!.stock, 17);
    expect(store.movementsForProduct('prd-1').first.quantity, 3);
    expect(store.movementsForProduct('prd-1').first.type, MovementType.masuk);
  });
}
