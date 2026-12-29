import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../services/format_helper.dart';
import '../services/pantry_business_rules.dart';

class IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onTap;

  const IngredientCard({
    super.key,
    required this.ingredient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final today = DateTime.now();
    final isLowStock = PantryBusinessRules.needsRestock(
      currentStock: ingredient.quantity,
      minStock: ingredient.minStock,
    );
    final daysLeft = PantryBusinessRules.daysUntilExpiry(
      expiryDate: ingredient.expiryDate,
      today: today,
    );
    final isExpiring = PantryBusinessRules.isExpiringSoon(
      expiryDate: ingredient.expiryDate,
      today: today,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ingredient.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Text(
                    '${FormatHelper.formatNumber(ingredient.quantity)} ${ingredient.unit}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isLowStock
                              ? colorScheme.error
                              : colorScheme.primary,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Stok min: ${FormatHelper.formatNumber(ingredient.minStock)} ${ingredient.unit} • Kedaluwarsa: ${FormatHelper.formatDate(ingredient.expiryDate)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
              ),
              if (isLowStock || isExpiring) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (isLowStock)
                      Chip(
                        avatar: Icon(
                          Icons.shopping_cart_outlined,
                          size: 16,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        label: const Text('Perlu Belanja'),
                        backgroundColor: colorScheme.secondaryContainer,
                        visualDensity: VisualDensity.compact,
                      ),
                    if (isExpiring)
                      Chip(
                        avatar: Icon(
                          Icons.warning_amber_rounded,
                          size: 16,
                          color: colorScheme.onErrorContainer,
                        ),
                        label: Text(FormatHelper.expiryStatusLabel(daysLeft)),
                        backgroundColor: colorScheme.errorContainer,
                        labelStyle: TextStyle(
                          color: colorScheme.onErrorContainer,
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
