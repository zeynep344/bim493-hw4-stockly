import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductForm extends StatefulWidget {
  const ProductForm({super.key, this.existing, this.prefilledBarcode});

  final Product? existing;
  final String? prefilledBarcode;

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _barcode;
  late final TextEditingController _name;
  late final TextEditingController _category;
  late final TextEditingController _unitPrice;
  late final TextEditingController _taxRate;
  late final TextEditingController _stock;

  @override
  void initState() {
    super.initState();
    final p = widget.existing;
    _barcode = TextEditingController(text: p?.barcodeNo ?? widget.prefilledBarcode ?? '');
    _name = TextEditingController(text: p?.productName ?? '');
    _category = TextEditingController(text: p?.category ?? '');
    _unitPrice = TextEditingController(text: p?.unitPrice.toString() ?? '');
    _taxRate = TextEditingController(text: p?.taxRate.toString() ?? '');
    _stock = TextEditingController(text: p?.stockInfo?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final c in [_barcode, _name, _category, _unitPrice, _taxRate, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required.' : null;

  void _save() {
    if (!_key.currentState!.validate()) return;
    final price = double.parse(_unitPrice.text.trim().replaceAll(',', '.'));
    final tax = int.parse(_taxRate.text.trim());
    final stockText = _stock.text.trim();
    final stock = stockText.isEmpty ? null : int.parse(stockText);
    Navigator.of(context).pop(Product.create(
      barcodeNo: _barcode.text,
      productName: _name.text,
      category: _category.text,
      unitPrice: price,
      taxRate: tax,
      stockInfo: stock,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    final width = MediaQuery.sizeOf(context).width;
    return AlertDialog(
      title: Text(editing ? 'Edit product' : 'Add new product'),
      content: SizedBox(
        width: width < 520 ? width : 450,
        child: SingleChildScrollView(
          child: Form(
            key: _key,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _barcode,
                  enabled: !editing,
                  decoration: const InputDecoration(labelText: 'Barcode number *', prefixIcon: Icon(Icons.qr_code), border: OutlineInputBorder()),
                  validator: (v) {
                    if (_required(v) != null) return _required(v);
                    return RegExp(r'^\d+$').hasMatch(v!.trim())
                        ? null : 'Barcode must contain digits only.';
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Product name *', border: OutlineInputBorder()),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _category,
                  decoration: const InputDecoration(labelText: 'Category *', border: OutlineInputBorder()),
                  validator: _required,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _unitPrice,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Unit price *', suffixText: 'TL', border: OutlineInputBorder()),
                  validator: (v) {
                    final value = double.tryParse((v ?? '').trim().replaceAll(',', '.'));
                    if (value == null || !value.isFinite) return 'Enter a valid price.';
                    return value < 0 ? 'Price cannot be negative.' : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _taxRate,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Tax rate *', suffixText: '%', border: OutlineInputBorder()),
                  validator: (v) {
                    final rate = int.tryParse((v ?? '').trim());
                    if (rate == null || rate < 0 || rate > 100) {
                      return 'Enter a whole number from 0 to 100.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _stock,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Stock (optional)', border: OutlineInputBorder(), helperText: 'Leave blank if stock is unknown.'),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return null;
                    final stock = int.tryParse(v!.trim());
                    return stock == null || stock < 0 ? 'Stock must be a non-negative integer.' : null;
                  },
                ),
                const SizedBox(height: 12),
                const Text('Final price is calculated automatically from unit price and tax.', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton.icon(onPressed: _save, icon: const Icon(Icons.save_outlined), label: const Text('Save')),
      ],
    );
  }
}
