import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:stock_flutter/data/services/stock_service.dart';
import 'package:stock_flutter/domain/models/product.dart';
import 'package:stock_flutter/domain/models/category.dart';
import 'package:stock_flutter/domain/models/movement.dart';

class StockProvider extends ChangeNotifier {
  final StockService _stockService = StockService();
  final _uuid = const Uuid();

  String _message = '';
  bool _isLoading = false;

  String get message => _message;
  bool get isLoading => _isLoading;

  List<Product> get products => _stockService.getProducts();
  List<Category> get categories => _stockService.getCategories();
  List<Movement> get movements => _stockService.getMovements();
  List<Product> get lowStockProducts => _stockService.getLowStockProducts();

  // ── Categories ──────────────────────────────────────────────
  Future<Category> addCategory(String name) async {
    final category = await _stockService.addCategory(name);
    notifyListeners();
    return category;
  }

  // ── Products ─────────────────────────────────────────────────
  Future<void> addProduct({
    required String name,
    required String categoryId,
    required double price,
    required int quantity,
    required int threshold,
  }) async {
    final product = Product(
      id: _uuid.v4(),
      name: name,
      categoryId: categoryId,
      price: price,
      quantity: quantity,
      threshold: threshold,
    );

    await _stockService.addProduct(product);
    _message = 'Produit ajouté avec succès';
    notifyListeners();
  }

  // ── Movements ────────────────────────────────────────────────
  Future<void> recordMovement({
    required String productId,
    required MovementType type,
    required int quantity,
  }) async {
    _isLoading = true;
    notifyListeners();

    await _stockService.recordMovement(
      productId: productId,
      type: type,
      quantity: quantity,
    );

    _message = type == MovementType.entry
        ? 'Entrée en stock enregistrée'
        : 'Vente enregistrée';

    _isLoading = false;
    notifyListeners();
  }

  // ── Dashboard ────────────────────────────────────────────────
  List<Movement> getMovementsByDateRange(DateTime from, DateTime to) {
    return _stockService.getMovementsByDateRange(from, to);
  }

  Map<String, int> getTopSoldProducts(List<Movement> movements) {
    return _stockService.getTopSoldProducts(movements);
  }

  Map<String, int> getSalesByCategory(List<Movement> movements) {
    return _stockService.getSalesByCategory(movements, products);
  }

  String getCategoryName(String categoryId) {
    try {
      return categories.firstWhere((c) => c.id == categoryId).name;
    } catch (_) {
      return 'Inconnu';
    }
  }

  String getProductName(String productId) {
    try {
      return products.firstWhere((p) => p.id == productId).name;
    } catch (_) {
      return 'Inconnu';
    }
  }
}
