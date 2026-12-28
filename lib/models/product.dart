import 'dart:convert';

/// One ProductTable record. BarcodeNo serves as the unique primary key.
class Product {
  final String barcodeNo;
  final String productName;
  final String category;
  final double unitPrice;
  final int taxRate;
  final double price;
  final int? stockInfo;

  const Product({
    required this.barcodeNo,
    required this.productName,
    required this.category,
    required this.unitPrice,
    required this.taxRate,
    required this.price,
    this.stockInfo,
  });

  /// Selling price (including VAT), rounded to 2 decimal places.
  static double calculatePrice(double unitPrice, int taxRate) =>
      (unitPrice * (1 + taxRate / 100) * 100).roundToDouble() / 100;

  factory Product.create({
    required String barcodeNo,
    required String productName,
    required String category,
    required double unitPrice,
    required int taxRate,
    int? stockInfo,
  }) {
    return Product(
      barcodeNo: barcodeNo.trim(),
      productName: productName.trim(),
      category: category.trim(),
      unitPrice: unitPrice,
      taxRate: taxRate,
      price: calculatePrice(unitPrice, taxRate),
      stockInfo: stockInfo,
    );
  }

  Map<String, dynamic> toMap() => {
        'BarcodeNo': barcodeNo,
        'ProductName': productName,
        'Category': category,
        'UnitPrice': unitPrice,
        'TaxRate': taxRate,
        'Price': price,
        'StockInfo': stockInfo,
      };

  String toJson() => jsonEncode(toMap());

  factory Product.fromMap(Map<String, dynamic> json) => Product(
        barcodeNo: json['BarcodeNo'] as String,
        productName: json['ProductName'] as String,
        category: json['Category'] as String,
        unitPrice: (json['UnitPrice'] as num).toDouble(),
        taxRate: (json['TaxRate'] as num).toInt(),
        price: (json['Price'] as num).toDouble(),
        stockInfo: (json['StockInfo'] as num?)?.toInt(),
      );

  factory Product.fromJson(String source) =>
      Product.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
