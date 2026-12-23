
import 'package:flutter/material.dart';
import '../product_store.dart';

const inventoryBlue = Color(0xFF4568F5);
const inventoryDark = Color(0xFF172033);

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  Product? selectedProduct;
  String movementType = 'Stock In';
  final quantityController = TextEditingController();

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void showMovementDialog(String type) {
    if (ProductStore.products.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a product first.')),
      );
      return;
    }

    selectedProduct = ProductStore.products.first;
    movementType = type;
    quantityController.clear();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(type),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Product>(
                      initialValue: selectedProduct,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select Product',
                        border: OutlineInputBorder(),
                      ),
                      items: ProductStore.products.map((product) {
                        return DropdownMenuItem(
                          value: product,
                          child: Text(
                            '${product.name} (${product.stock} available)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedProduct = value;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        hintText: 'Enter quantity',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (selectedProduct != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Current stock: ${selectedProduct!.stock}',
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        type == 'Stock In' ? Colors.green : inventoryBlue,
                  ),
                  onPressed: () {
                    final quantity =
                        int.tryParse(quantityController.text.trim());

                    if (selectedProduct == null ||
                        quantity == null ||
                        quantity <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Enter a valid quantity.'),
                        ),
                      );
                      return;
                    }

                    final success = ProductStore.adjustStock(
                      product: selectedProduct!,
                      type: type,
                      quantity: quantity,
                    );

                    if (!success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Insufficient stock for this operation.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$type completed successfully.'),
                      ),
                    );
                  },
                  child: Text(type),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Icon(icon, color: color, size: 22),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: inventoryDark,
            ),
          ),
        ],
      ),
    );
  }

  String dateLabel(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${two(date.day)}/${two(date.month)}/${date.year} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProductStore.revision,
      builder: (context, revision, child) {
        final products = ProductStore.products;
        final movements = ProductStore.movements;

        final totalUnits = products.fold<int>(
          0,
          (total, product) => total + product.stock,
        );

        final lowStock =
            products.where((product) => product.stock < 10).length;

        final stockIn = movements
            .where((movement) => movement.type == 'Stock In')
            .fold<int>(
              0,
              (total, movement) => total + movement.quantity,
            );

        final stockOut = movements
            .where((movement) => movement.type == 'Stock Out')
            .fold<int>(
              0,
              (total, movement) => total + movement.quantity,
            );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Inventory',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: inventoryDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Track stock levels and manage inventory movements.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),

              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 850
                      ? 4
                      : constraints.maxWidth > 500
                          ? 2
                          : 1;

                  final ratio = columns == 4
                      ? 1.5
                      : columns == 2
                          ? 2.0
                          : 3.2;

                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: ratio,
                    children: [
                      summaryCard(
                        'Total Stock Units',
                        '$totalUnits',
                        Icons.inventory_2_outlined,
                        inventoryBlue,
                      ),
                      summaryCard(
                        'Low Stock Products',
                        '$lowStock',
                        Icons.warning_amber_rounded,
                        Colors.orange,
                      ),
                      summaryCard(
                        'Stock In',
                        '$stockIn',
                        Icons.arrow_downward,
                        Colors.green,
                      ),
                      summaryCard(
                        'Stock Out',
                        '$stockOut',
                        Icons.arrow_upward,
                        Colors.red,
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: () => showMovementDialog('Stock In'),
                    icon: const Icon(Icons.add),
                    label: const Text('Stock In'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => showMovementDialog('Stock Out'),
                    icon: const Icon(Icons.remove),
                    label: const Text('Stock Out'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEEEEF2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Stock Levels',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('Product')),
                          DataColumn(label: Text('SKU')),
                          DataColumn(label: Text('Category')),
                          DataColumn(label: Text('Current Stock')),
                          DataColumn(label: Text('Status')),
                        ],
                        rows: products.map((product) {
                          final isLow = product.stock < 10;

                          return DataRow(
                            cells: [
                              DataCell(Text(product.name)),
                              DataCell(Text(product.sku)),
                              DataCell(Text(product.category)),
                              DataCell(Text('${product.stock}')),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isLow
                                        ? Colors.orange.withValues(alpha: 0.12)
                                        : Colors.green.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isLow ? 'Low Stock' : 'In Stock',
                                    style: TextStyle(
                                      color: isLow
                                          ? Colors.orange.shade800
                                          : Colors.green.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFEEEEF2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Stock Movement History',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (movements.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            'No stock movements yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Product')),
                            DataColumn(label: Text('Type')),
                            DataColumn(label: Text('Quantity')),
                            DataColumn(label: Text('Previous')),
                            DataColumn(label: Text('New Stock')),
                          ],
                          rows: movements.map((movement) {
                            final isIn = movement.type == 'Stock In';

                            return DataRow(
                              cells: [
                                DataCell(Text(dateLabel(movement.date))),
                                DataCell(Text(movement.productName)),
                                DataCell(
                                  Text(
                                    movement.type,
                                    style: TextStyle(
                                      color: isIn ? Colors.green : Colors.red,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                DataCell(Text('${movement.quantity}')),
                                DataCell(Text('${movement.previousStock}')),
                                DataCell(Text('${movement.newStock}')),
                              ],
                            );
                          }).toList(),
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
