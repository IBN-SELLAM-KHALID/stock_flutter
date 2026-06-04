class Product {
  final String id;
  final String name;
  final String categoryId;
  final double price;
  final int quantity;
  final int threshold;

  Product({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.price,
    required this.quantity,
    required this.threshold,
  });

  factory Product.fromJson(Map<String, dynamic> json, String id) {
    return Product(
      id: id,
      name: json['name'] ?? '',
      categoryId: json['categoryId'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] as int? ?? 0,
      threshold: json['threshold'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'categoryId': categoryId,
      'price': price,
      'quantity': quantity,
      'threshold': threshold,
    };
  }
}
