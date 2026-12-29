import 'package:flutter_test/flutter_test.dart';
import 'package:stok_dapur_belanja/models/ingredient.dart';
import 'package:stok_dapur_belanja/services/pantry_business_rules.dart';

void main() {
  group('Contoh Uji Wajib UAS - Christian Ebenhaezer (2401020020)', () {
    test('Telur 3 butir, stok minimum 10: beli 17 butir', () {
      final qtyToBuy = PantryBusinessRules.calculateQuantityToBuy(
        currentStock: 3,
        minStock: 10,
      );
      expect(qtyToBuy, 17);
    });

    test('Beras 2 kg, dipakai 500 g: sisa 1,5 kg', () {
      final remaining = PantryBusinessRules.calculateRemainingStock(
        currentStock: 2,
        stockUnit: 'kg',
        usedAmount: 500,
        usedUnit: 'g',
      );
      expect(remaining, 1.5);
    });

    test('Susu kedaluwarsa 4 Desember, hari ini 2 Desember: muncul peringatan',
        () {
      final isWarning = PantryBusinessRules.isExpiringSoon(
        expiryDate: DateTime(2026, 12, 4),
        today: DateTime(2026, 12, 2),
      );
      expect(isWarning, isTrue);
    });

    test('Telur 3 butir, dipakai 5: ditolak', () {
      expect(
        () => PantryBusinessRules.calculateRemainingStock(
          currentStock: 3,
          stockUnit: 'butir',
          usedAmount: 5,
          usedUnit: 'butir',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('Pengujian Tambahan Aturan Bisnis & Model', () {
    test('Stok sama dengan atau di atas stok minimum tidak masuk daftar belanja',
        () {
      final qtyToBuy = PantryBusinessRules.calculateQuantityToBuy(
        currentStock: 10,
        minStock: 10,
      );
      expect(qtyToBuy, 0);
    });

    test('Konversi satuan cairan: 1 L = 1.000 ml (dipakai 250 ml sisa 0,75 L)',
        () {
      final remaining = PantryBusinessRules.calculateRemainingStock(
        currentStock: 1,
        stockUnit: 'L',
        usedAmount: 250,
        usedUnit: 'ml',
      );
      expect(remaining, 0.75);
    });

    test('Bahan kedaluwarsa lebih dari 3 hari tidak memunculkan peringatan',
        () {
      final isWarning = PantryBusinessRules.isExpiringSoon(
        expiryDate: DateTime(2026, 12, 10),
        today: DateTime(2026, 12, 2),
      );
      expect(isWarning, isFalse);
    });

    test('Menandai belanja selesai menambah stok dengan benar', () {
      final updatedStock = PantryBusinessRules.calculateStockAfterShopping(
        currentStock: 3,
        purchasedAmount: 17,
      );
      expect(updatedStock, 20);
    });

    test('Serialisasi model Ingredient toMap/fromMap dan toJson/fromJson', () {
      final original = Ingredient(
        id: '1',
        name: 'Beras',
        quantity: 2,
        unit: 'kg',
        minStock: 5,
        expiryDate: DateTime(2026, 12, 31),
      );

      final fromMap = Ingredient.fromMap(original.toMap());
      final fromJson = Ingredient.fromJson(original.toJson());

      expect(fromMap, original);
      expect(fromJson, original);
    });
  });
}
