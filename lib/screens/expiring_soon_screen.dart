import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/format_helper.dart';
import '../services/pantry_business_rules.dart';
import '../services/pantry_provider.dart';
import '../widgets/state_views.dart';
import 'ingredient_detail_screen.dart';

class ExpiringSoonScreen extends StatelessWidget {
  const ExpiringSoonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peringatan Kedaluwarsa'),
      ),
      body: Consumer<PantryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingStateView(
              message: 'Memeriksa tanggal kedaluwarsa...',
            );
          }

          if (provider.errorMessage != null) {
            return ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.loadIngredients,
            );
          }

          final expiring = provider.expiringIngredients;
          if (expiring.isEmpty) {
            return const EmptyStateView(
              icon: Icons.verified_outlined,
              title: 'Semua Bahan Masih Aman',
              subtitle:
                  'Tidak ada bahan dapur yang akan kedaluwarsa dalam 3 hari ke depan.',
            );
          }

          final today = DateTime.now();
          final colorScheme = Theme.of(context).colorScheme;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: expiring.length,
            itemBuilder: (context, index) {
              final ingredient = expiring[index];
              final daysLeft = PantryBusinessRules.daysUntilExpiry(
                expiryDate: ingredient.expiryDate,
                today: today,
              );
              return Card(
                color: colorScheme.errorContainer,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Icon(
                    Icons.warning_amber_rounded,
                    color: colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    ingredient.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  subtitle: Text(
                    'Stok: ${FormatHelper.formatNumber(ingredient.quantity)} ${ingredient.unit} • '
                    '${FormatHelper.formatDate(ingredient.expiryDate)} (${FormatHelper.expiryStatusLabel(daysLeft)})',
                    style: TextStyle(color: colorScheme.onErrorContainer),
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                    color: colorScheme.onErrorContainer,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => IngredientDetailScreen(
                          ingredientId: ingredient.id,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
