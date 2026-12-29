import 'ingredient.dart';

class ShoppingItem {
  final Ingredient ingredient;
  final double quantityToBuy;

  const ShoppingItem({
    required this.ingredient,
    required this.quantityToBuy,
  });

  Map<String, dynamic> toMap() {
    return {
      'ingredient': ingredient.toMap(),
      'quantityToBuy': quantityToBuy,
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      ingredient:
          Ingredient.fromMap(map['ingredient'] as Map<String, dynamic>),
      quantityToBuy: (map['quantityToBuy'] as num).toDouble(),
    );
  }
}
