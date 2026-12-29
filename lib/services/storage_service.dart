import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ingredient.dart';

class StorageService {
  static const String _ingredientsKey = 'pantry_ingredients_v1';

  Future<List<Ingredient>> loadIngredients() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_ingredientsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => Ingredient.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveIngredients(List<Ingredient> ingredients) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      ingredients.map((item) => item.toMap()).toList(),
    );
    await prefs.setString(_ingredientsKey, encoded);
  }
}
