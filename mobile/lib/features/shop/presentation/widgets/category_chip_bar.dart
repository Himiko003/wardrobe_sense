import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../providers/shop_providers.dart';

class CategoryChipBar extends ConsumerWidget {
  const CategoryChipBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesProvider);
    final currentCategory = ref.watch(productFilterProvider).category;

    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 40,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final isAll = index == 0;
              final cat = isAll ? null : categories[index - 1];
              final isSelected = isAll
                  ? currentCategory == null
                  : currentCategory == cat?.slug;

              final label = isAll ? 'All' : cat!.name;

              return AppChip(
                label: label,
                selected: isSelected,
                onTap: () {
                  HapticFeedback.selectionClick();
                  if (isAll) {
                    ref.read(productFilterProvider.notifier).setCategory(null);
                    ref.read(productFilterProvider.notifier).setSearch('');
                  } else {
                    ref
                        .read(productFilterProvider.notifier)
                        .setCategory(cat?.slug);
                  }
                },
              );
            },
          ),
        );
      },
      loading: () => const SizedBox(height: 40),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}
