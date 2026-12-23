
import 'package:flutter/material.dart';

import 'product_store.dart';
import 'screens/products_page.dart';
import 'screens/inventory_page.dart';
import 'screens/transactions_page.dart';
import 'screens/reports_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProductStore.init();
  runApp(const StocklyApp());
}

const primaryColor = Color(0xFF4568F5);
const backgroundColor = Color(0xFFF6F7FB);
const darkColor = Color(0xFF172033);

String formatStocklyRupiah(num price) {
  final formatted = price.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );
  return 'Rp$formatted';
}

String formatShortRupiah(double value) {
  if (value >= 1000000000) {
    return 'Rp${(value / 1000000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000000) {
    return 'Rp${(value / 1000000).toStringAsFixed(1)}jt';
  }
  if (value >= 1000) {
    return 'Rp${(value / 1000).toStringAsFixed(0)}rb';
  }
  return 'Rp${value.toStringAsFixed(0)}';
}

class StocklyApp extends StatelessWidget {
  const StocklyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Stockly',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
        fontFamily: 'Arial',
      ),
      home: const DashboardPage(),
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      body: Row(
        children: [
          if (!isMobile)
            Sidebar(
              selectedIndex: selectedIndex,
              onSelected: (index) {
                setState(() => selectedIndex = index);
              },
            ),
          Expanded(
            child: Column(
              children: [
                const Header(),
                Expanded(
                  child: IndexedStack(
                    index: selectedIndex.clamp(0, 4),
                    children: const [
                      DashboardContent(),
                      ProductsPage(),
                      InventoryPage(),
                      TransactionsPage(),
                      ReportsPage(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: isMobile
          ? NavigationBar(
              selectedIndex: selectedIndex.clamp(0, 4),
              onDestinationSelected: (index) {
                setState(() => selectedIndex = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: 'Products',
                ),
                NavigationDestination(
                  icon: Icon(Icons.swap_horiz),
                  label: 'Inventory',
                ),
                NavigationDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  label: 'Transactions',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  label: 'Reports',
                ),
              ],
            )
          : null,
    );
  }
}

class Sidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const Sidebar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 245,
      color: darkColor,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.inventory_2_rounded,
                color: Colors.white,
                size: 30,
              ),
              SizedBox(width: 12),
              Text(
                'stockly',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          const Text(
            'MENU',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 11,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          SidebarItem(
            icon: Icons.dashboard_rounded,
            title: 'Dashboard',
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          SidebarItem(
            icon: Icons.inventory_2_outlined,
            title: 'Products',
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
          SidebarItem(
            icon: Icons.swap_horiz_rounded,
            title: 'Inventory',
            selected: selectedIndex == 2,
            onTap: () => onSelected(2),
          ),
          SidebarItem(
            icon: Icons.receipt_long_outlined,
            title: 'Transactions',
            selected: selectedIndex == 3,
            onTap: () => onSelected(3),
          ),
          SidebarItem(
            icon: Icons.bar_chart_rounded,
            title: 'Reports',
            selected: selectedIndex == 4,
            onTap: () => onSelected(4),
          ),
          const Spacer(),
          const SidebarItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
          ),
          const SidebarItem(
            icon: Icons.help_outline,
            title: 'Help Center',
          ),
        ],
      ),
    );
  }
}

class SidebarItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback? onTap;

  const SidebarItem({
    super.key,
    required this.icon,
    required this.title,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: selected ? primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(icon, color: Colors.white70, size: 21),
        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFEEEEF2)),
        ),
      ),
      child: const Row(
        children: [
          Expanded(
            child: Text(
              'Overview',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(Icons.notifications_none, color: Colors.grey),
          SizedBox(width: 22),
          CircleAvatar(
            backgroundColor: Color(0xFFE7ECFF),
            child: Text(
              'RA',
              style: TextStyle(color: primaryColor),
            ),
          ),
          SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Admin',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                'Administrator',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProductStore.revision,
      builder: (context, revision, child) {
        return SingleChildScrollView(
          key: ValueKey(revision),
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Dashboard',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: darkColor,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Welcome back! Here is your business overview.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              StatsSection(key: ValueKey('stats-$revision')),
              const SizedBox(height: 28),
              const SalesSection(),
              const SizedBox(height: 28),
              ProductsSection(key: ValueKey('products-$revision')),
            ],
          ),
        );
      },
    );
  }
}

class StatsSection extends StatelessWidget {
  const StatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = [
      (
        'Total Revenue',
        formatStocklyRupiah(ProductStore.totalRevenue),
        'Actual sales',
        Icons.payments_outlined,
      ),
      (
        'Total Orders',
        ProductStore.totalOrders.toString(),
        'Completed orders',
        Icons.shopping_bag_outlined,
      ),
      (
        'Total Products',
        ProductStore.products.length.toString(),
        'Live data',
        Icons.inventory_2_outlined,
      ),
      (
        'Total Stock',
        ProductStore.totalStock.toString(),
        'Units available',
        Icons.warehouse_outlined,
      ),
      (
        'Low Stock Items',
        ProductStore.lowStockCount.toString(),
        'Needs attention',
        Icons.warning_amber_rounded,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth > 1000
            ? 4
            : constraints.maxWidth > 550
                ? 2
                : 1;

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: columns == 1 ? 3 : 2.1,
          ),
          itemCount: stats.length,
          itemBuilder: (context, index) {
            final item = stats[index];

            return Container(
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.$1,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      Icon(item.$4, color: primaryColor),
                    ],
                  ),
                  Text(
                    item.$2,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    item.$3,
                    style: TextStyle(
                      color: index == 4
                          ? Colors.orange
                          : index >= 2
                              ? primaryColor
                              : Colors.green,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class SalesSection extends StatelessWidget {
  const SalesSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: ProductStore.revision,
      builder: (context, revision, child) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final startOfWeek = today.subtract(
          Duration(days: today.weekday - 1),
        );

        final days = List.generate(
          7,
          (index) => startOfWeek.add(Duration(days: index)),
        );

        final dailyRevenue = List<double>.filled(7, 0);

        for (final transaction in ProductStore.transactions) {
          final transactionDate = DateTime(
            transaction.date.year,
            transaction.date.month,
            transaction.date.day,
          );

          final dayIndex = days.indexWhere(
            (day) =>
                day.year == transactionDate.year &&
                day.month == transactionDate.month &&
                day.day == transactionDate.day,
          );

          if (dayIndex != -1) {
            dailyRevenue[dayIndex] += transaction.total;
          }
        }

        final weeklyRevenue = dailyRevenue.fold<double>(
          0,
          (total, value) => total + value,
        );

        final maxRevenue = dailyRevenue.fold<double>(
          0,
          (max, value) => value > max ? value : max,
        );

        const dayNames = [
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
          'Sun',
        ];

        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFEEEEF2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Sales Overview',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Weekly sales performance',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'This week revenue',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    formatStocklyRupiah(weeklyRevenue),
                    style: const TextStyle(
                      color: primaryColor,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 190,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    final revenue = dailyRevenue[index];

                    final barHeight = maxRevenue == 0
                        ? 4.0
                        : (revenue / maxRevenue * 105).clamp(4.0, 105.0);

                    final isToday =
                        days[index].year == today.year &&
                        days[index].month == today.month &&
                        days[index].day == today.day;

                    return Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 30,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                revenue > 0
                                    ? formatShortRupiah(revenue)
                                    : '-',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            width: 26,
                            height: barHeight,
                            decoration: BoxDecoration(
                              color: isToday
                                  ? primaryColor
                                  : primaryColor.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            dayNames[index],
                            style: TextStyle(
                              color: isToday ? primaryColor : Colors.grey,
                              fontSize: 11,
                              fontWeight: isToday
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 12),
              const Divider(color: Color(0xFFEEEEF2)),
              const SizedBox(height: 8),
              const Row(
                children: [
                  Icon(Icons.circle, size: 9, color: primaryColor),
                  SizedBox(width: 7),
                  Text(
                    'Actual transaction revenue',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProductsSection extends StatelessWidget {
  const ProductsSection({super.key});

  String formatRupiah(double price) {
    final formatted = price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
    return 'Rp$formatted';
  }

  @override
  Widget build(BuildContext context) {
    final products = ProductStore.products.take(4).toList();

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent Products',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          if (products.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No products available yet.',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Product')),
                  DataColumn(label: Text('SKU')),
                  DataColumn(label: Text('Category')),
                  DataColumn(label: Text('Price')),
                  DataColumn(label: Text('Stock')),
                ],
                rows: products.map((product) {
                  return DataRow(
                    cells: [
                      DataCell(Text(product.name)),
                      DataCell(Text(product.sku)),
                      DataCell(Text(product.category)),
                      DataCell(Text(formatRupiah(product.price))),
                      DataCell(
                        Text(
                          product.stock.toString(),
                          style: TextStyle(
                            color: product.stock < 10
                                ? Colors.orange
                                : darkColor,
                            fontWeight: FontWeight.w600,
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
    );
  }
}
