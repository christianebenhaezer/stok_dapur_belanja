import 'dart:convert';

class Ingredient {
  final String id;
  final String name;
  final double quantity;
  final String unit;
  final double minStock;
  final DateTime expiryDate;

  const Ingredient({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.minStock,
    required this.expiryDate,
  });

  Ingredient copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? minStock,
    DateTime? expiryDate,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minStock: minStock ?? this.minStock,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'minStock': minStock,
      'expiryDate': expiryDate.toIso8601String(),
    };
  }

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: map['id'] as String,
      name: map['name'] as String,
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] as String,
      minStock: (map['minStock'] as num).toDouble(),
      expiryDate: DateTime.parse(map['expiryDate'] as String),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Ingredient.fromJson(String source) =>
      Ingredient.fromMap(jsonDecode(source) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Ingredient &&
        other.id == id &&
        other.name == name &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.minStock == minStock &&
        other.expiryDate == expiryDate;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, quantity, unit, minStock, expiryDate);
}
