
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Product {
  String name;
  String sku;
  String category;
  double price;
  int stock;

  Product({
    required this.name,
    required this.sku,
    required this.category,
    required this.price,
    required this.stock,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'sku': sku,
        'category': category,
        'price': price,
        'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['name'] as String,
      sku: json['sku'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      stock: (json['stock'] as num).toInt(),
    );
  }
}

class StockMovement {
  final String productName;
  final String type;
  final int quantity;
  final int previousStock;
  final int newStock;
  final DateTime date;

  StockMovement({
    required this.productName,
    required this.type,
    required this.quantity,
    required this.previousStock,
    required this.newStock,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'productName': productName,
        'type': type,
        'quantity': quantity,
        'previousStock': previousStock,
        'newStock': newStock,
        'date': date.toIso8601String(),
      };

  factory StockMovement.fromJson(Map<String, dynamic> json) {
    return StockMovement(
      productName: json['productName'] as String,
      type: json['type'] as String,
      quantity: (json['quantity'] as num).toInt(),
      previousStock: (json['previousStock'] as num).toInt(),
      newStock: (json['newStock'] as num).toInt(),
      date: DateTime.parse(json['date'] as String),
    );
  }
}

class TransactionItem {
  final String productName;
  final String sku;
  final double price;
  final int quantity;

  TransactionItem({
    required this.productName,
    required this.sku,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  Map<String, dynamic> toJson() => {
        'productName': productName,
        'sku': sku,
        'price': price,
        'quantity': quantity,
      };

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      productName: json['productName'] as String,
      sku: json['sku'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num).toInt(),
    );
  }
}

class TransactionRecord {
  final String id;
  final DateTime date;
  final List<TransactionItem> items;

  TransactionRecord({
    required this.id,
    required this.date,
    required this.items,
  });

  double get total =>
      items.fold(0, (sum, item) => sum + item.subtotal);

  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'items': items.map((item) => item.toJson()).toList(),
      };

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    return TransactionRecord(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List)
          .map(
            (item) => TransactionItem.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList(),
    );
  }
}

class ProductStore {
  static const String _productsKey = 'stockly_products';
  static const String _movementsKey = 'stockly_movements';
  static const String _transactionsKey = 'stockly_transactions';

  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  static final List<Product> products = [
    Product(
      name: 'Wireless Headphones',
      sku: 'EL-001',
      category: 'Electronics',
      price: 450000,
      stock: 48,
    ),
    Product(
      name: 'Smart Watch Pro',
      sku: 'EL-002',
      category: 'Electronics',
      price: 850000,
      stock: 32,
    ),
    Product(
      name: 'Office Backpack',
      sku: 'AC-001',
      category: 'Accessories',
      price: 275000,
      stock: 8,
    ),
    Product(
      name: 'Mechanical Keyboard',
      sku: 'EL-003',
      category: 'Electronics',
      price: 650000,
      stock: 15,
    ),
    Product(
      name: 'USB-C Hub',
      sku: 'EL-004',
      category: 'Electronics',
      price: 195000,
      stock: 24,
    ),
  ];

  static final List<StockMovement> movements = [];
  static final List<TransactionRecord> transactions = [];

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    final savedProducts = prefs.getString(_productsKey);
    final savedMovements = prefs.getString(_movementsKey);
    final savedTransactions = prefs.getString(_transactionsKey);

    if (savedProducts != null) {
      final decoded = jsonDecode(savedProducts) as List<dynamic>;

      products
        ..clear()
        ..addAll(
          decoded.map(
            (item) => Product.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          ),
        );
    } else {
      await _saveProducts();
    }

    if (savedMovements != null) {
      final decoded = jsonDecode(savedMovements) as List<dynamic>;

      movements
        ..clear()
        ..addAll(
          decoded.map(
            (item) => StockMovement.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          ),
        );
    }

    if (savedTransactions != null) {
      final decoded = jsonDecode(savedTransactions) as List<dynamic>;

      transactions
        ..clear()
        ..addAll(
          decoded.map(
            (item) => TransactionRecord.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          ),
        );
    }

    revision.value++;
  }

  static Future<void> _saveProducts() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _productsKey,
      jsonEncode(products.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> _saveMovements() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _movementsKey,
      jsonEncode(movements.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> _saveTransactions() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _transactionsKey,
      jsonEncode(transactions.map((item) => item.toJson()).toList()),
    );
  }

  static Future<void> _saveAll() async {
    await _saveProducts();
    await _saveMovements();
    await _saveTransactions();
  }

  static void notifyChanged() {
    revision.value++;
    unawaited(_saveAll());
  }

  static int get totalStock {
    return products.fold<int>(
      0,
      (total, product) => total + product.stock,
    );
  }

  static int get lowStockCount {
    return products.where((product) => product.stock < 10).length;
  }

  static int get totalOrders => transactions.length;

  static double get totalRevenue {
    return transactions.fold<double>(
      0,
      (total, transaction) => total + transaction.total,
    );
  }

  static bool adjustStock({
    required Product product,
    required String type,
    required int quantity,
  }) {
    if (quantity <= 0) return false;

    if (!products.contains(product)) return false;

    if (type == 'Stock Out' && quantity > product.stock) {
      return false;
    }

    if (type != 'Stock In' && type != 'Stock Out') {
      return false;
    }

    final previousStock = product.stock;

    if (type == 'Stock In') {
      product.stock += quantity;
    } else {
      product.stock -= quantity;
    }

    movements.insert(
      0,
      StockMovement(
        productName: product.name,
        type: type,
        quantity: quantity,
        previousStock: previousStock,
        newStock: product.stock,
        date: DateTime.now(),
      ),
    );

    notifyChanged();
    return true;
  }

  static bool completeSale(Map<Product, int> cart) {
    if (cart.isEmpty) return false;

    for (final entry in cart.entries) {
      if (!products.contains(entry.key)) return false;
      if (entry.value <= 0) return false;
      if (entry.value > entry.key.stock) return false;
    }

    final now = DateTime.now();

    final items = cart.entries.map((entry) {
      return TransactionItem(
        productName: entry.key.name,
        sku: entry.key.sku,
        price: entry.key.price,
        quantity: entry.value,
      );
    }).toList();

    for (final entry in cart.entries) {
      final product = entry.key;
      final quantity = entry.value;
      final previousStock = product.stock;

      product.stock -= quantity;

      movements.insert(
        0,
        StockMovement(
          productName: product.name,
          type: 'Stock Out',
          quantity: quantity,
          previousStock: previousStock,
          newStock: product.stock,
          date: now,
        ),
      );
    }

    transactions.insert(
      0,
      TransactionRecord(
        id: 'TX-${now.microsecondsSinceEpoch}',
        date: now,
        items: items,
      ),
    );

    notifyChanged();
    return true;
  }

  static void addProduct(Product product) {
    products.add(product);
    notifyChanged();
  }

  static void updateProduct({
    required Product product,
    required String name,
    required String sku,
    required String category,
    required double price,
    required int stock,
  }) {
    product.name = name;
    product.sku = sku;
    product.category = category;
    product.price = price;
    product.stock = stock;

    notifyChanged();
  }

  static void deleteProduct(Product product) {
    products.remove(product);
    notifyChanged();
  }
}
