import '../models/ingredient.dart';
import '../models/shopping_item.dart';

/// Aturan bisnis murni (tanpa dependensi Flutter/widget) untuk aplikasi
/// Stok Dapur dan Daftar Belanja.
class PantryBusinessRules {
  PantryBusinessRules._();

  /// Faktor pengali stok minimum untuk menghitung jumlah yang perlu dibeli.
  /// Rumus: (restockMultiplier * stokMinimum) - jumlahSekarang
  static const double restockMultiplier = 2.0;

  /// Batas hari peringatan bahan hampir kedaluwarsa (<= 3 hari).
  static const int expiryWarningDays = 3;

  /// Daftar satuan yang didukung aplikasi.
  static const List<String> supportedUnits = [
    'kg',
    'g',
    'L',
    'ml',
    'butir',
    'pcs',
    'bungkus',
  ];

  /// Mengembalikan daftar satuan yang kompatibel dengan [stockUnit]
  /// untuk keperluan pencatatan pemakaian bahan.
  static List<String> compatibleUnitsFor(String stockUnit) {
    final normalized = stockUnit.trim().toLowerCase();
    if (normalized == 'kg' || normalized == 'g') {
      return const ['kg', 'g'];
    }
    if (normalized == 'l' || normalized == 'ml') {
      return const ['L', 'ml'];
    }
    return [stockUnit];
  }

  /// Bahan masuk daftar belanja jika jumlahnya di bawah stok minimum.
  static bool needsRestock({
    required double currentStock,
    required double minStock,
  }) {
    return currentStock < minStock;
  }

  /// Jumlah yang perlu dibeli = 2 x stok minimum - jumlah sekarang.
  /// Mengembalikan 0 jika stok tidak di bawah stok minimum.
  static double calculateQuantityToBuy({
    required double currentStock,
    required double minStock,
  }) {
    if (!needsRestock(currentStock: currentStock, minStock: minStock)) {
      return 0;
    }
    final result = (restockMultiplier * minStock) - currentStock;
    return _roundClean(result);
  }

  /// Konversi satuan: 1 kg = 1.000 g, 1 L = 1.000 ml.
  static double convertUnit({
    required double amount,
    required String fromUnit,
    required String toUnit,
  }) {
    final from = fromUnit.trim().toLowerCase();
    final to = toUnit.trim().toLowerCase();

    if (from == to) {
      return _roundClean(amount);
    }
    if (from == 'kg' && to == 'g') {
      return _roundClean(amount * 1000);
    }
    if (from == 'g' && to == 'kg') {
      return _roundClean(amount / 1000);
    }
    if (from == 'l' && to == 'ml') {
      return _roundClean(amount * 1000);
    }
    if (from == 'ml' && to == 'l') {
      return _roundClean(amount / 1000);
    }

    throw ArgumentError(
      'Satuan $fromUnit tidak dapat dikonversi ke $toUnit.',
    );
  }

  /// Menghitung sisa stok setelah pemakaian.
  /// Pemakaian tidak boleh <= 0 dan tidak boleh melebihi stok.
  static double calculateRemainingStock({
    required double currentStock,
    required String stockUnit,
    required double usedAmount,
    required String usedUnit,
  }) {
    if (usedAmount <= 0) {
      throw ArgumentError('Jumlah pemakaian harus lebih dari 0.');
    }

    final usedInStockUnit = convertUnit(
      amount: usedAmount,
      fromUnit: usedUnit,
      toUnit: stockUnit,
    );

    if (usedInStockUnit > currentStock + 1e-9) {
      throw StateError(
        'Pemakaian melebihi stok yang tersedia.',
      );
    }

    final remaining = currentStock - usedInStockUnit;
    return remaining < 1e-9 ? 0.0 : _roundClean(remaining);
  }

  /// Menghitung sisa hari menuju tanggal kedaluwarsa (berbasis tanggal saja).
  static int daysUntilExpiry({
    required DateTime expiryDate,
    required DateTime today,
  }) {
    final expiryOnly =
        DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    final todayOnly = DateTime(today.year, today.month, today.day);
    return expiryOnly.difference(todayOnly).inDays;
  }

  /// Peringatan kedaluwarsa muncul jika sisa waktu tinggal 3 hari atau kurang.
  static bool isExpiringSoon({
    required DateTime expiryDate,
    required DateTime today,
  }) {
    return daysUntilExpiry(expiryDate: expiryDate, today: today) <=
        expiryWarningDays;
  }

  /// Menambah stok setelah belanja ditandai selesai.
  static double calculateStockAfterShopping({
    required double currentStock,
    required double purchasedAmount,
  }) {
    if (purchasedAmount <= 0) {
      throw ArgumentError('Jumlah belanja harus lebih dari 0.');
    }
    return _roundClean(currentStock + purchasedAmount);
  }

  /// Membuat daftar belanja otomatis dari daftar bahan yang ada.
  static List<ShoppingItem> generateShoppingList(List<Ingredient> ingredients) {
    final items = <ShoppingItem>[];
    for (final ingredient in ingredients) {
      final toBuy = calculateQuantityToBuy(
        currentStock: ingredient.quantity,
        minStock: ingredient.minStock,
      );
      if (toBuy > 0) {
        items.add(
          ShoppingItem(
            ingredient: ingredient,
            quantityToBuy: toBuy,
          ),
        );
      }
    }
    return items;
  }

  /// Menyaring bahan yang hampir atau sudah kedaluwarsa (<= 3 hari).
  static List<Ingredient> getExpiringIngredients(
    List<Ingredient> ingredients, {
    required DateTime today,
  }) {
    final expiring = ingredients
        .where(
          (item) => isExpiringSoon(
            expiryDate: item.expiryDate,
            today: today,
          ),
        )
        .toList();
    expiring.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
    return expiring;
  }

  static double _roundClean(double value) {
    return double.parse(value.toStringAsFixed(6));
  }
}
