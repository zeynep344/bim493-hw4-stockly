import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:provider/provider.dart';

import 'controllers/product_controller.dart';
import 'data/product_repository.dart';
import 'models/product.dart';
import 'screens/product_form.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final productsBox = await Hive.openBox<String>('products');
  runApp(
    ChangeNotifierProvider(
      create: (_) => ProductController(ProductRepository(productsBox)),
      child: const BarcodeManagerApp(),
    ),
  );
}

class BarcodeManagerApp extends StatelessWidget {
  const BarcodeManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stockly | Barcode Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF15243A),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        ),
      ),
      home: const ProductHomePage(),
    );
  }
}

class ProductHomePage extends StatefulWidget {
  const ProductHomePage({super.key});

  @override
  State<ProductHomePage> createState() => _ProductHomePageState();
}

class _ProductHomePageState extends State<ProductHomePage> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _notify(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: isError ? const Color(0xFFBE123C) : const Color(0xFF14532D),
      ),
    );
  }

  Future<void> _searchProduct() async {
    final barcode = _search.text.trim();
    if (barcode.isEmpty) {
      _notify('Please enter a barcode number.', isError: true);
      return;
    }
    if (!RegExp(r'^\d+$').hasMatch(barcode)) {
      _notify('Barcode must contain digits only.', isError: true);
      return;
    }
    final controller = context.read<ProductController>();
    final product = controller.find(barcode);
    if (product != null) {
      controller.showProduct(barcode);
      _notify('Product found: ${product.productName}');
      return;
    }
    final add = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Product not found'),
        content: const Text('Product not found. Would you like to add a new product?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Add product')),
        ],
      ),
    );
    if (!mounted || add != true) return;
    await _openForm(prefilledBarcode: barcode);
  }

  Future<void> _openForm({Product? existing, String? prefilledBarcode}) async {
    final product = await showDialog<Product>(
      context: context,
      builder: (context) => ProductForm(
        existing: existing,
        prefilledBarcode: prefilledBarcode,
      ),
    );
    if (!mounted || product == null) return;
    try {
      final controller = context.read<ProductController>();
      if (existing == null) {
        await controller.add(product);
        if (!mounted) return;
        _notify('Product added successfully.');
      } else {
        await controller.edit(product);
        if (!mounted) return;
        _notify('Product updated successfully.');
      }
    } on StateError catch (error) {
      if (mounted) _notify(error.message.toString(), isError: true);
    } catch (error) {
      if (mounted) _notify('Could not save product: $error', isError: true);
    }
  }

  Future<void> _deleteProduct(Product product) async {
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text('Permanently delete "${product.productName}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFBE123C)),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || delete != true) return;
    try {
      await context.read<ProductController>().remove(product.barcodeNo);
      if (mounted) _notify('Product deleted.');
    } catch (error) {
      if (mounted) _notify('Could not delete product: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ProductController>();
    final products = store.visibleProducts;
    final hasFilter = store.selectedBarcode != null;
    final allCount = store.products.length;
    final stockCount = store.products.fold<int>(0, (sum, product) => sum + (product.stockInfo ?? 0));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.inventory_2_rounded, color: Color(0xFF2563EB)),
            SizedBox(width: 11),
            Flexible(child: Text('Stockly', style: TextStyle(fontWeight: FontWeight.w800))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Add product'),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Product inventory',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 26, color: Color(0xFF17233B)),
                ),
                const SizedBox(height: 4),
                const Text('Quick barcode lookup and local stock management',
                    style: TextStyle(color: Color(0xFF64748B))),
                const SizedBox(height: 17),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final narrow = constraints.maxWidth < 590;
                    final searchField = TextField(
                      controller: _search,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _searchProduct(),
                      decoration: const InputDecoration(
                        hintText: 'Enter barcode number',
                        prefixIcon: Icon(Icons.qr_code_scanner_rounded),
                      ),
                    );
                    final searchButton = FilledButton.icon(
                      onPressed: _searchProduct,
                      icon: const Icon(Icons.search),
                      label: const Text('Search'),
                      style: FilledButton.styleFrom(padding: const EdgeInsets.all(19)),
                    );
                    return narrow
                        ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                            searchField, const SizedBox(height: 10), searchButton,
                          ])
                        : Row(children: [
                            Expanded(child: searchField),
                            const SizedBox(width: 12),
                            searchButton,
                          ]);
                  },
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Chip(avatar: const Icon(Icons.widgets_outlined, size: 17), label: Text('$allCount products')),
                    Chip(avatar: const Icon(Icons.inventory_outlined, size: 17), label: Text('$stockCount known stock units')),
                    if (hasFilter)
                      InputChip(
                        label: Text('Barcode: ${store.selectedBarcode}'),
                        onDeleted: () { _search.clear(); store.showAll(); },
                        deleteIcon: const Icon(Icons.close, size: 16),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.inventory_2_outlined, size: 64, color: Color(0xFF94A3B8)),
                              const SizedBox(height: 12),
                              Text(hasFilter ? 'No matching product.' : 'No products yet.',
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 8),
                              Text(hasFilter ? 'Clear the barcode filter.' : 'Add your first product to get started.',
                                  style: const TextStyle(color: Color(0xFF64748B))),
                            ],
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 970
                                ? 3
                                : constraints.maxWidth >= 620 ? 2 : 1;
                            return GridView.builder(
                              padding: const EdgeInsets.only(bottom: 14),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: columns,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                mainAxisExtent: 248,
                              ),
                              itemCount: products.length,
                              itemBuilder: (context, index) {
                                final product = products[index];
                                return ProductCard(
                                  product: product,
                                  onEdit: () => _openForm(existing: product),
                                  onDelete: () => _deleteProduct(product),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onEdit, required this.onDelete});

  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF2563EB)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(product.productName, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                Text(product.category, style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
              ])),
            ]),
            const SizedBox(height: 15),
            _line('Barcode', product.barcodeNo),
            _line('Unit price', '${product.unitPrice.toStringAsFixed(2)} TL'),
            _line('Tax rate', '${product.taxRate}%'),
            _line('Stock', product.stockInfo?.toString() ?? 'Not specified'),
            const Spacer(),
            const Divider(height: 12),
            Row(children: [
              Expanded(child: Text('${product.price.toStringAsFixed(2)} TL',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1D4ED8)))),
              IconButton.outlined(
                tooltip: 'Edit', onPressed: onEdit, icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              const SizedBox(width: 7),
              IconButton.outlined(
                tooltip: 'Delete', onPressed: onDelete, icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFBE123C)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
        Expanded(child: Text(value, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
