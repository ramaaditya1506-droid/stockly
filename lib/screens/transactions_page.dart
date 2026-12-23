
import 'package:flutter/material.dart';
import '../product_store.dart';

const transactionBlue = Color(0xFF4568F5);
const transactionDark = Color(0xFF172033);
const transactionBackground = Color(0xFFF6F7FB);

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final Map<Product, int> _cart = {};
  final TextEditingController _quantityController =
      TextEditingController(text: '1');

  Product? _selectedProduct;

  double get _cartTotal {
    return _cart.entries.fold<double>(
      0,
      (total, entry) =>
          total + (entry.key.price * entry.value),
    );
  }

  int get _totalItems {
    return _cart.values.fold<int>(
      0,
      (total, quantity) => total + quantity,
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  String formatRupiah(num value) {
    final formatted = value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  void _addToCart() {
    final product = _selectedProduct;
    final quantity = int.tryParse(_quantityController.text);

    if (product == null) {
      _showMessage('Pilih produk terlebih dahulu.');
      return;
    }

    if (quantity == null || quantity <= 0) {
      _showMessage('Masukkan jumlah yang valid.');
      return;
    }

    final currentQuantity = _cart[product] ?? 0;

    if (currentQuantity + quantity > product.stock) {
      _showMessage('Stok produk tidak mencukupi.');
      return;
    }

    setState(() {
      _cart[product] = currentQuantity + quantity;
      _quantityController.text = '1';
    });

    _showMessage('Produk berhasil ditambahkan.');
  }

  void _removeFromCart(Product product) {
    setState(() {
      _cart.remove(product);
    });
  }

  void _checkout() {
    if (_cart.isEmpty) {
      _showMessage('Keranjang masih kosong.');
      return;
    }

    final success = ProductStore.completeSale(
      Map<Product, int>.from(_cart),
    );

    if (!success) {
      _showMessage('Transaksi gagal. Periksa kembali stok produk.');
      return;
    }

    setState(() {
      _cart.clear();
      _selectedProduct = null;
      _quantityController.text = '1';
    });

    _showMessage('Transaksi berhasil disimpan!');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProductStore.revision,
      builder: (context, revision, child) {
        final availableProducts = ProductStore.products
            .where((product) => product.stock > 0)
            .toList();

        if (_selectedProduct != null &&
            !availableProducts.contains(_selectedProduct)) {
          _selectedProduct = null;
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 850) {
                    return Column(
                      children: [
                        _buildNewTransaction(availableProducts),
                        const SizedBox(height: 20),
                        _buildCart(),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildNewTransaction(
                          availableProducts,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        flex: 4,
                        child: _buildCart(),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 32),
              _buildHistory(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Transactions',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: transactionDark,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Manage sales and transaction history.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildNewTransaction(List<Product> products) {
    return _buildPanel(
      title: 'New Transaction',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Product',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<Product>(
            initialValue: _selectedProduct,
            isExpanded: true,
            decoration: _inputDecoration('Choose a product'),
            items: products.map((product) {
              return DropdownMenuItem<Product>(
                value: product,
                child: Text(
                  '${product.name} (${product.stock} available)',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (product) {
              setState(() {
                _selectedProduct = product;
              });
            },
          ),
          const SizedBox(height: 20),
          const Text(
            'Quantity',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            decoration: _inputDecoration('Enter quantity'),
          ),
          const SizedBox(height: 20),
          if (_selectedProduct != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: transactionBlue.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _selectedProduct!.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'SKU: ${_selectedProduct!.sku}',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(_selectedProduct!.price),
                    style: const TextStyle(
                      color: transactionBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: products.isEmpty ? null : _addToCart,
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add to Cart'),
              style: ElevatedButton.styleFrom(
                backgroundColor: transactionBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCart() {
    return _buildPanel(
      title: 'Shopping Cart',
      trailing: Text(
        '$_totalItems items',
        style: const TextStyle(
          color: transactionBlue,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Column(
        children: [
          if (_cart.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 35),
              child: Column(
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 42,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          else
            ..._cart.entries.map((entry) {
              final product = entry.key;
              final quantity = entry.value;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.shade200,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$quantity × ${formatRupiah(product.price)}',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      formatRupiah(product.price * quantity),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _removeFromCart(product),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                formatRupiah(_cartTotal),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                  color: transactionBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _cart.isEmpty ? null : _checkout,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('Complete Transaction'),
              style: ElevatedButton.styleFrom(
                backgroundColor: transactionDark,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistory() {
    final transactions = ProductStore.transactions;

    return _buildPanel(
      title: 'Transaction History',
      trailing: Text(
        '${transactions.length} transactions',
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 12,
        ),
      ),
      child: transactions.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  'No transactions yet.',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ),
            )
          : Column(
              children: transactions.map((transaction) {
                final date = transaction.date.toLocal();

                final dateText =
                    '${date.day.toString().padLeft(2, '0')}/'
                    '${date.month.toString().padLeft(2, '0')}/'
                    '${date.year} '
                    '${date.hour.toString().padLeft(2, '0')}:'
                    '${date.minute.toString().padLeft(2, '0')}';

                return ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding: const EdgeInsets.only(bottom: 12),
                  title: Text(
                    transaction.id,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Text(dateText),
                  trailing: Text(
                    formatRupiah(transaction.total),
                    style: const TextStyle(
                      color: transactionBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  children: transaction.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${item.productName} (${item.quantity}x)',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          Text(
                            formatRupiah(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              }).toList(),
            ),
    );
  }

  Widget _buildPanel({
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE9ECF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: transactionDark,
                  ),
                ),
              ),
             ?trailing,
            ],
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: transactionBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
    );
  }
}
