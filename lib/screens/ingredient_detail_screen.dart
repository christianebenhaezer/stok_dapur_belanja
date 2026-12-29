import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ingredient.dart';
import '../services/format_helper.dart';
import '../services/pantry_business_rules.dart';
import '../services/pantry_provider.dart';
import '../widgets/state_views.dart';
import '../widgets/usage_dialog.dart';
import 'ingredient_form_screen.dart';

class IngredientDetailScreen extends StatelessWidget {
  final String ingredientId;

  const IngredientDetailScreen({
    super.key,
    required this.ingredientId,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<PantryProvider>(
      builder: (context, provider, _) {
        final ingredient = provider.getById(ingredientId);

        if (ingredient == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Bahan')),
            body: const EmptyStateView(
              icon: Icons.inventory_2_outlined,
              title: 'Bahan Tidak Ditemukan',
              subtitle: 'Data bahan ini mungkin sudah dihapus.',
            ),
          );
        }

        final today = DateTime.now();
        final daysLeft = PantryBusinessRules.daysUntilExpiry(
          expiryDate: ingredient.expiryDate,
          today: today,
        );
        final isExpiring = PantryBusinessRules.isExpiringSoon(
          expiryDate: ingredient.expiryDate,
          today: today,
        );
        final qtyToBuy = PantryBusinessRules.calculateQuantityToBuy(
          currentStock: ingredient.quantity,
          minStock: ingredient.minStock,
        );
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            title: Text(ingredient.name),
            actions: [
              IconButton(
                tooltip: 'Ubah bahan',
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => IngredientFormScreen(
                        existingIngredient: ingredient,
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: 'Hapus bahan',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, provider, ingredient),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stok Saat Ini',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${FormatHelper.formatNumber(ingredient.quantity)} ${ingredient.unit}',
                        style:
                            Theme.of(context).textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: qtyToBuy > 0
                                      ? colorScheme.error
                                      : colorScheme.primary,
                                ),
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        label: 'Stok Minimum',
                        value:
                            '${FormatHelper.formatNumber(ingredient.minStock)} ${ingredient.unit}',
                      ),
                      _DetailRow(
                        label: 'Tanggal Kedaluwarsa',
                        value: FormatHelper.formatDate(ingredient.expiryDate),
                      ),
                      _DetailRow(
                        label: 'Status Kedaluwarsa',
                        value: FormatHelper.expiryStatusLabel(daysLeft),
                      ),
                    ],
                  ),
                ),
              ),
              if (isExpiring) ...[
                const SizedBox(height: 12),
                Card(
                  color: colorScheme.errorContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      color: colorScheme.onErrorContainer,
                    ),
                    title: Text(
                      'Peringatan Kedaluwarsa',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                    subtitle: Text(
                      'Bahan ini ${FormatHelper.expiryStatusLabel(daysLeft).toLowerCase()}. Segera gunakan sebelum rusak.',
                      style: TextStyle(color: colorScheme.onErrorContainer),
                    ),
                  ),
                ),
              ],
              if (qtyToBuy > 0) ...[
                const SizedBox(height: 12),
                Card(
                  color: colorScheme.secondaryContainer,
                  child: ListTile(
                    leading: Icon(
                      Icons.shopping_cart_outlined,
                      color: colorScheme.onSecondaryContainer,
                    ),
                    title: Text(
                      'Masuk Daftar Belanja Otomatis',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSecondaryContainer,
                      ),
                    ),
                    subtitle: Text(
                      'Perlu dibeli: ${FormatHelper.formatNumber(qtyToBuy)} ${ingredient.unit} (2 × stok minimum − stok sekarang).',
                      style:
                          TextStyle(color: colorScheme.onSecondaryContainer),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: ingredient.quantity <= 0
                    ? null
                    : () => _openUsageDialog(context, provider, ingredient),
                icon: const Icon(Icons.remove_circle_outline),
                label: const Text('Catat Pemakaian Bahan'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openUsageDialog(
    BuildContext context,
    PantryProvider provider,
    Ingredient ingredient,
  ) async {
    final result = await showDialog<UsageResult>(
      context: context,
      builder: (_) => UsageDialog(ingredient: ingredient),
    );
    if (result == null) return;

    try {
      await provider.recordUsage(
        ingredientId: ingredient.id,
        usedAmount: result.amount,
        usedUnit: result.unit,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pemakaian ${FormatHelper.formatNumber(result.amount)} ${result.unit} berhasil dicatat.',
          ),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    PantryProvider provider,
    Ingredient ingredient,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Bahan?'),
        content: Text(
          'Yakin ingin menghapus "${ingredient.name}" dari stok dapur?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await provider.deleteIngredient(ingredient.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('"${ingredient.name}" telah dihapus.')),
    );
    Navigator.of(context).pop();
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
