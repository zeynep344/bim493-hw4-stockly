import 'package:flutter_test/flutter_test.dart';
import 'package:bim493_hw4/models/product.dart';

void main() {
  test('Price includes tax and is rounded to two decimals', () {
    expect(Product.calculatePrice(100, 20), 120.0);
    expect(Product.calculatePrice(19.99, 10), 21.99);
  });

  test('Nullable stock is supported', () {
    final product = Product.create(
      barcodeNo: '8691234567890',
      productName: 'Notebook',
      category: 'Stationery',
      unitPrice: 50,
      taxRate: 10,
    );
    expect(product.stockInfo, isNull);
    expect(product.price, 55);
  });

  test('Product JSON roundtrip keeps all database fields', () {
    final product = Product.create(
      barcodeNo: '8691234567890',
      productName: 'Coffee',
      category: 'Grocery',
      unitPrice: 80,
      taxRate: 20,
      stockInfo: 12,
    );
    final restored = Product.fromJson(product.toJson());
    expect(restored.barcodeNo, product.barcodeNo);
    expect(restored.productName, 'Coffee');
    expect(restored.stockInfo, 12);
    expect(restored.price, 96);
    expect(restored.toMap().keys, containsAll([
      'BarcodeNo','ProductName','Category','UnitPrice','TaxRate','Price','StockInfo',
    ]));
  });
}
