import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../data/datasources/local_catalog_loader.dart';
import '../../data/models/local_catalog_item.dart';

/// Editorial catalog screen backed by a local JSON asset (`assets/data/catalog.json`)
/// loaded asynchronously via [FutureBuilder].
class JsonCatalogScreen extends StatefulWidget {
  const JsonCatalogScreen({
    super.key,
    this.loader,
  });

  /// Optional loader override for testing empty and error states.
  final LocalCatalogLoader? loader;

  @override
  State<JsonCatalogScreen> createState() => _JsonCatalogScreenState();
}

class _JsonCatalogScreenState extends State<JsonCatalogScreen> {
  late LocalCatalogLoader _loader;
  late Future<List<LocalCatalogItem>> _catalogFuture;
  String _selectedCategory = 'All';

  static const _categories = <String>[
    'All',
    'Tops',
    'Bottoms',
    'Outerwear',
    'Footwear',
    'Accessories',
  ];

  @override
  void initState() {
    super.initState();
    _loader = widget.loader ?? const LocalCatalogLoader();
    _catalogFuture = _loader.loadCatalog();
  }

  void _reloadCatalog() {
    setState(() {
      _catalogFuture = _loader.loadCatalog();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/shop');
            }
          },
        ),
        title: Column(
          children: [
            Text(
              'JSON ARCHIVE // ASSET CATALOG',
              style: AppType.label(
                size: 10.5,
                color: AppColors.deepLuxuryAccent,
                weight: FontWeight.w700,
                tracking: 1.8,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.deepLuxuryAccent,
              size: 20,
            ),
            tooltip: 'Reload JSON Catalog',
            onPressed: _reloadCatalog,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: FutureBuilder<List<LocalCatalogItem>>(
        future: _catalogFuture,
        builder: (context, snapshot) {
          // 1. Loading State
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'LOADING CATALOG.JSON...',
                    style: AppType.label(
                      size: 10.5,
                      weight: FontWeight.w700,
                      tracking: 1.4,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ),
            );
          }

          // 2. Error State
          if (snapshot.hasError) {
            return _JsonErrorView(
              errorMessage: snapshot.error.toString(),
              onRetry: _reloadCatalog,
            );
          }

          // 3. Empty Data State
          final allItems = snapshot.data ?? const [];
          if (allItems.isEmpty) {
            return _JsonEmptyView(onReload: _reloadCatalog);
          }

          final filteredItems = _selectedCategory == 'All'
              ? allItems
              : allItems
                  .where((item) =>
                      item.category.toLowerCase() ==
                      _selectedCategory.toLowerCase())
                  .toList();

          // 4. Data Loaded State
          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // Editorial Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Curated\nJSON Archive.',
                        style: AppType.display(
                          32,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.aiSlate,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${allItems.length} PIECES LOADED',
                              style: AppType.label(
                                size: 9,
                                weight: FontWeight.w700,
                                color: AppColors.acidVolt,
                                tracking: 1.0,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Source: assets/data/catalog.json',
                              style: AppType.label(
                                size: 10,
                                color: AppColors.secondaryMutedText,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Category Filter Chips
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.deepLuxuryAccent
                                : AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.deepLuxuryAccent
                                  : AppColors.hairlineDivider,
                            ),
                          ),
                          child: Text(
                            cat.toUpperCase(),
                            style: AppType.label(
                              size: 10,
                              weight: FontWeight.w700,
                              tracking: 1.0,
                              color: isSelected
                                  ? AppColors.secondarySurface
                                  : AppColors.deepLuxuryAccent,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 18)),

              // Filtered Empty State or 2-Column Editorial Grid
              if (filteredItems.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 48,
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'No items in $_selectedCategory',
                            style: AppType.body(
                              14,
                              weight: FontWeight.w600,
                              color: AppColors.deepLuxuryAccent,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppButton(
                            label: 'SHOW ALL PIECES',
                            variant: AppButtonVariant.ghost,
                            expand: false,
                            height: 44,
                            onPressed: () =>
                                setState(() => _selectedCategory = 'All'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 48),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 24,
                      childAspectRatio: 0.58,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final item = filteredItems[index];
                        return _JsonCatalogCard(
                          item: item,
                          onTap: () => _showItemDetailSheet(context, item),
                        );
                      },
                      childCount: filteredItems.length,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showItemDetailSheet(BuildContext context, LocalCatalogItem item) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: AppColors.primaryCanvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.hairlineDivider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.brand.toUpperCase(),
                      style: AppType.label(
                        size: 10,
                        weight: FontWeight.w700,
                        tracking: 1.5,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.aiSlate,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '[${item.compatibilityScore}% MATCH]',
                        style: AppType.label(
                          size: 9.5,
                          weight: FontWeight.w700,
                          color: AppColors.acidVolt,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  item.name,
                  style: AppType.display(24, color: AppColors.deepLuxuryAccent),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      item.formattedPrice,
                      style: AppType.label(
                        size: 16,
                        weight: FontWeight.w800,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                    if (item.formattedCompareAtPrice != null) ...[
                      const SizedBox(width: 8),
                      Text(
                        item.formattedCompareAtPrice!,
                        style: AppType.label(
                          size: 12,
                          color: AppColors.secondaryMutedText,
                        ).copyWith(decoration: TextDecoration.lineThrough),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFE4E4E0)),
                const SizedBox(height: 12),
                Text(
                  item.description,
                  style: AppType.body(
                    13.5,
                    color: AppColors.deepLuxuryAccent,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _SpecPill(label: 'CATEGORY: ${item.category.toUpperCase()}'),
                    _SpecPill(label: 'COLOR: ${item.primaryColor.toUpperCase()}'),
                    _SpecPill(label: 'MATERIAL: ${item.material.toUpperCase()}'),
                  ],
                ),
                if (item.sizes.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'AVAILABLE SIZES: ${item.sizes.join(' • ')}',
                    style: AppType.label(
                      size: 10,
                      weight: FontWeight.w700,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SpecPill extends StatelessWidget {
  const _SpecPill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Text(
        label,
        style: AppType.label(
          size: 9,
          weight: FontWeight.w600,
          color: AppColors.deepLuxuryAccent,
        ),
      ),
    );
  }
}

class _JsonCatalogCard extends StatelessWidget {
  const _JsonCatalogCard({
    required this.item,
    required this.onTap,
  });

  final LocalCatalogItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: item.imageUrl.isNotEmpty
                      ? Image.network(
                          item.imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Center(
                            child: Icon(
                              Icons.checkroom_outlined,
                              color: AppColors.secondaryMutedText,
                              size: 30,
                            ),
                          ),
                        )
                      : const Center(
                          child: Icon(
                            Icons.checkroom_outlined,
                            color: AppColors.secondaryMutedText,
                            size: 30,
                          ),
                        ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.aiSlate.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '[${item.compatibilityScore}% MATCH]',
                      style: AppType.label(
                        size: 8.5,
                        weight: FontWeight.w700,
                        color: AppColors.acidVolt,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            item.brand.toUpperCase(),
            style: AppType.label(
              size: 9,
              weight: FontWeight.w700,
              tracking: 1.2,
              color: AppColors.secondaryMutedText,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            item.name,
            style: AppType.body(
              13,
              weight: FontWeight.w600,
              color: AppColors.deepLuxuryAccent,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            item.formattedPrice,
            style: AppType.label(
              size: 12.5,
              weight: FontWeight.w800,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
        ],
      ),
    );
  }
}

class _JsonEmptyView extends StatelessWidget {
  const _JsonEmptyView({required this.onReload});
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.inventory_2_outlined,
              size: 42,
              color: AppColors.secondaryMutedText,
            ),
            const SizedBox(height: 14),
            Text(
              'No Catalog Items Found',
              style: AppType.display(22, color: AppColors.deepLuxuryAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'The local JSON catalog archive is currently empty.',
              style: AppType.body(13.5, color: AppColors.secondaryMutedText),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'RELOAD ARCHIVE',
              variant: AppButtonVariant.outline,
              expand: false,
              height: 44,
              onPressed: onReload,
            ),
          ],
        ),
      ),
    );
  }
}

class _JsonErrorView extends StatelessWidget {
  const _JsonErrorView({
    required this.errorMessage,
    required this.onRetry,
  });

  final String errorMessage;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 42,
              color: AppColors.danger,
            ),
            const SizedBox(height: 14),
            Text(
              'Failed to Load Catalog',
              style: AppType.display(22, color: AppColors.deepLuxuryAccent),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              errorMessage,
              style: AppType.body(12.5, color: AppColors.secondaryMutedText),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 18),
            AppButton(
              label: 'RETRY',
              variant: AppButtonVariant.filled,
              expand: false,
              height: 44,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
