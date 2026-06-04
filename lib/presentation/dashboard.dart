import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stock_flutter/providers/stock_provider.dart';
import 'package:stock_flutter/domain/models/movement.dart';
import 'package:intl/intl.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DateTimeRange _range = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 30)),
    end: DateTime.now(),
  );

  @override
  Widget build(BuildContext context) {
    final stockProvider = context.watch<StockProvider>();
    final products = stockProvider.products;
    final lowStock = stockProvider.lowStockProducts;
    final categories = stockProvider.categories;

    final movements =
        stockProvider.getMovementsByDateRange(_range.start, _range.end);
    final topSold = stockProvider.getTopSoldProducts(movements);
    final topSoldSorted = topSold.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final salesByCategory = stockProvider.getSalesByCategory(movements);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date range filter
          Row(
            children: [
              const Text(
                'Période :',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.date_range_rounded, size: 18),
                  label: Text(
                    '${DateFormat('dd/MM').format(_range.start)} → ${DateFormat('dd/MM').format(_range.end)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  onPressed: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now(),
                      initialDateRange: _range,
                    );
                    if (picked != null) setState(() => _range = picked);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Notifications stock bas ───────────────────────────
          if (lowStock.isNotEmpty) ...[
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_rounded, color: Colors.red),
                        const SizedBox(width: 8),
                        Text(
                          '${lowStock.length} produit(s) sous le seuil',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...lowStock.map(
                      (p) => Text(
                        '• ${p.name} : ${p.quantity} restant (seuil: ${p.threshold})',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // ── État du stock ─────────────────────────────────────
          _SectionTitle(title: 'État du stock', icon: Icons.inventory_2_rounded),
          const SizedBox(height: 8),
          products.isEmpty
              ? const Text('Aucun produit')
              : Column(
                  children: products
                      .map(
                        (p) => Card(
                          child: ListTile(
                            dense: true,
                            title: Text(p.name),
                            subtitle: Text(
                                stockProvider.getCategoryName(p.categoryId)),
                            trailing: Chip(
                              label: Text('${p.quantity}'),
                              backgroundColor: p.quantity <= p.threshold
                                  ? Colors.red.shade100
                                  : Colors.green.shade100,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
          const SizedBox(height: 20),

          // ── Produits les plus vendus ──────────────────────────
          _SectionTitle(
              title: 'Produits les plus vendus', icon: Icons.trending_up_rounded),
          const SizedBox(height: 8),
          topSoldSorted.isEmpty
              ? const Text('Aucune vente sur cette période')
              : Column(
                  children: topSoldSorted.take(5).map((e) {
                    final name = stockProvider.getProductName(e.key);
                    return Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.star_rounded,
                            color: Colors.amber),
                        title: Text(name),
                        trailing: Text(
                          '${e.value} vendus',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }).toList(),
                ),
          const SizedBox(height: 20),

          // ── Ventes par catégorie ──────────────────────────────
          _SectionTitle(
              title: 'Ventes par catégorie', icon: Icons.category_rounded),
          const SizedBox(height: 8),
          salesByCategory.isEmpty
              ? const Text('Aucune vente sur cette période')
              : Column(
                  children: salesByCategory.entries.map((e) {
                    final catName = stockProvider.getCategoryName(e.key);
                    return Card(
                      child: ListTile(
                        dense: true,
                        leading: const Icon(Icons.label_rounded),
                        title: Text(catName),
                        trailing: Text(
                          '${e.value} unités',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }).toList(),
                ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _SectionTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 8),
        Expanded(child: Divider(color: Colors.grey.shade300)),
      ],
    );
  }
}
