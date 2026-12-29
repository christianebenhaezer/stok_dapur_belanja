import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../services/format_helper.dart';
import '../services/pantry_business_rules.dart';

class UsageResult {
  final double amount;
  final String unit;

  const UsageResult({
    required this.amount,
    required this.unit,
  });
}

class UsageDialog extends StatefulWidget {
  final Ingredient ingredient;

  const UsageDialog({
    super.key,
    required this.ingredient,
  });

  @override
  State<UsageDialog> createState() => _UsageDialogState();
}

class _UsageDialogState extends State<UsageDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  late final List<String> _compatibleUnits;
  late String _selectedUnit;

  @override
  void initState() {
    super.initState();
    _compatibleUnits =
        PantryBusinessRules.compatibleUnitsFor(widget.ingredient.unit);
    _selectedUnit = widget.ingredient.unit;
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Jumlah pemakaian wajib diisi.';
    }
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      return 'Masukkan angka lebih dari 0.';
    }
    try {
      PantryBusinessRules.calculateRemainingStock(
        currentStock: widget.ingredient.quantity,
        stockUnit: widget.ingredient.unit,
        usedAmount: parsed,
        usedUnit: _selectedUnit,
      );
    } on StateError {
      return 'Pemakaian melebihi stok tersedia (${FormatHelper.formatNumber(widget.ingredient.quantity)} ${widget.ingredient.unit}).';
    } on ArgumentError catch (e) {
      return e.message?.toString() ?? 'Input tidak valid.';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final parsed =
        double.parse(_amountController.text.trim().replaceAll(',', '.'));
    Navigator.of(context).pop(
      UsageResult(amount: parsed, unit: _selectedUnit),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Catat Pemakaian ${widget.ingredient.name}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stok saat ini: ${FormatHelper.formatNumber(widget.ingredient.quantity)} ${widget.ingredient.unit}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Jumlah dipakai',
                hintText: 'Contoh: 500',
                border: OutlineInputBorder(),
              ),
              validator: _validateAmount,
              autofocus: true,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _selectedUnit,
              decoration: const InputDecoration(
                labelText: 'Satuan pemakaian',
                border: OutlineInputBorder(),
              ),
              items: _compatibleUnits
                  .map(
                    (unit) => DropdownMenuItem(
                      value: unit,
                      child: Text(unit),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedUnit = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
