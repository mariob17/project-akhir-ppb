import 'dart:convert';

import 'package:http/http.dart' as http;

class BackendException implements Exception {
  const BackendException(this.message, this.kind);

  final String message;
  final BackendFailure kind;

  @override
  String toString() => message;
}

enum BackendFailure { configuration, network, expiredSession, rejected }

class MiniStokBackend {
  MiniStokBackend({
    http.Client? client,
    String? url,
    String? anonKey,
  }) : _client = client ?? http.Client(),
       _url = (url ?? const String.fromEnvironment('SUPABASE_URL')).replaceAll(
         RegExp(r'/$'),
         '',
       ),
       _anonKey = anonKey ?? const String.fromEnvironment('SUPABASE_ANON_KEY');

  final http.Client _client;
  final String _url;
  final String _anonKey;

  bool get isConfigured => _url.isNotEmpty && _anonKey.isNotEmpty;

  Future<Map<String, dynamic>> signIn(String email, String password) =>
      _authRequest('token?grant_type=password', {
        'email': email,
        'password': password,
      });

  Future<Map<String, dynamic>> signUp(String email, String password) =>
      _authRequest('signup', {'email': email, 'password': password});

  Future<void> deleteProduct(String token, String id) async {
    await _request(
      'DELETE',
      'rest/v1/products?id=eq.${Uri.encodeComponent(id)}',
      token: token,
    );
  }

  Future<void> saveProduct(
    String token,
    String userId,
    Map<String, Object?> product,
  ) async {
    await _request(
      'POST',
      'rest/v1/products?on_conflict=id',
      token: token,
      body: {
        'id': product['id'],
        'user_id': userId,
        'sku': product['sku'],
        'name': product['name'],
        'category': product['category'],
        'unit': product['unit'],
        'stock': product['stock'],
        'min_stock': product['minStock'],
        'buy_price': product['buyPrice'],
        'sell_price': product['sellPrice'],
        'supplier': product['supplier'],
        'expiry_date': product['expiryDate'],
      },
      prefer: 'resolution=merge-duplicates',
    );
  }

  Future<List<Map<String, dynamic>>> fetchProducts(String token) async {
    final response = await _request(
      'GET',
      'rest/v1/products?select=*&order=name.asc',
      token: token,
    );
    return (jsonDecode(response.body) as List<dynamic>)
        .cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _authRequest(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _send(
      'POST',
      'auth/v1/$path',
      body: body,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _failure(response);
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<http.Response> _request(
    String method,
    String path, {
    required String token,
    Object? body,
    String? prefer,
  }) async {
    final response = await _send(
      method,
      path,
      token: token,
      body: body,
      prefer: prefer,
    );
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const BackendException(
        'Sesi berakhir. Silakan masuk kembali.',
        BackendFailure.expiredSession,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _failure(response);
    }
    return response;
  }

  Future<http.Response> _send(
    String method,
    String path, {
    String? token,
    Object? body,
    String? prefer,
  }) async {
    if (!isConfigured) {
      throw const BackendException(
        'Backend belum dikonfigurasi. Isi SUPABASE_URL dan SUPABASE_ANON_KEY.',
        BackendFailure.configuration,
      );
    }
    try {
      return await _client
          .send(
            http.Request(method, Uri.parse('$_url/$path'))
              ..headers.addAll({
                'apikey': _anonKey,
                if (token != null) 'Authorization': 'Bearer $token',
                if (body != null) 'Content-Type': 'application/json',
                'Prefer': ?prefer,
              })
              ..body = body == null ? '' : jsonEncode(body),
          )
          .then(http.Response.fromStream);
    } on BackendException {
      rethrow;
    } on Exception catch (error) {
      throw BackendException(
        'Tidak dapat terhubung ke server: $error',
        BackendFailure.network,
      );
    }
  }

  BackendException _failure(http.Response response) {
    var message = 'Server menolak permintaan (${response.statusCode}).';
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      message = (body['msg'] ?? body['message'] ?? body['error_description'])
              as String? ??
          message;
    } on FormatException {
      // Some gateways return an empty or non-JSON error body.
    }
    return BackendException(message, BackendFailure.rejected);
  }

  void close() => _client.close();
}
