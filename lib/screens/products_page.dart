
import 'package:flutter/material.dart';

import '../product_store.dart';

const productBlue = Color(0xFF4568F5);

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final searchController = TextEditingController();

  List<Product> get products => ProductStore.products;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Product> get filteredProducts {
    final query = searchController.text.toLowerCase();

    return products.where((product) {
      return product.name.toLowerCase().contains(query) ||
          product.sku.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
    }).toList();
  }

  String formatPrice(double price) {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    )}';
  }

  void showProductDialog({Product? product}) {
    final isEditing = product != null;

    final nameController =
        TextEditingController(text: product?.name ?? '');
    final skuController =
        TextEditingController(text: product?.sku ?? '');
    final priceController = TextEditingController(
      text: product == null ? '' : product.price.toStringAsFixed(0),
    );
    final stockController =
        TextEditingController(text: product?.stock.toString() ?? '');

    String category = product?.category ?? 'Electronics';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                isEditing ? 'Edit Product' : 'Add New Product',
              ),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _field(nameController, 'Product Name'),
                      const SizedBox(height: 14),
                      _field(skuController, 'SKU'),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: category,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          'Electronics',
                          'Accessories',
                          'Fashion',
                          'Other',
                        ].map((value) {
                          return DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      _field(priceController, 'Price', number: true),
                      const SizedBox(height: 14),
                      _field(stockController, 'Stock', number: true),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final sku = skuController.text.trim();
                    final price = double.tryParse(priceController.text);
                    final stock = int.tryParse(stockController.text);

                    if (name.isEmpty ||
                        sku.isEmpty ||
                        price == null ||
                        stock == null ||
                        price < 0 ||
                        stock < 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please enter valid product details.',
                          ),
                        ),
                      );
                      return;
                    }

                    if (isEditing) {
                      ProductStore.updateProduct(
                        product: product,
                        name: name,
                        sku: sku,
                        category: category,
                        price: price,
                        stock: stock,
                      );
                    } else {
                      ProductStore.addProduct(
                        Product(
                          name: name,
                          sku: sku,
                          category: category,
                          price: price,
                          stock: stock,
                        ),
                      );
                    }

                    Navigator.pop(dialogContext);
                  },
                  child: Text(
                    isEditing ? 'Save Changes' : 'Add Product',
                  ),
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      nameController.dispose();
      skuController.dispose();
      priceController.dispose();
      stockController.dispose();
    });
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    bool number = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }

  void deleteProduct(Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text(
          'Are you sure you want to delete ${product.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () {
              ProductStore.deleteProduct(product);
              Navigator.pop(dialogContext);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProductStore.revision,
      builder: (context, revision, child) {
        final items = filteredProducts;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Products',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172033),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Manage your products and inventory.',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => showProductDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Product'),
                    style: FilledButton.styleFrom(
                      backgroundColor: productBlue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search products, SKU, category...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFEEEEF2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Product List (${items.length})',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(
                          const Color(0xFFF7F8FC),
                        ),
                        columns: const [
                          DataColumn(label: Text('Product Name')),
                          DataColumn(label: Text('SKU')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Price')),
                          DataColumn(label: Text('Stock')),
                          DataColumn(label: Text('Actions')),
                        ],
                        rows: items.map((product) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(Text(product.sku)),
                              DataCell(Text(product.category)),
                              DataCell(Text(formatPrice(product.price))),
                              DataCell(
                                Text(
                                  '${product.stock}',
                                  style: TextStyle(
                                    color: product.stock < 10
                                        ? Colors.red
                                        : Colors.green,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit',
                                      onPressed: () =>
                                          showProductDialog(product: product),
                                      icon: const Icon(
                                        Icons.edit_outlined,
                                        color: productBlue,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      onPressed: () => deleteProduct(product),
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('No products found.'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
