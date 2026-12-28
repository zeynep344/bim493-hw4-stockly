import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../models/product.dart';

/// Data access layer. Hive is a local key-value database, where the key is
/// the product barcode. Each record stores the full ProductTable as JSON.
class ProductRepository {
  ProductRepository(this._box);

  final Box<String> _box;

  List<Product> getAll() {
    final products = _box.values.map(Product.fromJson).toList();
    products.sort((a, b) => a.productName.toLowerCase()
        .compareTo(b.productName.toLowerCase()));
    return products;
  }

  Product? getByBarcode(String barcode) {
    final raw = _box.get(barcode);
    return raw == null ? null : Product.fromJson(raw);
  }

  bool exists(String barcode) => _box.containsKey(barcode);

  Future<void> insert(Product product) async {
    if (exists(product.barcodeNo)) {
      throw StateError('This barcode already exists.');
    }
    await _box.put(product.barcodeNo, product.toJson());
  }

  Future<void> update(Product product) async {
    if (!exists(product.barcodeNo)) {
      throw StateError('Product not found.');
    }
    await _box.put(product.barcodeNo, product.toJson());
  }

  Future<void> delete(String barcode) async {
    if (!exists(barcode)) {
      throw StateError('Product not found.');
    }
    await _box.delete(barcode);
  }
}
