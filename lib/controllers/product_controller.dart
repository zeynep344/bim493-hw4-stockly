import 'package:flutter/foundation.dart';

import '../data/product_repository.dart';
import '../models/product.dart';

class ProductController extends ChangeNotifier {
  ProductController(this._repository) {
    refresh();
  }

  final ProductRepository _repository;
  List<Product> _products = [];
  String? _selectedBarcode;

  List<Product> get products => List.unmodifiable(_products);
  String? get selectedBarcode => _selectedBarcode;

  List<Product> get visibleProducts {
    if (_selectedBarcode == null) return products;
    return products.where((p) => p.barcodeNo == _selectedBarcode).toList();
  }

  Product? find(String barcode) => _repository.getByBarcode(barcode.trim());

  void showProduct(String barcode) {
    _selectedBarcode = barcode;
    notifyListeners();
  }

  void showAll() {
    _selectedBarcode = null;
    notifyListeners();
  }

  void refresh() {
    _products = _repository.getAll();
    if (_selectedBarcode != null &&
        !_products.any((p) => p.barcodeNo == _selectedBarcode)) {
      _selectedBarcode = null;
    }
    notifyListeners();
  }

  Future<void> add(Product product) async {
    await _repository.insert(product);
    refresh();
  }

  Future<void> edit(Product product) async {
    await _repository.update(product);
    refresh();
  }

  Future<void> remove(String barcode) async {
    await _repository.delete(barcode);
    refresh();
  }
}
