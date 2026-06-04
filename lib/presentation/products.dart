import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stock_flutter/providers/stock_provider.dart';
import 'package:stock_flutter/domain/models/category.dart';

class Products extends StatefulWidget {
  const Products({super.key});

  @override
  State<Products> createState() => _ProductsState();
}

class _ProductsState extends State<Products> {
  void _showAddProductDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final thresholdCtrl = TextEditingController(text: '5');
    final newCatCtrl = TextEditingController();
    String? selectedCategoryId;
    bool addNewCategory = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final stockProvider = ctx.watch<StockProvider>();
            final categories = stockProvider.categories;

            return AlertDialog(
              title: const Text('Ajouter un produit'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nom du produit',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Prix (MAD)',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantité initiale',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: thresholdCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Seuil de réapprovisionnement',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      hint: const Text('Sélectionner une catégorie'),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      items: [
                        ...categories.map(
                          (c) => DropdownMenuItem(
                            value: c.id,
                            child: Text(c.name),
                          ),
                        ),
                        const DropdownMenuItem(
                          value: '__new__',
                          child: Text('+ Nouvelle catégorie'),
                        ),
                      ],
                      onChanged: (val) {
                        setDialogState(() {
                          if (val == '__new__') {
                            addNewCategory = true;
                            selectedCategoryId = null;
                          } else {
                            addNewCategory = false;
                            selectedCategoryId = val;
                          }
                        });
                      },
                    ),
                    if (addNewCategory) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: newCatCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nom de la nouvelle catégorie',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Annuler'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (nameCtrl.text.isEmpty) return;

                    String catId = selectedCategoryId ?? '';

                    if (addNewCategory && newCatCtrl.text.isNotEmpty) {
                      final newCat = await ctx
                          .read<StockProvider>()
                          .addCategory(newCatCtrl.text.trim());
                      catId = newCat.id;
                    }

                    if (catId.isEmpty) return;

                    await ctx.read<StockProvider>().addProduct(
                          name: nameCtrl.text.trim(),
                          categoryId: catId,
                          price: double.tryParse(priceCtrl.text) ?? 0,
                          quantity: int.tryParse(qtyCtrl.text) ?? 0,
                          threshold: int.tryParse(thresholdCtrl.text) ?? 5,
                        );

                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Enregistrer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final stockProvider = context.watch<StockProvider>();
    final products = stockProvider.products;

    return Scaffold(
      body: products.isEmpty
          ? const Center(
              child: Text('Aucun produit. Appuyez sur + pour en ajouter.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: products.length,
              itemBuilder: (ctx, index) {
                final product = products[index];
                final categoryName =
                    stockProvider.getCategoryName(product.categoryId);
                final isLow = product.quantity <= product.threshold;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isLow
                          ? Colors.red.shade100
                          : Theme.of(context).colorScheme.primaryContainer,
                      child: Icon(
                        Icons.inventory_2_rounded,
                        color: isLow
                            ? Colors.red
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('$categoryName • ${product.price} MAD'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${product.quantity} unités',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isLow ? Colors.red : Colors.green,
                          ),
                        ),
                        if (isLow)
                          const Text(
                            'Stock bas',
                            style: TextStyle(fontSize: 10, color: Colors.red),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProductDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
