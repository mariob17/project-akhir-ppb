import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ministok/data/inventory_store.dart';
import 'package:ministok/data/ministok_backend.dart';
import 'package:ministok/data/session_storage.dart';
import 'package:ministok/models/product.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemorySessionStorage implements SessionStorage {
  @override
  Future<String?> read(String key) async => 'test-token';

  @override
  Future<void> write(String key, String value) async {}

  @override
  Future<void> delete(String key) async {}
}

void main() {
  test(
    'backend reports offline, expired session and rejected data distinctly',
    () async {
      final offline = MiniStokBackend(
        client: MockClient((_) async => throw SocketException('offline')),
        url: 'https://example.test',
        anonKey: 'public-key',
      );
      await expectLater(
        offline.fetchProducts('token'),
        throwsA(
          isA<BackendException>().having(
            (error) => error.kind,
            'kind',
            BackendFailure.network,
          ),
        ),
      );
      offline.close();

      final expired = MiniStokBackend(
        client: MockClient(
          (_) async => http.Response('{"message":"expired"}', 401),
        ),
        url: 'https://example.test',
        anonKey: 'public-key',
      );
      await expectLater(
        expired.fetchProducts('token'),
        throwsA(
          isA<BackendException>().having(
            (error) => error.kind,
            'kind',
            BackendFailure.expiredSession,
          ),
        ),
      );
      expired.close();

      final rejected = MiniStokBackend(
        client: MockClient(
          (_) async => http.Response('{"message":"forbidden"}', 403),
        ),
        url: 'https://example.test',
        anonKey: 'public-key',
      );
      await expectLater(
        rejected.fetchProducts('token'),
        throwsA(
          isA<BackendException>().having(
            (error) => error.kind,
            'kind',
            BackendFailure.rejected,
          ),
        ),
      );
      rejected.close();
    },
  );

  test('cached products and offline edits survive network failure', () async {
    final cachedProduct = Product(
      id: 'cached-1',
      sku: 'CACHE-1',
      name: 'Produk cache',
      category: ProductCategory.sembako,
      unit: 'pcs',
      stock: 5,
      minStock: 2,
      buyPrice: 1000,
      sellPrice: 1500,
    );
    SharedPreferences.setMockInitialValues({
      'ministok_state': jsonEncode({
        'products': [cachedProduct.toJson()],
        'movements': [],
        'queue': [],
      }),
      'ministok_user_id': 'user-1',
      'ministok_cache_owner_id': 'user-1',
    });
    final backend = MiniStokBackend(
      client: MockClient((_) async => throw SocketException('offline')),
      url: 'https://example.test',
      anonKey: 'public-key',
    );
    final store = InventoryStore(
      backend: backend,
      sessionStorage: _MemorySessionStorage(),
    );
    addTearDown(() {
      store.close();
      store.dispose();
    });

    await store.initialize();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(store.products.single.name, 'Produk cache');
    expect(store.statusMessage, contains('Tidak dapat terhubung'));

    expect(
      store.adjustStock(
        productId: 'cached-1',
        type: MovementType.masuk,
        quantity: 2,
      ),
      isNull,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final preferences = await SharedPreferences.getInstance();
    final savedState = jsonDecode(
      preferences.getString('ministok_state')!,
    ) as Map<String, dynamic>;
    expect((savedState['products'] as List).single['stock'], 7);
    expect(savedState['queue'], hasLength(1));
  });
}
