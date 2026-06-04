import 'package:uuid/uuid.dart';
import 'package:stock_flutter/domain/models/product.dart';
import 'package:stock_flutter/domain/models/category.dart';
import 'package:stock_flutter/domain/models/movement.dart';

class StockService {
  final _uuid = const Uuid();

  // In-memory storage (simulates Firestore per-user collections)
  final List<Category> _categories = [];
  final List<Product> _products = [];
  final List<Movement> _movements = [];

  // ── Categories ──────────────────────────────────────────────
  List<Category> getCategories() => List.unmodifiable(_categories);

  Future<Category> addCategory(String name) async {
    final category = Category(id: _uuid.v4(), name: name);
    _categories.add(category);
    return category;
  }

  // ── Products ─────────────────────────────────────────────────
  List<Product> getProducts() => List.unmodifiable(_products);

  List<Product> getLowStockProducts() {
    return _products.where((p) => p.quantity <= p.threshold).toList();
  }

  Future<void> addProduct(Product product) async {
    _products.add(product);
  }

  Future<void> updateProductQuantity(String productId, int delta) async {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;

    final p = _products[index];
    _products[index] = Product(
      id: p.id,
      name: p.name,
      categoryId: p.categoryId,
      price: p.price,
      quantity: p.quantity + delta,
      threshold: p.threshold,
    );
  }

  // ── Movements ────────────────────────────────────────────────
  List<Movement> getMovements() => List.unmodifiable(_movements);

  List<Movement> getMovementsByDateRange(DateTime from, DateTime to) {
    return _movements
        .where((m) =>
            m.date.isAfter(from.subtract(const Duration(seconds: 1))) &&
            m.date.isBefore(to.add(const Duration(days: 1))))
        .toList();
  }

  Future<void> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
  }) async {
    final movement = Movement(
      id: _uuid.v4(),
      productId: productId,
      type: type,
      quantity: quantity,
      date: DateTime.now(),
    );

    _movements.add(movement);

    final delta = type == MovementType.entry ? quantity : -quantity;
    await updateProductQuantity(productId, delta);
  }

  // ── Dashboard helpers ────────────────────────────────────────
  Map<String, int> getTopSoldProducts(List<Movement> movements) {
    final result = <String, int>{};
    for (final m in movements.where((m) => m.type == MovementType.sale)) {
      result[m.productId] = (result[m.productId] ?? 0) + m.quantity;
    }
    return result;
  }

  Map<String, int> getSalesByCategory(
      List<Movement> movements, List<Product> products) {
    final result = <String, int>{};
    final salesByProduct = getTopSoldProducts(movements);
    for (final entry in salesByProduct.entries) {
      final product = products.firstWhere(
        (p) => p.id == entry.key,
        orElse: () => products.isEmpty
            ? Product(
                id: '', name: '', categoryId: '', price: 0, quantity: 0, threshold: 0)
            : products.first,
      );
      if (product.categoryId.isNotEmpty) {
        result[product.categoryId] =
            (result[product.categoryId] ?? 0) + entry.value;
      }
    }
    return result;
  }
}
