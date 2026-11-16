import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../design/design.dart';
import '../providers/shop_providers.dart';

class CatalogFilterSheet extends ConsumerWidget {
  const CatalogFilterSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const CatalogFilterSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productFilterProvider);

    final sortOptions = [
      ('featured', 'Featured & Curated'),
      ('newest', 'Newest Arrivals'),
      ('price_asc', 'Price: Low to High'),
      ('price_desc', 'Price: High to Low'),
      ('rating', 'Top Customer Rated'),
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        MediaQuery.of(context).viewInsets.bottom + 28,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 38,
              height: 3,
              decoration: BoxDecoration(
                color: AppColors.hairlineDivider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'FILTER & SORT',
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                  letterSpacing: 1.0,
                ),
              ),
              Pressable(
                onTap: () {
                  ref.read(productFilterProvider.notifier).reset();
                  Navigator.of(context).pop();
                },
                child: Text(
                  'Reset All',
                  style: GoogleFonts.dmMono(
                    fontSize: 11,
                    color: AppColors.deepLuxuryAccent,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          Text(
            'Sort By',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryMutedText,
            ),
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

          const SizedBox(height: 28),

          AppButton(
            label: 'Apply Filters',
            variant: AppButtonVariant.filled,
            expand: true,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

