import 'package:flutter/foundation.dart';

import '../models/ingredient.dart';
import '../models/shopping_item.dart';
import 'pantry_business_rules.dart';
import 'storage_service.dart';

class PantryProvider extends ChangeNotifier {
  final StorageService _storageService;

  PantryProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  List<Ingredient> _ingredients = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Ingredient> get ingredients => List.unmodifiable(_ingredients);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<ShoppingItem> get shoppingList =>
      PantryBusinessRules.generateShoppingList(_ingredients);

  List<Ingredient> get expiringIngredients =>
      PantryBusinessRules.getExpiringIngredients(
        _ingredients,
        today: DateTime.now(),
      );

  Ingredient? getById(String id) {
    for (final item in _ingredients) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> loadIngredients() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _ingredients = await _storageService.loadIngredients();
    } catch (e) {
      _errorMessage = 'Gagal memuat data stok dapur: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addIngredient({
    required String name,
    required double quantity,
    required String unit,
    required double minStock,
    required DateTime expiryDate,
  }) async {
    final newIngredient = Ingredient(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim(),
      quantity: quantity,
      unit: unit,
      minStock: minStock,
      expiryDate: expiryDate,
    );

    _ingredients = [..._ingredients, newIngredient];
    await _persist();
  }

  Future<void> updateIngredient(Ingredient updated) async {
    _ingredients = _ingredients
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    await _persist();
  }

  Future<void> deleteIngredient(String id) async {
    _ingredients = _ingredients.where((item) => item.id != id).toList();
    await _persist();
  }

  /// Mencatat pemakaian bahan sesuai aturan bisnis (termasuk konversi satuan).
  /// Melempar error jika jumlah tidak valid atau melebihi stok.
  Future<void> recordUsage({
    required String ingredientId,
    required double usedAmount,
    required String usedUnit,
  }) async {
    final target = getById(ingredientId);
    if (target == null) {
      throw StateError('Bahan tidak ditemukan.');
    }

    final remaining = PantryBusinessRules.calculateRemainingStock(
      currentStock: target.quantity,
      stockUnit: target.unit,
      usedAmount: usedAmount,
      usedUnit: usedUnit,
    );

    final updated = target.copyWith(quantity: remaining);
    await updateIngredient(updated);
  }

  /// Menandai satu item belanja selesai sehingga stok otomatis bertambah.
  Future<void> completeShoppingItem(ShoppingItem item) async {
    final target = getById(item.ingredient.id);
    if (target == null) return;

    final newStock = PantryBusinessRules.calculateStockAfterShopping(
      currentStock: target.quantity,
      purchasedAmount: item.quantityToBuy,
    );

    await updateIngredient(target.copyWith(quantity: newStock));
  }

  /// Menandai seluruh daftar belanja selesai sekaligus.
  Future<void> completeAllShoppingItems() async {
    final currentList = shoppingList;
    if (currentList.isEmpty) return;

    final updates = <String, double>{
      for (final item in currentList)
        item.ingredient.id: PantryBusinessRules.calculateStockAfterShopping(
          currentStock: item.ingredient.quantity,
          purchasedAmount: item.quantityToBuy,
        ),
    };

    _ingredients = _ingredients.map((item) {
      final updatedQty = updates[item.id];
      if (updatedQty == null) return item;
      return item.copyWith(quantity: updatedQty);
    }).toList();

    await _persist();
  }

  Future<void> _persist() async {
    _errorMessage = null;
    try {
      await _storageService.saveIngredients(_ingredients);
    } catch (e) {
      _errorMessage = 'Gagal menyimpan perubahan: $e';
    }
    notifyListeners();
  }
}
