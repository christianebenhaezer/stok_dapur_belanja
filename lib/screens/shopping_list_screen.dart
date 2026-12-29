import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/format_helper.dart';
import '../services/pantry_provider.dart';
import '../widgets/state_views.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Belanja Otomatis'),
        actions: [
          Consumer<PantryProvider>(
            builder: (context, provider, _) {
              if (provider.shoppingList.isEmpty) {
                return const SizedBox.shrink();
              }
              return TextButton.icon(
                onPressed: () async {
                  await provider.completeAllShoppingItems();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Semua belanja selesai dan stok telah ditambahkan.',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.done_all),
                label: const Text('Selesai Semua'),
              );
            },
          ),
        ],
      ),
      body: Consumer<PantryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingStateView(message: 'Memuat daftar belanja...');
          }

          if (provider.errorMessage != null) {
            return ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.loadIngredients,
            );
          }

          final items = provider.shoppingList;
          if (items.isEmpty) {
            return const EmptyStateView(
              icon: Icons.check_circle_outline,
              title: 'Daftar Belanja Kosong',
              subtitle:
                  'Semua bahan dapur saat ini masih mencukupi batas stok minimum.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              final ingredient = item.ingredient;
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(
                    ingredient.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                                 subtitle: Text(
                 'Stok: ${FormatHelper.formatNumber(ingredient.quantity)} ${ingredient.unit} (Min: ${FormatHelper.formatNumber(ingredient.minStock)} ${ingredient.unit})\n'
                 'Perlu dibeli: ${FormatHelper.formatNumber(item.quantityToBuy)} ${ingredient.unit}',
               ),

                  isThreeLine: true,
                  trailing: FilledButton.tonalIcon(
                    onPressed: () async {
                      await provider.completeShoppingItem(item);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Belanja ${ingredient.name} selesai (+${FormatHelper.formatNumber(item.quantityToBuy)} ${ingredient.unit}).',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Selesai'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
