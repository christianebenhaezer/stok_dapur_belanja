import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/pantry_provider.dart';
import '../widgets/ingredient_card.dart';
import '../widgets/state_views.dart';
import 'ingredient_detail_screen.dart';
import 'ingredient_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stok Dapur'),
      ),
      body: Consumer<PantryProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingStateView(message: 'Memuat stok dapur...');
          }

          if (provider.errorMessage != null) {
            return ErrorStateView(
              message: provider.errorMessage!,
              onRetry: provider.loadIngredients,
            );
          }

          if (provider.ingredients.isEmpty) {
            return EmptyStateView(
              icon: Icons.kitchen_outlined,
              title: 'Belum Ada Bahan Dapur',
              subtitle:
                  'Tambahkan bahan dapur pertamamu untuk memantau stok, daftar belanja otomatis, dan tanggal kedaluwarsa.',
              actionLabel: 'Tambah Bahan',
              onAction: () => _openAddForm(context),
            );
          }

          final filtered = provider.ingredients.where((item) {
            if (_searchQuery.trim().isEmpty) return true;
            return item.name
                .toLowerCase()
                .contains(_searchQuery.trim().toLowerCase());
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    _SummaryChip(
                      label: 'Total',
                      count: provider.ingredients.length,
                      color: Theme.of(context).colorScheme.primaryContainer,
                      textColor:
                          Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 8),
                    _SummaryChip(
                      label: 'Belanja',
                      count: provider.shoppingList.length,
                      color: Theme.of(context).colorScheme.secondaryContainer,
                      textColor:
                          Theme.of(context).colorScheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    _SummaryChip(
                      label: 'Kedaluwarsa',
                      count: provider.expiringIngredients.length,
                      color: Theme.of(context).colorScheme.errorContainer,
                      textColor:
                          Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Cari bahan dapur...',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (value) => setState(() => _searchQuery = value),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.search_off,
                        title: 'Bahan Tidak Ditemukan',
                        subtitle:
                            'Tidak ada bahan yang cocok dengan pencarian "$_searchQuery".',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final ingredient = filtered[index];
                          return IngredientCard(
                            ingredient: ingredient,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => IngredientDetailScreen(
                                    ingredientId: ingredient.id,
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Bahan'),
      ),
    );
  }

  void _openAddForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const IngredientFormScreen(),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color textColor;

  const _SummaryChip({
    required this.label,
    required this.count,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: textColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
