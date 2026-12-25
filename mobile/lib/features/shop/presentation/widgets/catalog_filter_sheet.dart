import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../providers/shop_providers.dart';

class CatalogFilterSheet extends ConsumerStatefulWidget {
  const CatalogFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
      ),
      builder: (context) => const CatalogFilterSheet(),
    );
  }

  @override
  ConsumerState<CatalogFilterSheet> createState() => _CatalogFilterSheetState();
}

class _CatalogFilterSheetState extends ConsumerState<CatalogFilterSheet> {
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  String? _priceError;

  @override
  void initState() {
    super.initState();
    final filter = ref.read(productFilterProvider);
    _minPriceController = TextEditingController(
      text: filter.minPrice != null ? filter.minPrice!.toStringAsFixed(0) : '',
    );
    _maxPriceController = TextEditingController(
      text: filter.maxPrice != null ? filter.maxPrice!.toStringAsFixed(0) : '',
    );
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _applyAndClose() {
    final rawMin = _minPriceController.text.trim();
    final rawMax = _maxPriceController.text.trim();

    double? minVal;
    double? maxVal;

    if (rawMin.isNotEmpty) {
      minVal = double.tryParse(rawMin);
      if (minVal == null || minVal < 0) {
        setState(() => _priceError = 'Minimum price must be 0 or greater.');
        return;
      }
    }
    if (rawMax.isNotEmpty) {
      maxVal = double.tryParse(rawMax);
      if (maxVal == null || maxVal < 0) {
        setState(() => _priceError = 'Maximum price must be 0 or greater.');
        return;
      }
    }
    if (minVal != null && maxVal != null && minVal > maxVal) {
      setState(
        () => _priceError = 'Minimum price cannot exceed maximum price.',
      );
      return;
    }

    setState(() => _priceError = null);
    ref.read(productFilterProvider.notifier).setPriceRange(minVal, maxVal);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(productFilterProvider);
    final brandsAsync = ref.watch(brandsProvider);

    const sortOptions = [
      ('featured', 'Featured'),
      ('newest', 'Newest Arrivals'),
      ('price_asc', 'Price: Low to High'),
      ('price_desc', 'Price: High to Low'),
      ('rating', 'Top Rated'),
    ];

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              14,
              24,
              MediaQuery.viewInsetsOf(context).bottom + 24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Single accessible drag handle
                Center(
                  child: Semantics(
                    hidden: true,
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.hairlineStrong,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'FILTER & SORT',
                        style: AppType.heading(22, weight: FontWeight.w700, color: AppColors.primaryTypographyInk, letterSpacing: 0.6),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        ref.read(productFilterProvider.notifier).reset();
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(
                        'Reset All',
                        style: AppType.label(size: 11.5, color: AppColors.deepLuxuryAccent, weight: FontWeight.w600, tracking: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text(
                  'Sort By',
                  style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.secondaryMutedText),
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: sortOptions.map((opt) {
                    final isSelected = filter.sort == opt.$1;
                    return AppChip(
                      label: opt.$2,
                      selected: isSelected,
                      onTap: () {
                        ref.read(productFilterProvider.notifier).setSort(opt.$1);
                      },
                    );
                  }).toList(),
                ),

                brandsAsync.maybeWhen(
                  data: (brands) {
                    if (brands.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Text(
                          'Brand',
                          style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.secondaryMutedText),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 10,
                          children: [
                            AppChip(
                              label: 'All Brands',
                              selected: filter.brand == null,
                              onTap: () {
                                ref
                                    .read(productFilterProvider.notifier)
                                    .setBrand(null);
                              },
                            ),
                            ...brands.map((brand) {
                              return AppChip(
                                label: brand.name,
                                selected: filter.brand == brand.slug,
                                onTap: () {
                                  ref
                                      .read(productFilterProvider.notifier)
                                      .setBrand(brand.slug);
                                },
                              );
                            }),
                          ],
                        ),
                      ],
                    );
                  },
                  orElse: () => const SizedBox.shrink(),
                ),

                const SizedBox(height: 20),
                Text(
                  'Price Range (IDR)',
                  style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.secondaryMutedText),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _minPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Min Price',
                          hintText: '0',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _maxPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Max Price',
                          hintText: 'Any',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_priceError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _priceError!,
                    style: AppType.body(12, color: AppColors.danger),
                  ),
                ],

                const SizedBox(height: 24),

                AppButton(
                  label: 'Apply Filters',
                  variant: AppButtonVariant.filled,
                  showArrow: false,
                  expand: true,
                  onPressed: _applyAndClose,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
