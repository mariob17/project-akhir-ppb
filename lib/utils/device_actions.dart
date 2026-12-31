import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../data/inventory_store.dart';

Future<void> shareInventory(BuildContext context, InventoryStore store) async {
  try {
    final json = const JsonEncoder.withIndent('  ').convert({
      'products': store.products.map((product) => product.toJson()).toList(),
      'movements': store.movements
          .map((movement) => movement.toJson())
          .toList(),
      'exportedAt': DateTime.now().toIso8601String(),
    });
    await Share.shareXFiles([
      XFile.fromData(
        utf8.encode(json),
        mimeType: 'application/json',
        name: 'ministok-inventaris.json',
      ),
    ], subject: 'Ekspor inventaris MiniStok');
  } on Exception catch (error) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Ekspor tidak tersedia di perangkat ini: $error')),
    );
  }
}
