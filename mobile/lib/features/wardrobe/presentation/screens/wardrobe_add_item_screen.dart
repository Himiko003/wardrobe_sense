import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/api_exceptions.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../ai/data/models/clothing_analysis_model.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';
import '../../data/models/create_wardrobe_item_request.dart';
import '../../data/models/wardrobe_enums.dart';
import '../providers/wardrobe_providers.dart';

enum _AiAnalysisStatus {
  idle,
  analyzing,
  aiSuccess,
  fallback,
  failure,
}

class WardrobeAddItemScreen extends ConsumerStatefulWidget {
  const WardrobeAddItemScreen({
    this.userId,
    super.key,
  });

  final String? userId;

  @override
  ConsumerState<WardrobeAddItemScreen> createState() =>
      _WardrobeAddItemScreenState();
}

class _WardrobeAddItemScreenState extends ConsumerState<WardrobeAddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();

  XFile? _selectedImage;
  bool _showPhotoRequiredError = false;
  bool _isAnalyzingImage = false;
  _AiAnalysisStatus _aiStatus = _AiAnalysisStatus.idle;
  String? _aiErrorMessage;
  int _analysisRequestId = 0;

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

  WardrobeCategory _category = WardrobeCategory.tops;
  WardrobePattern _pattern = WardrobePattern.solid;
  WardrobeStyle? _style = WardrobeStyle.casual;
  int? _formality = 2;
  final Set<WardrobeSeason> _seasons = {WardrobeSeason.allSeason};
  final Set<WardrobeOccasion> _occasions = {WardrobeOccasion.casual};
  DateTime? _purchaseDate;
  bool _isFavorite = false;
  bool _isSubmitting = false;

  static const _commonColors = [
    'Black',
    'White',
    'Navy',
    'Grey',
    'Beige',
    'Olive',
    'Brown',
    'Cream',
    'Charcoal',
    'Blue',
  ];

  static const _categorySubcategories = <WardrobeCategory, List<String>>{
    WardrobeCategory.tops: ['T-Shirt', 'Shirt', 'Polo', 'Sweater', 'Hoodie', 'Overshirt'],
    WardrobeCategory.bottoms: ['Jeans', 'Chinos', 'Cargo Pants', 'Shorts', 'Trousers'],
    WardrobeCategory.outerwear: ['Denim Jacket', 'Bomber', 'Blazer', 'Overcoat', 'Windbreaker'],
    WardrobeCategory.footwear: ['Sneakers', 'Boots', 'Loafers', 'Sandals', 'Dress Shoes'],
    WardrobeCategory.accessories: ['Cap', 'Watch', 'Belt', 'Tote Bag', 'Beanie', 'Sunglasses'],
  };

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _subcategoryController = TextEditingController();
    _primaryColorController = TextEditingController(text: 'Black');
    _secondaryColorController = TextEditingController();
    _materialController = TextEditingController();
    _sizeController = TextEditingController();
    _brandController = TextEditingController();
    _purchasePriceController = TextEditingController();
    _currencyController = TextEditingController(text: 'IDR');
    _notesController = TextEditingController();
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

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (picked != null) {
        final requestId = ++_analysisRequestId;
        setState(() {
          _selectedImage = picked;
          _showPhotoRequiredError = false;
          _isAnalyzingImage = true;
          _aiStatus = _AiAnalysisStatus.analyzing;
          _aiErrorMessage = null;
        });

        await _runClothingAnalysis(picked, requestId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not access image: $e')),
        );
      }
    }
  }

  Future<void> _retryAiAnalysis() async {
    final image = _selectedImage;
    if (image == null || _isAnalyzingImage) return;

    final requestId = ++_analysisRequestId;
    setState(() {
      _isAnalyzingImage = true;
      _aiStatus = _AiAnalysisStatus.analyzing;
      _aiErrorMessage = null;
    });

    await _runClothingAnalysis(image, requestId);
  }

  Future<void> _runClothingAnalysis(XFile picked, int requestId) async {
    try {
      final analysis = await ref.read(aiRepositoryProvider).analyzeClothing(
            filePath: picked.path,
            filename: picked.name,
          );

      if (!mounted || requestId != _analysisRequestId) return;

      final source = analysis.analysisSource.trim().toUpperCase();
      setState(() {
        _applyAiAnalysis(analysis);
        _isAnalyzingImage = false;
        _aiStatus = source == 'GEMINI'
            ? _AiAnalysisStatus.aiSuccess
            : _AiAnalysisStatus.fallback;
        _aiErrorMessage = null;
      });
    } catch (err) {
      debugPrint('AI vision analysis error: $err');
      if (!mounted || requestId != _analysisRequestId) return;

      setState(() {
        _isAnalyzingImage = false;
        _aiStatus = _AiAnalysisStatus.failure;
        _aiErrorMessage = _formatAiErrorMessage(err);
      });
    }
  }

  String _formatSubmitErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        return ApiException.fromResponseData(
          statusCode,
          error.response?.data,
        ).message;
      }
      return 'Unable to reach server. Please check your connection.';
    }
    return error.toString();
  }

  String _formatAiErrorMessage(Object error) {
    if (error is ApiException) {
      return error.message;
    }
    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      if (statusCode != null) {
        return ApiException.fromResponseData(
          statusCode,
          error.response?.data,
        ).message;
      }
      return 'Unable to reach AI clothing analyzer. You can retry or enter metadata manually.';
    }
    return 'AI clothing analysis could not be completed. You can retry or enter metadata manually.';
  }

  void _applyAiAnalysis(ClothingAnalysisModel analysis) {
    if (_nameController.text.trim().isEmpty && analysis.name.isNotEmpty) {
      _nameController.text = analysis.name;
    }
    if (_subcategoryController.text.trim().isEmpty &&
        analysis.subcategory.isNotEmpty) {
      _subcategoryController.text = analysis.subcategory;
    }
    if ((_primaryColorController.text.trim().isEmpty ||
            _primaryColorController.text.trim() == 'Black') &&
        analysis.primaryColor.isNotEmpty) {
      _primaryColorController.text = analysis.primaryColor;
    }
    if (_secondaryColorController.text.trim().isEmpty &&
        analysis.secondaryColor != null &&
        analysis.secondaryColor!.isNotEmpty) {
      _secondaryColorController.text = analysis.secondaryColor!;
    }
    if (_materialController.text.trim().isEmpty &&
        analysis.material.isNotEmpty) {
      _materialController.text = analysis.material;
    }

    final matchedCategory = WardrobeCategory.values.where(
      (c) => c.name.toUpperCase() == analysis.category.toUpperCase(),
    ).firstOrNull;
    if (matchedCategory != null) {
      _category = matchedCategory;
    }

    final matchedPattern = WardrobePattern.values.where(
      (p) => p.name.toUpperCase() == analysis.pattern.toUpperCase(),
    ).firstOrNull;
    if (matchedPattern != null) {
      _pattern = matchedPattern;
    }

    final targetStyle = analysis.style.replaceAll('_', '').toUpperCase();
    final matchedStyle = WardrobeStyle.values.where(
      (s) =>
          s.name.toUpperCase() == targetStyle ||
          s.name.toUpperCase() == analysis.style.toUpperCase(),
    ).firstOrNull;
    if (matchedStyle != null) {
      _style = matchedStyle;
    }

    _formality = analysis.formality.clamp(1, 5);

    if (analysis.seasons.isNotEmpty) {
      _seasons.clear();
      for (final s in analysis.seasons) {
        final targetSeason = s.replaceAll('_', '').toUpperCase();
        final matched = WardrobeSeason.values.where(
          (val) =>
              val.name.toUpperCase() == targetSeason ||
              val.name.toUpperCase() == s.toUpperCase(),
        ).firstOrNull;
        if (matched != null) {
          _seasons.add(matched);
        }
      }
      if (_seasons.isEmpty) _seasons.add(WardrobeSeason.allSeason);
    }

    if (analysis.occasions.isNotEmpty) {
      _occasions.clear();
      for (final o in analysis.occasions) {
        final targetOccasion = o.replaceAll('_', '').toUpperCase();
        final matched = WardrobeOccasion.values.where(
          (val) =>
              val.name.toUpperCase() == targetOccasion ||
              val.name.toUpperCase() == o.toUpperCase(),
        ).firstOrNull;
        if (matched != null) {
          _occasions.add(matched);
        }
      }
      if (_occasions.isEmpty) _occasions.add(WardrobeOccasion.casual);
    }

    if (_notesController.text.trim().isEmpty && analysis.notes.isNotEmpty) {
      _notesController.text = analysis.notes;
    }
  }

  void _showImageSourceModal() {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Add Garment Photo',
                  style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a photo'),
                  subtitle: const Text('Capture with device camera'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from gallery'),
                  subtitle: const Text('Select an existing photo'),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
                if (_selectedImage != null)
                  ListTile(
                    leading: const Icon(Icons.delete_outline, color: Colors.red),
                    title: const Text('Remove photo', style: TextStyle(color: Colors.red)),
                    onTap: () {
                      Navigator.of(ctx).pop();
                      setState(() => _selectedImage = null);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickPurchaseDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );

    if (picked != null) {
      setState(() => _purchaseDate = picked);
    }
  }

  Future<void> _submit() async {
    final hasPhoto = _selectedImage != null;
    final formValid = _formKey.currentState!.validate();
    if (!hasPhoto) {
      setState(() => _showPhotoRequiredError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 3),
          content: Text('Please add a garment photo before saving.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }
    if (!formValid) {
      return;
    }

    final effectiveUserId =
        widget.userId ?? ref.read(authControllerProvider).userId;

    if (effectiveUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User session required')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final repository = ref.read(wardrobeRepositoryProvider);

      final priceText = _purchasePriceController.text.trim();
      final price = priceText.isEmpty ? null : priceText.replaceAll(',', '.');

      final currencyText = _currencyController.text.trim().toUpperCase();
      final request = CreateWardrobeItemRequest(
        name: _nameController.text.trim(),
        category: _category,
        subcategory: _subcategoryController.text.trim().isEmpty
            ? null
            : _subcategoryController.text.trim(),
        primaryColor: _primaryColorController.text.trim(),
        secondaryColor: _secondaryColorController.text.trim().isEmpty
            ? null
            : _secondaryColorController.text.trim(),
        pattern: _pattern,
        material: _materialController.text.trim().isEmpty
            ? null
            : _materialController.text.trim(),
        style: _style,
        formality: _formality,
        seasons: _seasons.isEmpty ? null : _seasons.toList(),
        occasions: _occasions.isEmpty ? null : _occasions.toList(),
        size: _sizeController.text.trim().isEmpty
            ? null
            : _sizeController.text.trim(),
        brand: _brandController.text.trim().isEmpty
            ? null
            : _brandController.text.trim(),
        purchasePrice: price,
        currency: currencyText.isEmpty ? null : currencyText,
        purchaseDate: _purchaseDate,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      var created = await repository.createItem(request);

      if (_isFavorite && !created.isFavorite) {
        created = await repository.updateItem(
          userId: effectiveUserId,
          itemId: created.id,
          changes: const <String, dynamic>{'isFavorite': true},
        );
      }

      // If an image was selected, upload it
      if (_selectedImage != null) {
        try {
          await repository.uploadImage(
            userId: effectiveUserId,
            itemId: created.id,
            filePath: _selectedImage!.path,
            filename: _selectedImage!.name,
          );
        } catch (uploadError) {
          // Non-fatal if image upload fails after item creation
          debugPrint('Image upload failed: $uploadError');
        }
      }

      // Invalidate wardrobe list, gaps, and outfit generator caches
      ref.invalidate(wardrobeListControllerProvider(effectiveUserId));
      ref.invalidate(wardrobeGapsProvider);
      ref.invalidate(outfitGeneratorProvider);
      ref.invalidate(productCompatibilityProvider);
      ref.invalidate(recommendedProductsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Added "${created.name}" to your wardrobe'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        final message = _formatSubmitErrorMessage(e);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 4),
            content: Text('Failed to add item: $message'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.deepOlive),
          tooltip: context.l10n.backButton,
          onPressed: () => context.pop(),
        ),
        title: Text(
          context.l10n.addGarmentTitle,
          style: AppType.heading(22, weight: FontWeight.w600, color: AppColors.deepOlive),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          children: [
            // Image Upload Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImagePicker(theme),
                if (_showPhotoRequiredError && _selectedImage == null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Garment photo is required',
                        style: AppType.body(
                          12.5,
                          color: AppColors.danger,
                          weight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            const SizedBox(height: 24),

            // AI Insight Banner (when image picked)
            if (_selectedImage != null) _buildAiAnalysisBanner(theme),

            // Basic Information
            _sectionHeader(context.l10n.basicInformation),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${context.l10n.garmentNameLabel} *',
                hintText: context.l10n.garmentNameHint,
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Category Selection
            DropdownButtonFormField<WardrobeCategory>(
              initialValue: _category,
              decoration: InputDecoration(
                labelText: '${context.l10n.categoryLabel} *',
                border: const OutlineInputBorder(),
              ),
              items: WardrobeCategory.values.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(_label(cat.name)),
                );
              }).toList(),
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() {
                          _category = value;
                          _subcategoryController.clear();
                        });
                      }
                    },
            ),
            const SizedBox(height: 12),

            // Subcategory with chips
            TextFormField(
              controller: _subcategoryController,
              decoration: InputDecoration(
                labelText: context.l10n.subcategoryLabel,
                hintText: 'e.g. T-Shirt, Chinos, Denim Jacket',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            _buildSubcategorySuggestions(),
            const SizedBox(height: 20),

            // Color & Material
            _sectionHeader(context.l10n.materialLabel),
            const SizedBox(height: 12),
            TextFormField(
              controller: _primaryColorController,
              decoration: InputDecoration(
                labelText: '${context.l10n.primaryColorLabel} *',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Primary color is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            _buildColorSuggestions(),
            const SizedBox(height: 16),

            TextFormField(
              controller: _secondaryColorController,
              decoration: InputDecoration(
                labelText: context.l10n.secondaryColorLabel,
                hintText: 'e.g. White, Red accents',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<WardrobePattern>(
              initialValue: _pattern,
              decoration: const InputDecoration(
                labelText: 'Pattern',
                border: OutlineInputBorder(),
              ),
              items: WardrobePattern.values.map((pat) {
                return DropdownMenuItem(
                  value: pat,
                  child: Text(_label(pat.name)),
                );
              }).toList(),
              onChanged: _isSubmitting
                  ? null
                  : (value) {
                      if (value != null) {
                        setState(() => _pattern = value);
                      }
                    },
            ),
            const SizedBox(height: 16),

            TextFormField(
              controller: _materialController,
              decoration: InputDecoration(
                labelText: context.l10n.materialLabel,
                hintText: 'e.g. 100% Cotton, Linen, Wool',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Style & Formality
            _sectionHeader('Style & Occasion Context'),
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
                  (s) => DropdownMenuItem<WardrobeStyle?>(
                    value: s,
                    child: Text(_label(s.name)),
                  ),
                ),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (val) => setState(() => _style = val),
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<int?>(
              initialValue: _formality,
              decoration: const InputDecoration(
                labelText: 'Formality Level (1: Casual → 5: Black Tie)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Not specified'),
                ),
                ...List.generate(
                  5,
                  (i) => DropdownMenuItem<int?>(
                    value: i + 1,
                    child: Text('${i + 1} - ${_formalityLabel(i + 1)}'),
                  ),
                ),
              ],
              onChanged: _isSubmitting
                  ? null
                  : (val) => setState(() => _formality = val),
            ),
            const SizedBox(height: 16),

            Text(
              'Seasons',
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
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
                  onSelected: _isSubmitting
                      ? null
                      : (val) {
                          setState(() {
                            if (val) {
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

            Text(
              'Suitable Occasions',
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: WardrobeOccasion.values.map((occ) {
                final selected = _occasions.contains(occ);
                return FilterChip(
                  label: Text(_label(occ.name)),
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
                  onSelected: _isSubmitting
                      ? null
                      : (val) {
                          setState(() {
                            if (val) {
                              _occasions.add(occ);
                            } else {
                              _occasions.remove(occ);
                            }
                          });
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // Sizing & Purchase Details
            _sectionHeader('${context.l10n.brandLabel} & ${context.l10n.sizeLabel}'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _brandController,
                    decoration: InputDecoration(
                      labelText: context.l10n.brandLabel,
                      hintText: 'e.g. Uniqlo',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _sizeController,
                    decoration: InputDecoration(
                      labelText: context.l10n.sizeLabel,
                      hintText: 'e.g. L, 32',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _purchasePriceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: context.l10n.purchasePriceLabel,
                      hintText: 'e.g. 299000',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _currencyController,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Currency',
                      hintText: 'IDR',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final trimmed = (value ?? '').trim().toUpperCase();
                      if (trimmed.isEmpty) return null;
                      if (!RegExp(r'^[A-Z]{3}$').hasMatch(trimmed)) {
                        return 'Use 3 letters (e.g. IDR)';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Purchase Date'),
              subtitle: Text(
                _purchaseDate == null
                    ? 'Not specified'
                    : DateFormat('MMM d, yyyy').format(_purchaseDate!),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.calendar_today_outlined),
                onPressed: _isSubmitting ? null : _pickPurchaseDate,
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Favorite'),
              value: _isFavorite,
              onChanged: _isSubmitting
                  ? null
                  : (val) => setState(() => _isFavorite = val),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _notesController,
              minLines: 2,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes',
                hintText: 'Fit, care instructions, or styling tips',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 32),

            PrimaryButton(
              label: context.l10n.addToWardrobe,
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showCategoryEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Category',
                  style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: WardrobeCategory.values.map((cat) {
                    final isSel = _category == cat;
                    return ChoiceChip(
                      label: Text(_label(cat.name)),
                      selected: isSel,
                      selectedColor: AppColors.sageSurfaceTint,
                      backgroundColor: AppColors.warmStone,
                      labelStyle: TextStyle(
                        color: isSel ? AppColors.deepOlive : AppColors.botanicalCharcoal,
                        fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                      ),
                      side: BorderSide(
                        color: isSel ? AppColors.lightSage : AppColors.hairline,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _category = cat;
                            _subcategoryController.clear();
                          });
                          Navigator.of(ctx).pop();
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showColorEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Primary Color',
                  style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _commonColors.map((c) {
                    final isSel =
                        _primaryColorController.text.toLowerCase() ==
                            c.toLowerCase();
                    return ChoiceChip(
                      label: Text(c),
                      selected: isSel,
                      selectedColor: AppColors.sageSurfaceTint,
                      backgroundColor: AppColors.warmStone,
                      labelStyle: TextStyle(
                        color: isSel ? AppColors.deepOlive : AppColors.botanicalCharcoal,
                        fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                      ),
                      side: BorderSide(
                        color: isSel ? AppColors.lightSage : AppColors.hairline,
                      ),
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _primaryColorController.text = c;
                          });
                          Navigator.of(ctx).pop();
                        }
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showMaterialEditSheet() {
    final tempCtrl = TextEditingController(text: _materialController.text);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit Garment Material',
                style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tempCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Material',
                  hintText: 'e.g. 100% Cotton, Linen, Wool',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Cotton',
                  'Linen',
                  'Wool',
                  'Silk',
                  'Denim',
                  'Cashmere',
                  'Leather',
                ].map((mat) {
                  return ActionChip(
                    label: Text(mat),
                    backgroundColor: AppColors.warmStone,
                    side: const BorderSide(color: AppColors.hairline),
                    onPressed: () {
                      tempCtrl.text = mat;
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Save Material',
                onPressed: () {
                  setState(() {
                    _materialController.text = tempCtrl.text;
                  });
                  Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSeasonEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Suitable Seasons',
                      style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: WardrobeSeason.values.map((season) {
                        final selected = _seasons.contains(season);
                        return FilterChip(
                          label: Text(_label(season.name)),
                          selected: selected,
                          selectedColor: AppColors.sageSurfaceTint,
                          backgroundColor: AppColors.warmStone,
                          checkmarkColor: AppColors.deepOlive,
                          labelStyle: TextStyle(
                            color: selected ? AppColors.deepOlive : AppColors.botanicalCharcoal,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          side: BorderSide(
                            color: selected ? AppColors.lightSage : AppColors.hairline,
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                _seasons.add(season);
                              } else {
                                _seasons.remove(season);
                              }
                            });
                            setModalState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showOccasionEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Suitable Occasions',
                      style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: WardrobeOccasion.values.map((occ) {
                        final selected = _occasions.contains(occ);
                        return FilterChip(
                          label: Text(_label(occ.name)),
                          selected: selected,
                          selectedColor: AppColors.sageSurfaceTint,
                          backgroundColor: AppColors.warmStone,
                          checkmarkColor: AppColors.deepOlive,
                          labelStyle: TextStyle(
                            color: selected ? AppColors.deepOlive : AppColors.botanicalCharcoal,
                            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                          side: BorderSide(
                            color: selected ? AppColors.lightSage : AppColors.hairline,
                          ),
                          onSelected: (val) {
                            setState(() {
                              if (val) {
                                _occasions.add(occ);
                              } else {
                                _occasions.remove(occ);
                              }
                            });
                            setModalState(() {});
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFormalityEditSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Formality Calibration',
                  style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                ),
                const SizedBox(height: 16),
                ...[1, 2, 3, 4, 5].map((lvl) {
                  final isSel = _formality == lvl;
                  return ListTile(
                    title: Text(
                      _formalityLabel(lvl),
                      style: AppType.body(14, weight: isSel ? FontWeight.w700 : FontWeight.w400, color: isSel ? AppColors.deepOlive : AppColors.botanicalCharcoal),
                    ),
                    trailing: isSel
                        ? const Icon(Icons.check, color: AppColors.deepOlive)
                        : null,
                    onTap: () {
                      setState(() => _formality = lvl);
                      Navigator.of(ctx).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showConfidenceInfoSheet() {
    final (badgeTitle, heading, body) = switch (_aiStatus) {
      _AiAnalysisStatus.aiSuccess => (
          'AI ANALYZED • GEMINI',
          'AI-Assisted Attribute Suggestions',
          'Attributes were suggested from the uploaded garment photo. Please review and refine any pill or field—especially material and sizing—before saving.',
        ),
      _AiAnalysisStatus.fallback => (
          'ESTIMATED FALLBACK',
          'Local Fallback Estimate',
          'Live Gemini Vision was not active for this request, so baseline category suggestions were prefilled. Review and customize all attributes before saving.',
        ),
      _AiAnalysisStatus.failure => (
          'AI ANALYSIS UNAVAILABLE',
          'Manual Metadata Entry',
          _aiErrorMessage ??
              'Automatic garment analysis did not succeed. You can retry analysis or fill in all attributes manually below.',
        ),
      _AiAnalysisStatus.analyzing => (
          'ANALYZING...',
          'Analyzing Garment Photo',
          'Inspecting your garment photo for category, color, and styling suggestions.',
        ),
      _AiAnalysisStatus.idle => (
          'MANUAL ENTRY',
          'Garment Attributes',
          'Tap any attribute chip or edit the form fields below to configure your garment.',
        ),
    };

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.warmIvory,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _aiStatus == _AiAnalysisStatus.failure
                            ? AppColors.danger
                            : AppColors.lightSage,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      badgeTitle,
                      style: AppType.label(size: 11, color: AppColors.deepOlive, weight: FontWeight.w700, tracking: 1.0),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  heading,
                  style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
                ),
                const SizedBox(height: 8),
                Text(
                  body,
                  style: AppType.body(13.5, color: AppColors.mutedSageGray, height: 1.4),
                ),
                const SizedBox(height: 20),
                PrimaryButton(
                  label: 'Got it',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCuratorChip({
    required String label,
    required String value,
    required VoidCallback onTap,
    required bool isSage,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSage ? AppColors.sageSurfaceTint : AppColors.warmIvory,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: AppColors.hairline),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$label: ',
              style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w500, tracking: 0.8),
            ),
            Text(
              value,
              style: AppType.body(12, weight: FontWeight.w600, color: AppColors.deepOlive),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.edit_outlined,
              size: 11,
              color: AppColors.mutedSageGray,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(ThemeData theme) {
    if (_selectedImage != null) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.warmStone,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairline),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppColors.deepOlive,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'ARCHIVAL INSPECTION',
                      style: AppType.label(size: 10, color: AppColors.mutedSageGray, weight: FontWeight.w600, tracking: 1.2),
                    ),
                  ],
                ),
                InkWell(
                  onTap: _showImageSourceModal,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      children: [
                        const Icon(Icons.refresh, size: 14, color: AppColors.deepOlive),
                        const SizedBox(width: 4),
                        Text(
                          'REPLACE',
                          style: AppType.label(size: 10, color: AppColors.deepOlive, weight: FontWeight.w600, tracking: 1.0),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 3 / 4,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    kIsWeb
                        ? Image.network(_selectedImage!.path, fit: BoxFit.cover)
                        : Image.file(File(_selectedImage!.path), fit: BoxFit.cover),
                    if (_isAnalyzingImage)
                      Container(
                        color: AppColors.deepOlive.withValues(alpha: 0.65),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.warmIvory,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'ANALYZING TEXTILE & SILHOUETTE',
                                style: AppType.label(size: 11, color: AppColors.warmIvory, weight: FontWeight.w600, tracking: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: _showImageSourceModal,
      borderRadius: BorderRadius.circular(4),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.warmStone,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: AppColors.hairline, width: 1.0),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: AppColors.sageSurfaceTint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_outlined,
                size: 26,
                color: AppColors.deepOlive,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Add Garment Photo',
              style: AppType.heading(20, weight: FontWeight.w600, color: AppColors.deepOlive),
            ),
            const SizedBox(height: 4),
            Text(
              'ARCHIVAL CAPTURE • TAP TO UPLOAD',
              style: AppType.label(size: 10, color: AppColors.mutedSageGray, tracking: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAiAnalysisBanner(ThemeData theme) {
    final seasonsDisplay = _seasons.isEmpty
        ? 'All-Season'
        : _seasons.map((s) => _label(s.name)).join(', ');
    final occasionsDisplay = _occasions.isEmpty
        ? 'Casual'
        : _occasions.map((o) => _label(o.name)).join(', ');
    final materialDisplay = _materialController.text.isNotEmpty
        ? _materialController.text
        : 'Unspecified';

    final (badgeLabel, badgeBg, badgeBorder, badgeTextColor, subtitleText) =
        switch (_aiStatus) {
      _AiAnalysisStatus.analyzing => (
          'ANALYZING...',
          AppColors.sageSurfaceTint,
          AppColors.hairline,
          AppColors.deepOlive,
          'Analyzing garment photo for attribute suggestions...',
        ),
      _AiAnalysisStatus.aiSuccess => (
          'AI ANALYZED',
          AppColors.sageSurfaceTint,
          AppColors.hairline,
          AppColors.deepOlive,
          'AI-suggested attributes from your garment photo. Review and tap any pill to adjust before saving.',
        ),
      _AiAnalysisStatus.fallback => (
          'ESTIMATED FALLBACK',
          AppColors.warmIvory,
          AppColors.warning,
          AppColors.warning,
          'Local fallback estimate applied because live AI Vision was inactive. Please verify attributes below.',
        ),
      _AiAnalysisStatus.failure => (
          'AI ANALYSIS UNAVAILABLE',
          AppColors.dangerTint,
          AppColors.danger,
          AppColors.danger,
          _aiErrorMessage ??
              'AI analysis could not be completed. You can retry or enter metadata manually below.',
        ),
      _AiAnalysisStatus.idle => (
          'MANUAL ENTRY',
          AppColors.sageSurfaceTint,
          AppColors.hairline,
          AppColors.deepOlive,
          'Tap any pill below or edit the form fields directly.',
        ),
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warmStone,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Curator's Analysis",
                style: AppType.heading(22, weight: FontWeight.w600, color: AppColors.deepOlive, italic: true),
              ),
              InkWell(
                onTap: _showConfidenceInfoSheet,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: badgeBorder),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        badgeLabel,
                        style: AppType.label(size: 9.5, color: badgeTextColor, weight: FontWeight.w600, tracking: 1.0),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.info_outline,
                        size: 11,
                        color: badgeTextColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            subtitleText,
            style: AppType.body(12, color: _aiStatus == _AiAnalysisStatus.failure
                  ? AppColors.danger
                  : AppColors.mutedSageGray, height: 1.4),
          ),
          if (_aiStatus == _AiAnalysisStatus.failure &&
              _selectedImage != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _isAnalyzingImage ? null : _retryAiAnalysis,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry AI Analysis'),
              ),
            ),
          ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildCuratorChip(
              label: 'Category',
              value: _label(_category.name),
              onTap: _showCategoryEditSheet,
              isSage: true,
            ),
            _buildCuratorChip(
              label: 'Color',
              value: _primaryColorController.text.isNotEmpty
                  ? _primaryColorController.text
                  : 'Unspecified',
              onTap: _showColorEditSheet,
              isSage: false,
            ),
            _buildCuratorChip(
              label: 'Material',
              value: materialDisplay,
              onTap: _showMaterialEditSheet,
              isSage: true,
            ),
            _buildCuratorChip(
              label: 'Season',
              value: seasonsDisplay,
              onTap: _showSeasonEditSheet,
              isSage: false,
            ),
            _buildCuratorChip(
              label: 'Occasion',
              value: occasionsDisplay,
              onTap: _showOccasionEditSheet,
              isSage: true,
            ),
            _buildCuratorChip(
              label: 'Formality',
              value: 'Lvl ${_formality ?? 2}',
              onTap: _showFormalityEditSheet,
              isSage: false,
            ),
          ],
        ),
        ],
      ),
    );
  }

  Widget _buildSubcategorySuggestions() {
    final suggestions = _categorySubcategories[_category] ?? [];
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: suggestions.map((sub) {
        return ActionChip(
          label: Text(sub, style: const TextStyle(fontSize: 12)),
          backgroundColor: AppColors.warmStone,
          side: const BorderSide(color: AppColors.hairline),
          onPressed: () {
            setState(() {
              _subcategoryController.text = sub;
              if (_nameController.text.trim().isEmpty) {
                _nameController.text = '${_primaryColorController.text} $sub';
              }
            });
          },
        );
      }).toList(),
    );
  }

  Widget _buildColorSuggestions() {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: _commonColors.map((color) {
        final isSelected =
            _primaryColorController.text.toLowerCase() == color.toLowerCase();
        return ChoiceChip(
          label: Text(color, style: const TextStyle(fontSize: 12)),
          selected: isSelected,
          selectedColor: AppColors.sageSurfaceTint,
          backgroundColor: AppColors.warmStone,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.deepOlive : AppColors.botanicalCharcoal,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
          side: BorderSide(
            color: isSelected ? AppColors.lightSage : AppColors.hairline,
          ),
          onSelected: (selected) {
            if (selected) {
              setState(() {
                _primaryColorController.text = color;
              });
            }
          },
        );
      }).toList(),
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: Text(
        title,
        style: AppType.heading(18, weight: FontWeight.w600, color: AppColors.deepOlive),
      ),
    );
  }

  static String _formalityLabel(int level) {
    return switch (level) {
      1 => 'Ultra Casual (Loungewear, Gym)',
      2 => 'Casual (Campus, Errands)',
      3 => 'Smart Casual (Dinner, Office)',
      4 => 'Business Formal (Suits, Blazers)',
      5 => 'Black Tie / Evening',
      _ => 'Level $level',
    };
  }

  static String _label(String raw) {
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
