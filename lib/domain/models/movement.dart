enum MovementType { entry, sale }

class Movement {
  final String id;
  final String productId;
  final MovementType type;
  final int quantity;
  final DateTime date;

  Movement({
    required this.id,
    required this.productId,
    required this.type,
    required this.quantity,
    required this.date,
  });

  factory Movement.fromJson(Map<String, dynamic> json, String id) {
    return Movement(
      id: id,
      productId: json['productId'] ?? '',
      type: json['type'] == 'sale' ? MovementType.sale : MovementType.entry,
      quantity: json['quantity'] as int? ?? 0,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'type': type == MovementType.sale ? 'sale' : 'entry',
      'quantity': quantity,
      'date': date.toIso8601String(),
    };
  }
}
