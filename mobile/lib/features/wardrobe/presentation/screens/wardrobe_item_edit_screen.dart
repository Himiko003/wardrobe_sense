import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wardrobe_sense/design/design.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/stylist/presentation/providers/stylist_providers.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_enums.dart';
import 'package:wardrobe_sense/features/wardrobe/data/models/wardrobe_item_model.dart';
import 'package:wardrobe_sense/features/wardrobe/presentation/providers/wardrobe_providers.dart';

class WardrobeItemEditScreen extends ConsumerStatefulWidget {
  const WardrobeItemEditScreen({
    required this.item,
    required this.userId,
    super.key,
  });

  final WardrobeItemModel item;
  final String userId;

  @override
  ConsumerState<WardrobeItemEditScreen> createState() =>
      _WardrobeItemEditScreenState();
}

class _WardrobeItemEditScreenState
    extends ConsumerState<WardrobeItemEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _subcategoryController;
  late final TextEditingController _primaryColorController;
  late final TextEditingController _secondaryColorController;
  late final TextEditingController _materialController;
  late final TextEditingController _sizeController;
  late final TextEditingController _brandController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _currencyController;
  late final TextEditingController _notesController;

  late WardrobeCategory _category;
  late WardrobePattern _pattern;
  WardrobeStyle? _style;
  int? _formality;
  late Set<WardrobeSeason> _seasons;
  late Set<WardrobeOccasion> _occasions;
  DateTime? _purchaseDate;
  late bool _isFavorite;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    _nameController = TextEditingController(text: item.name);
    _subcategoryController =
        TextEditingController(text: item.subcategory ?? '');
    _primaryColorController =
        TextEditingController(text: item.primaryColor);
    _secondaryColorController =
        TextEditingController(text: item.secondaryColor ?? '');
    _materialController =
        TextEditingController(text: item.material ?? '');
    _sizeController = TextEditingController(text: item.size ?? '');
    _brandController = TextEditingController(text: item.brand ?? '');
    _purchasePriceController =
        TextEditingController(text: item.purchasePrice ?? '');
    _currencyController = TextEditingController(text: item.currency);
    _notesController = TextEditingController(text: item.notes ?? '');

    _category = item.category;
    _pattern = item.pattern;
    _style = item.style;
    _formality = item.formality;
    _seasons = {...item.seasons};
    _occasions = {...item.occasions};
    _purchaseDate = item.purchaseDate;
    _isFavorite = item.isFavorite;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _subcategoryController.dispose();
    _primaryColorController.dispose();
    _secondaryColorController.dispose();
    _materialController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _purchasePriceController.dispose();
    _currencyController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GlassIconButton(
          icon: Icons.arrow_back,
          tooltip: 'Back',
          size: 40,
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Edit Item',
          style: AppType.display(24, color: AppColors.softBlack),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle('Basic information'),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<WardrobeCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: WardrobeCategory.values
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(_label(value.name)),
                    ),
                  )
                  .toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _category = value);
                      }
                    },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subcategoryController,
              decoration: const InputDecoration(
                labelText: 'Subcategory',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Appearance'),
            TextFormField(
              controller: _primaryColorController,
              decoration: const InputDecoration(
                labelText: 'Primary color',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Primary color is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _secondaryColorController,
              decoration: const InputDecoration(
                labelText: 'Secondary color',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<WardrobePattern>(
              initialValue: _pattern,
              decoration: const InputDecoration(
                labelText: 'Pattern',
                border: OutlineInputBorder(),
              ),
              items: WardrobePattern.values
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text(_label(value.name)),
                    ),
                  )
                  .toList(),
              onChanged: _isSaving
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _pattern = value);
                      }
                    },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _materialController,
              decoration: const InputDecoration(
                labelText: 'Material',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<WardrobeStyle?>(
              initialValue: _style,
              decoration: const InputDecoration(
                labelText: 'Style',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<WardrobeStyle?>(
                  value: null,
                  child: Text('Not specified'),
                ),
                ...WardrobeStyle.values.map(
                  (value) => DropdownMenuItem<WardrobeStyle?>(
                    value: value,
                    child: Text(_label(value.name)),
                  ),
                ),
              ],
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _style = value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              initialValue: _formality,
              decoration: const InputDecoration(
                labelText: 'Formality',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Not specified'),
                ),
                ...List.generate(
                  5,
                  (index) => DropdownMenuItem<int?>(
                    value: index + 1,
                    child: Text('${index + 1} / 5'),
                  ),
                ),
              ],
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _formality = value),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Seasons'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WardrobeSeason.values.map((season) {
                final selected = _seasons.contains(season);
                return FilterChip(
                  label: Text(_label(season.name)),
                  selected: selected,
                  selectedColor: AppColors.deepLuxuryAccent,
                  backgroundColor: AppColors.secondarySurface,
                  checkmarkColor: AppColors.primaryCanvas,
                  side: BorderSide(
                    color: selected
                        ? AppColors.deepLuxuryAccent
                        : AppColors.hairlineDivider,
                  ),
                  labelStyle: AppType.label(
                    size: 11,
                    color: selected
                        ? AppColors.primaryCanvas
                        : AppColors.primaryTypographyInk,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    tracking: 0.6,
                  ),
                  onSelected: _isSaving
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _seasons.add(season);
                            } else {
                              _seasons.remove(season);
                            }
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Occasions'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WardrobeOccasion.values.map((occasion) {
                final selected = _occasions.contains(occasion);
                return FilterChip(
                  label: Text(_label(occasion.name)),
                  selected: selected,
                  selectedColor: AppColors.deepLuxuryAccent,
                  backgroundColor: AppColors.secondarySurface,
                  checkmarkColor: AppColors.primaryCanvas,
                  side: BorderSide(
                    color: selected
                        ? AppColors.deepLuxuryAccent
                        : AppColors.hairlineDivider,
                  ),
                  labelStyle: AppType.label(
                    size: 11,
                    color: selected
                        ? AppColors.primaryCanvas
                        : AppColors.primaryTypographyInk,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    tracking: 0.6,
                  ),
                  onSelected: _isSaving
                      ? null
                      : (selected) {
                          setState(() {
                            if (selected) {
                              _occasions.add(occasion);
                            } else {
                              _occasions.remove(occasion);
                            }
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Purchase information'),
            TextFormField(
              controller: _sizeController,
              decoration: const InputDecoration(
                labelText: 'Size',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _brandController,
              decoration: const InputDecoration(
                labelText: 'Brand',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _purchasePriceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Purchase price',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) {
                  return null;
                }

                if (!RegExp(r'^\d+([.,]\d+)?$').hasMatch(text)) {
                  return 'Enter a valid price';
                }

                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _currencyController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Currency',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Currency is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Purchase date'),
              subtitle: Text(
                _purchaseDate == null
                    ? 'Not specified'
                    : _formatDate(_purchaseDate!),
              ),
              trailing: Wrap(
                children: [
                  if (_purchaseDate != null)
                    IconButton(
                      tooltip: 'Clear purchase date',
                      onPressed: _isSaving
                          ? null
                          : () => setState(() => _purchaseDate = null),
                      icon: const Icon(Icons.clear),
                    ),
                  IconButton(
                    tooltip: 'Choose purchase date',
                    onPressed: _isSaving ? null : _pickPurchaseDate,
                    icon: const Icon(Icons.calendar_today_outlined),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Favorite'),
              value: _isFavorite,
              onChanged: _isSaving
                  ? null
                  : (value) => setState(() => _isFavorite = value),
            ),
            const SizedBox(height: 16),
            _sectionTitle('Notes'),
            TextFormField(
              controller: _notesController,
              minLines: 4,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText: 'Add notes about this item',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: _isSaving ? 'Saving...' : 'Save changes',
              icon: _isSaving ? null : Icons.save_outlined,
              isLoading: _isSaving,
              onPressed: _isSaving ? null : _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }

  Future<void> _pickPurchaseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selected != null && mounted) {
      setState(() => _purchaseDate = selected);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final changes = <String, dynamic>{
      'name': _nameController.text.trim(),
      'category': _wireName(_category.name),
      'subcategory': _nullableText(_subcategoryController.text),
      'primaryColor': _primaryColorController.text.trim(),
      'secondaryColor': _nullableText(_secondaryColorController.text),
      'pattern': _wireName(_pattern.name),
      'material': _nullableText(_materialController.text),
      'style': _style == null ? null : _wireName(_style!.name),
      'formality': _formality,
      'seasons': _seasons.map((value) => _wireName(value.name)).toList(),
      'occasions':
          _occasions.map((value) => _wireName(value.name)).toList(),
      'size': _nullableText(_sizeController.text),
      'brand': _nullableText(_brandController.text),
      'purchasePrice': _nullablePrice(_purchasePriceController.text),
      'currency': _currencyController.text.trim().toUpperCase(),
      'purchaseDate': _purchaseDate?.toIso8601String(),
      'isFavorite': _isFavorite,
      'notes': _nullableText(_notesController.text),
    };

    try {
      final repository = ref.read(wardrobeRepositoryProvider);

      final updatedItem = await repository.updateItem(
        userId: widget.userId,
        itemId: widget.item.id,
        changes: changes,
      );

      ref.invalidate(
        wardrobeListControllerProvider(widget.userId),
      );
      ref.invalidate(wardrobeGapsProvider);
      ref.invalidate(outfitGeneratorProvider);
      ref.invalidate(productCompatibilityProvider);
      ref.invalidate(recommendedProductsProvider);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(updatedItem);
    } catch (_) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save this wardrobe item.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  String? _nullableText(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String? _nullablePrice(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    return trimmed.replaceAll(',', '.');
  }

  String _wireName(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)}_${match.group(2)}',
        )
        .toUpperCase();
  }

  String _label(String value) {
    return value
        .replaceAllMapped(
          RegExp(r'([a-z])([A-Z])'),
          (match) => '${match.group(1)} ${match.group(2)}',
        )
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (part) => part.isEmpty
              ? part
              : '${part[0].toUpperCase()}${part.substring(1)}',
        )
        .join(' ');
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-'
        '${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')}';
  }
}