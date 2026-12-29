import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ingredient.dart';
import '../services/format_helper.dart';
import '../services/pantry_business_rules.dart';
import '../services/pantry_provider.dart';

class IngredientFormScreen extends StatefulWidget {
  final Ingredient? existingIngredient;

  const IngredientFormScreen({
    super.key,
    this.existingIngredient,
  });

  @override
  State<IngredientFormScreen> createState() => _IngredientFormScreenState();
}

class _IngredientFormScreenState extends State<IngredientFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _minStockController;
  late String _selectedUnit;
  DateTime? _expiryDate;
  String? _dateError;
  bool _isSaving = false;

  bool get _isEditing => widget.existingIngredient != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingIngredient;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? FormatHelper.formatNumber(item.quantity) : '',
    );
    _minStockController = TextEditingController(
      text: item != null ? FormatHelper.formatNumber(item.minStock) : '',
    );
    _selectedUnit = item?.unit ?? PantryBusinessRules.supportedUnits.first;
    _expiryDate = item?.expiryDate ??
        DateTime.now().add(const Duration(days: 7));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initial = _expiryDate ?? now.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() {
        _expiryDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _save() async {
    final isValid = _formKey.currentState!.validate();
    if (_expiryDate == null) {
      setState(() => _dateError = 'Tanggal kedaluwarsa wajib dipilih.');
      return;
    }
    if (!isValid) return;

    setState(() => _isSaving = true);
    final provider = context.read<PantryProvider>();
    final quantity =
        double.parse(_quantityController.text.trim().replaceAll(',', '.'));
    final minStock =
        double.parse(_minStockController.text.trim().replaceAll(',', '.'));

    if (_isEditing) {
      final updated = widget.existingIngredient!.copyWith(
        name: _nameController.text.trim(),
        quantity: quantity,
        unit: _selectedUnit,
        minStock: minStock,
        expiryDate: _expiryDate!,
      );
      await provider.updateIngredient(updated);
    } else {
      await provider.addIngredient(
        name: _nameController.text.trim(),
        quantity: quantity,
        unit: _selectedUnit,
        minStock: minStock,
        expiryDate: _expiryDate!,
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isEditing
              ? 'Data bahan berhasil diperbarui.'
              : 'Bahan dapur berhasil ditambahkan.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Bahan Dapur' : 'Tambah Bahan Dapur'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama Bahan',
                hintText: 'Contoh: Beras, Telur, Susu',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama bahan wajib diisi.';
                }
                if (value.trim().length < 2) {
                  return 'Nama bahan minimal 2 karakter.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Stok',
                      hintText: 'Contoh: 2',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Jumlah stok wajib diisi.';
                      }
                      final parsed =
                          double.tryParse(value.trim().replaceAll(',', '.'));
                      if (parsed == null || parsed < 0) {
                        return 'Masukkan angka 0 atau lebih.';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<String>(
                    value: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: 'Satuan',
                      border: OutlineInputBorder(),
                    ),
                    items: PantryBusinessRules.supportedUnits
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
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _minStockController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Stok Minimum ($_selectedUnit)',
                hintText: 'Contoh: 10',
                helperText:
                    'Bahan otomatis masuk daftar belanja jika stok di bawah batas ini.',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Stok minimum wajib diisi.';
                }
                final parsed =
                    double.tryParse(value.trim().replaceAll(',', '.'));
                if (parsed == null || parsed <= 0) {
                  return 'Stok minimum harus lebih dari 0.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickExpiryDate,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tanggal Kedaluwarsa',
                  border: const OutlineInputBorder(),
                  suffixIcon: const Icon(Icons.calendar_today),
                  errorText: _dateError,
                ),
                child: Text(
                  _expiryDate != null
                      ? FormatHelper.formatDate(_expiryDate!)
                      : 'Pilih tanggal',
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Bahan'),
            ),
          ],
        ),
      ),
    );
  }
}
