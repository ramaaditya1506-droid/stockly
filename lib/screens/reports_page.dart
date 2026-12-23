
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../product_store.dart';

const reportBlue = Color(0xFF4568F5);
const reportDark = Color(0xFF172033);

String reportRupiah(num value) {
  return 'Rp${value.toStringAsFixed(0).replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  )}';
}

String reportDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day/$month/${date.year}';
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  Map<String, Map<String, dynamic>> get productSales {
    final result = <String, Map<String, dynamic>>{};

    for (final transaction in ProductStore.transactions) {
      for (final item in transaction.items) {
        final key = item.sku;

        if (!result.containsKey(key)) {
          result[key] = {
            'name': item.productName,
            'sku': item.sku,
            'quantity': 0,
            'revenue': 0.0,
          };
        }

        result[key]!['quantity'] =
            (result[key]!['quantity'] as int) + item.quantity;

        result[key]!['revenue'] =
            (result[key]!['revenue'] as double) + item.subtotal;
      }
    }

    return result;
  }

  Future<void> exportPdf() async {
    final transactions = ProductStore.transactions;
    final sales = productSales.values.toList()
      ..sort(
        (a, b) => (b['quantity'] as int).compareTo(
          a['quantity'] as int,
        ),
      );

    final totalRevenue = transactions.fold<double>(
      0,
      (sum, transaction) => sum + transaction.total,
    );

    final totalItems = transactions.fold<int>(
      0,
      (sum, transaction) => sum + transaction.totalItems,
    );

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'STOCKLY',
            style: pw.TextStyle(
              fontSize: 25,
              fontWeight: pw.FontWeight.bold,
              color: PdfColor.fromHex('#4568F5'),
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text(
            'Sales Report',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text(
            'Generated: ${reportDate(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Summary',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Metric', 'Value'],
            data: [
              ['Total Revenue', reportRupiah(totalRevenue)],
              ['Total Orders', transactions.length.toString()],
              ['Items Sold', totalItems.toString()],
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF4568F5),
            ),
            cellPadding: const pw.EdgeInsets.all(8),
          ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Best Selling Products',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (sales.isEmpty)
            pw.Text('No product sales recorded.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Product', 'SKU', 'Units', 'Revenue'],
              data: sales.map((item) {
                return [
                  item['name'].toString(),
                  item['sku'].toString(),
                  item['quantity'].toString(),
                  reportRupiah(item['revenue'] as double),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF4568F5),
              ),
              cellPadding: const pw.EdgeInsets.all(7),
            ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Transaction History',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (transactions.isEmpty)
            pw.Text('No transactions recorded.')
          else
            pw.TableHelper.fromTextArray(
              headers: ['Transaction ID', 'Date', 'Items', 'Total'],
              data: transactions.map((transaction) {
                return [
                  transaction.id,
                  reportDate(transaction.date),
                  transaction.totalItems.toString(),
                  reportRupiah(transaction.total),
                ];
              }).toList(),
              headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF4568F5),
              ),
              cellPadding: const pw.EdgeInsets.all(7),
            ),
          pw.SizedBox(height: 24),
          pw.Text(
            'Generated by Stockly Inventory Management',
            style: const pw.TextStyle(
              fontSize: 9,
              color: PdfColors.grey,
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => document.save(),
    );
  }

  Widget _statCard(
    String title,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFEEEEF2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
              Icon(icon, color: reportBlue),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: reportDark,
            ),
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
        final transactions = ProductStore.transactions;
        final sales = productSales.values.toList()
          ..sort(
            (a, b) => (b['quantity'] as int).compareTo(
              a['quantity'] as int,
            ),
          );

        final totalRevenue = transactions.fold<double>(
          0,
          (sum, transaction) => sum + transaction.total,
        );

        final totalItems = transactions.fold<int>(
          0,
          (sum, transaction) => sum + transaction.totalItems,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Reports',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: reportDark,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Monitor sales performance and business activity.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth > 800
                      ? 3
                      : constraints.maxWidth > 450
                          ? 2
                          : 1;

                  return GridView.count(
                    crossAxisCount: columns,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: columns == 1 ? 3.2 : 2.1,
                    children: [
                      _statCard(
                        'Total Revenue',
                        reportRupiah(totalRevenue),
                        Icons.payments_outlined,
                      ),
                      _statCard(
                        'Total Orders',
                        transactions.length.toString(),
                        Icons.shopping_bag_outlined,
                      ),
                      _statCard(
                        'Items Sold',
                        totalItems.toString(),
                        Icons.inventory_2_outlined,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 28),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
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
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Best Selling Products',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${sales.length} products',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (sales.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No sales data available yet.',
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
                            DataColumn(label: Text('Units Sold')),
                            DataColumn(label: Text('Revenue')),
                          ],
                          rows: sales.map((item) {
                            return DataRow(
                              cells: [
                                DataCell(Text(item['name'].toString())),
                                DataCell(Text(item['sku'].toString())),
                                DataCell(
                                  Text(item['quantity'].toString()),
                                ),
                                DataCell(
                                  Text(
                                    reportRupiah(
                                      item['revenue'] as double,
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
                padding: const EdgeInsets.all(24),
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
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (transactions.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'No transactions recorded yet.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      )
                    else
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: DataTable(
                          columns: const [
                            DataColumn(label: Text('Transaction ID')),
                            DataColumn(label: Text('Date')),
                            DataColumn(label: Text('Items')),
                            DataColumn(label: Text('Total')),
                          ],
                          rows: transactions.take(10).map((transaction) {
                            return DataRow(
                              cells: [
                                DataCell(Text(transaction.id)),
                                DataCell(Text(reportDate(transaction.date))),
                                DataCell(
                                  Text(transaction.totalItems.toString()),
                                ),
                                DataCell(
                                  Text(reportRupiah(transaction.total)),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: exportPdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  label: const Text('Export Report to PDF'),
                  style: FilledButton.styleFrom(
                    backgroundColor: reportBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
