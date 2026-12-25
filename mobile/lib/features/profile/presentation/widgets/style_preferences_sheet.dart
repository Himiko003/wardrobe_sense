import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../auth/data/models/user_preferences.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';

class StylePreferencesSheet extends ConsumerStatefulWidget {
  const StylePreferencesSheet({
    super.key,
    required this.initialPreferences,
  });

  final UserPreferences? initialPreferences;

  static Future<void> show(
    BuildContext context, {
    UserPreferences? initialPreferences,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => StylePreferencesSheet(
        initialPreferences: initialPreferences,
      ),
    );
  }

  @override
  ConsumerState<StylePreferencesSheet> createState() =>
      _StylePreferencesSheetState();
}

class _StylePreferencesSheetState extends ConsumerState<StylePreferencesSheet> {
  static const List<({String code, String label})> _styleOptions = [
    (code: 'MINIMAL', label: 'Minimal'),
    (code: 'CASUAL', label: 'Casual'),
    (code: 'SMART_CASUAL', label: 'Smart Casual'),
    (code: 'STREETWEAR', label: 'Streetwear'),
    (code: 'FORMAL', label: 'Formal'),
    (code: 'WORKWEAR', label: 'Workwear'),
    (code: 'VINTAGE', label: 'Vintage'),
    (code: 'PREPPY', label: 'Preppy'),
    (code: 'SPORTY', label: 'Sporty'),
  ];

  static const List<String> _colorOptions = [
    'Noir Void',
    'Chalk White',
    'Charcoal',
    'Midnight Navy',
    'Ecru Cream',
    'Sand Beige',
    'Military Olive',
    'Espresso',
    'Titanium Gray',
    'Merlot Wine',
    'Indigo Denim',
    'Desert Khaki',
  ];

  static const List<({String code, String label})> _occasionOptions = [
    (code: 'DAILY', label: 'Daily'),
    (code: 'WORK', label: 'Work'),
    (code: 'CASUAL', label: 'Casual'),
    (code: 'CAMPUS', label: 'Campus'),
    (code: 'DINNER', label: 'Dinner'),
    (code: 'FORMAL_EVENT', label: 'Formal Event'),
    (code: 'PARTY', label: 'Party'),
    (code: 'TRAVEL', label: 'Travel'),
    (code: 'OUTDOOR', label: 'Outdoor'),
    (code: 'SPORT', label: 'Sport'),
  ];

  late final Set<String> _selectedStyles;
  late final Set<String> _selectedColors;
  late final Set<String> _selectedOccasions;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final prefs = widget.initialPreferences;
    _selectedStyles = (prefs?.preferredStyles.isNotEmpty ?? false)
        ? prefs!.preferredStyles.map((s) => s.toUpperCase()).toSet()
        : {'MINIMAL', 'CASUAL'};
    _selectedColors = (prefs?.preferredColors.isNotEmpty ?? false)
        ? prefs!.preferredColors.toSet()
        : {'Noir Void', 'Chalk White', 'Charcoal', 'Midnight Navy'};
    _selectedOccasions = (prefs?.occasions.isNotEmpty ?? false)
        ? prefs!.occasions.map((o) => o.toUpperCase()).toSet()
        : {'DAILY', 'WORK', 'CASUAL'};
  }

  void _toggleSelection(Set<String> set, String value) {
    setState(() {
      if (set.contains(value) && set.length > 1) {
        set.remove(value);
      } else {
        set.add(value);
      }
    });
  }

  Future<void> _savePreferences() async {
    HapticFeedback.mediumImpact();
    setState(() => _isSaving = true);
    try {
      await ref.read(authRepositoryProvider).updatePreferences(
            preferredStyles: _selectedStyles.toList(growable: false),
            preferredColors: _selectedColors.toList(growable: false),
            occasions: _selectedOccasions.toList(growable: false),
          );
      ref.invalidate(userPreferencesProvider);
      ref.invalidate(wardrobeGapsProvider);
      ref.invalidate(outfitGeneratorProvider);
      ref.invalidate(savedOutfitsProvider);
      ref.invalidate(productCompatibilityProvider);
      ref.invalidate(recommendedProductsProvider);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Style preferences saved successfully'),
            backgroundColor: AppColors.deepLuxuryAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save preferences: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 3,
                  decoration: BoxDecoration(
                    color: AppColors.hairlineDivider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Style & Curator Preferences',
                style: AppType.heading(
                  24,
                  weight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Changes immediately recalibrate AI Stylist and outfit recommendations.',
                style: AppType.body(
                  13,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(height: 20),

              _sectionLabel('PREFERRED AESTHETICS'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _styleOptions.map((item) {
                  return AppChip(
                    label: item.label,
                    selected: _selectedStyles.contains(item.code),
                    onTap: () => _toggleSelection(_selectedStyles, item.code),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 20),

              _sectionLabel('COLOR PALETTE'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _colorOptions.map((colorName) {
                  return AppChip(
                    label: colorName,
                    selected: _selectedColors.contains(colorName),
                    onTap: () => _toggleSelection(_selectedColors, colorName),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 20),

              _sectionLabel('PRIMARY OCCASIONS'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _occasionOptions.map((item) {
                  return AppChip(
                    label: item.label,
                    selected: _selectedOccasions.contains(item.code),
                    onTap: () =>
                        _toggleSelection(_selectedOccasions, item.code),
                  );
                }).toList(growable: false),
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'SAVE PREFERENCES',
                isLoading: _isSaving,
                onPressed: _isSaving ? null : _savePreferences,
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'OPEN FULL STYLE WIZARD',
                variant: AppButtonVariant.outline,
                onPressed: _isSaving
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        context.push('/onboarding');
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: AppType.label(
        size: 10,
        weight: FontWeight.w700,
        color: AppColors.secondaryMutedText,
        tracking: 1.4,
      ),
    );
  }
}
