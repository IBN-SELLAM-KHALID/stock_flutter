import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stock_flutter/providers/stock_provider.dart';
import 'package:stock_flutter/domain/models/movement.dart';
import 'package:intl/intl.dart';

class StockMovement extends StatefulWidget {
  const StockMovement({super.key});

  @override
  State<StockMovement> createState() => _StockMovementState();
}

class _StockMovementState extends State<StockMovement> {
  void _showMovementDialog(BuildContext context) {
    String? selectedProductId;
    MovementType selectedType = MovementType.entry;
    final qtyCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final stockProvider = ctx.watch<StockProvider>();
            final products = stockProvider.products;

            return AlertDialog(
              title: const Text('Nouveau mouvement'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<MovementType>(
                      segments: const [
                        ButtonSegment(
                          value: MovementType.entry,
                          label: Text('Entrée'),
                          icon: Icon(Icons.add_circle_outline),
                        ),
                        ButtonSegment(
                          value: MovementType.sale,
                          label: Text('Vente'),
                          icon: Icon(Icons.remove_circle_outline),
                        ),
                      ],
                      selected: {selectedType},
                      onSelectionChanged: (s) =>
                          setDialogState(() => selectedType = s.first),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedProductId,
                      hint: const Text('Sélectionner un produit'),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                      items: products
                          .map((p) => DropdownMenuItem(
                                value: p.id,
                                child: Text(
                                    '${p.name} (${p.quantity} en stock)'),
                              ))
                          .toList(),
                      onChanged: (val) =>
                          setDialogState(() => selectedProductId = val),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantité',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
                        ),
                      ),
                    ),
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
                    if (selectedProductId == null || qtyCtrl.text.isEmpty) return;
                    final qty = int.tryParse(qtyCtrl.text) ?? 0;
                    if (qty <= 0) return;

                    await ctx.read<StockProvider>().recordMovement(
                          productId: selectedProductId!,
                          type: selectedType,
                          quantity: qty,
                        );

                    if (ctx.mounted) Navigator.of(ctx).pop();
                  },
                  child: const Text('Confirmer'),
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
    final movements = stockProvider.movements.reversed.toList();

    return Scaffold(
      body: movements.isEmpty
          ? const Center(
              child:
                  Text('Aucun mouvement. Appuyez sur + pour en enregistrer.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: movements.length,
              itemBuilder: (ctx, index) {
                final movement = movements[index];
                final isEntry = movement.type == MovementType.entry;
                final productName =
                    stockProvider.getProductName(movement.productId);

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isEntry
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      child: Icon(
                        isEntry
                            ? Icons.add_circle_outline
                            : Icons.remove_circle_outline,
                        color: isEntry ? Colors.green : Colors.red,
                      ),
                    ),
                    title: Text(
                      productName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      DateFormat('dd/MM/yyyy HH:mm').format(movement.date),
                    ),
                    trailing: Text(
                      '${isEntry ? '+' : '-'}${movement.quantity}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isEntry ? Colors.green : Colors.red,
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMovementDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
