import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';
import '../providers/wardrobe_list_controller.dart';
import '../providers/wardrobe_list_state.dart';

enum _WardrobeSortOption {
  recent('createdAt', 'desc'),
  mostWorn('wearCount', 'desc'),
  nameAsc('name', 'asc'),
  leastWorn('wearCount', 'asc');

  const _WardrobeSortOption(this.sortBy, this.sortOrder);
  final String sortBy;
  final String sortOrder;

  String localizedLabel(AppLocalizations l10n) {
    return switch (this) {
      _WardrobeSortOption.recent => l10n.recentlyAdded,
      _WardrobeSortOption.mostWorn => l10n.mostWorn,
      _WardrobeSortOption.nameAsc => l10n.nameAsc,
      _WardrobeSortOption.leastWorn => l10n.leastWorn,
    };
  }
}

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({this.userId, super.key});

  final String? userId;

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  late final TextEditingController _searchController;

  Timer? _searchDebounce;
  WardrobeCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  String? get _effectiveUserId =>
      widget.userId ?? ref.read(authControllerProvider).userId;

  void _onSearchChanged(String value) {
    final userId = _effectiveUserId;
    if (userId == null) {
      return;
    }

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final query = value.trim().isEmpty ? null : value.trim();

      ref
          .read(wardrobeListControllerProvider(userId).notifier)
          .applyFilters(
            q: query,
            category: _selectedCategory?.name.toUpperCase(),
            status: null,
            isFavorite: null,
          );
    });
  }

  Future<void> _selectCategory(WardrobeCategory? category) async {
    final userId = _effectiveUserId;
    if (userId == null) {
      return;
    }

    setState(() {
      _selectedCategory = category;
    });

    await ref
        .read(wardrobeListControllerProvider(userId).notifier)
        .applyFilters(
          q: _searchController.text.trim().isEmpty
              ? null
              : _searchController.text.trim(),
          category: category?.name.toUpperCase(),
          status: null,
          isFavorite: null,
        );
  }

  void _onSortSelected(_WardrobeSortOption option) {
    final userId = _effectiveUserId;
    if (userId == null) {
      return;
    }

    ref.read(wardrobeListControllerProvider(userId).notifier).setSort(
          sortBy: option.sortBy,
          sortOrder: option.sortOrder,
        );
  }

  @override
  Widget build(BuildContext context) {
    final userId =
        widget.userId ?? ref.watch(authControllerProvider).userId;

    if (userId == null) {
      return const _SessionRequiredView();
    }

    final asyncState = ref.watch(wardrobeListControllerProvider(userId));

    return asyncState.when(
      loading: () => const _WardrobeLoadingView(),
      error: (error, stackTrace) {
        return _WardrobeErrorView(
          onRetry: () {
            ref.read(wardrobeListControllerProvider(userId).notifier).refresh();
          },
        );
      },
      data: (data) {
        return _WardrobeListView(
          state: data,
          userId: userId,
          searchController: _searchController,
          selectedCategory: _selectedCategory,
          onSearchChanged: _onSearchChanged,
          onCategorySelected: _selectCategory,
          onSortSelected: _onSortSelected,
          onRefresh: () {
            return ref
                .read(wardrobeListControllerProvider(userId).notifier)
                .refresh();
          },
          onLoadMore: () {
            return ref
                .read(wardrobeListControllerProvider(userId).notifier)
                .loadMore();
          },
        );
      },
    );
  }
}

class _WardrobeListView extends StatefulWidget {
  const _WardrobeListView({
    required this.state,
    required this.userId,
    required this.searchController,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required this.onSortSelected,
    required this.onRefresh,
    required this.onLoadMore,
  });

  final WardrobeListState state;
  final String? userId;
  final TextEditingController searchController;
  final WardrobeCategory? selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<WardrobeCategory?> onCategorySelected;
  final ValueChanged<_WardrobeSortOption> onSortSelected;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;

  @override
  State<_WardrobeListView> createState() => _WardrobeListViewState();
}

class _WardrobeListViewState extends State<_WardrobeListView> {
  late final ScrollController _scrollController;
  bool _autoLoading = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController(debugLabel: 'wardrobe-scroll');
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_scrollController.hasClients ||
        _autoLoading ||
        !widget.state.hasMore ||
        widget.state.isLoadingMore) {
      return;
    }

    final remaining = _scrollController.position.maxScrollExtent -
        _scrollController.position.pixels;

    if (remaining < 380) {
      _loadMoreAutomatically();
    }
  }

  Future<void> _loadMoreAutomatically() async {
    if (_autoLoading) {
      return;
    }

    _autoLoading = true;
    try {
      await widget.onLoadMore();
    } finally {
      if (mounted) {
        _autoLoading = false;
      }
    }
  }

  Future<void> _showSortSheet(BuildContext context) async {
    final selected = await showModalBottomSheet<_WardrobeSortOption>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => _WardrobeSortSheet(
        current: switch (widget.state.sortBy) {
          'wearCount' when widget.state.sortOrder == 'desc' =>
            _WardrobeSortOption.mostWorn,
          'wearCount' when widget.state.sortOrder == 'asc' =>
            _WardrobeSortOption.leastWorn,
          'name' => _WardrobeSortOption.nameAsc,
          _ => _WardrobeSortOption.recent,
        },
      ),
    );

    if (selected != null) {
      widget.onSortSelected(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasItems = widget.state.items.isNotEmpty;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas, // #FBF9F5 Warm Ivory
      body: Stack(
        children: [
          const Positioned.fill(child: GrainOverlay()),
          RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            backgroundColor: AppColors.primaryCanvas,
            edgeOffset: topPadding + 40,
            onRefresh: widget.onRefresh,
            child: CustomScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                // Top Safe Margin
                SliverToBoxAdapter(
                  child: SizedBox(height: topPadding + 14),
                ),

                // Editorial Masthead
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'THE ARCHIVE // COLLECTION',
                                style: GoogleFonts.dmMono(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.2,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.l10n.myWardrobe,
                                style: GoogleFonts.cormorantGaramond(
                                  fontSize: 34,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryTypographyInk,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.state.total == 0
                                    ? 'Curate your personal collection.'
                                    : (widget.state.total == 1
                                        ? '1 ${context.l10n.itemInWardrobe}'
                                        : '${widget.state.total} ${context.l10n.itemsInWardrobe}'),
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Row(
                          children: [
                            _EditorialCircleButton(
                              icon: Icons.tune_rounded,
                              tooltip: context.l10n.sortWardrobeTooltip,
                              onPressed: () => _showSortSheet(context),
                            ),
                            const SizedBox(width: 8),
                            _EditorialCircleButton(
                              icon: Icons.add_rounded,
                              tooltip: context.l10n.addGarment,
                              accent: true,
                              onPressed: () => context.push(
                                '/wardrobe/add',
                                extra: widget.userId,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Architectural Search Field
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.secondarySurface, // #F2EFE9
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.8,
                        ),
                      ),
                      child: TextField(
                        controller: widget.searchController,
                        onChanged: widget.onSearchChanged,
                        textInputAction: TextInputAction.search,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 13.5,
                          color: AppColors.primaryTypographyInk,
                        ),
                        decoration: InputDecoration(
                          hintText: context.l10n.searchWardrobeHint,
                          hintStyle: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: AppColors.secondaryMutedText,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.secondaryMutedText,
                            size: 18,
                          ),
                          suffixIcon: widget.searchController.text.isNotEmpty
                              ? IconButton(
                                  tooltip: context.l10n.clearSearch,
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: AppColors.secondaryMutedText,
                                    size: 16,
                                  ),
                                  onPressed: () {
                                    widget.searchController.clear();
                                    widget.onSearchChanged('');
                                  },
                                )
                              : null,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Sleek Editorial Category Filter Tabs / Soft Sage Pills
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 16),
                    child: SizedBox(
                      height: 36,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: WardrobeCategory.values.length + 1,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = index == 0
                              ? null
                              : WardrobeCategory.values[index - 1];

                          final label = category == null
                              ? context.l10n.categoryAll
                              : _categoryLabel(category, context.l10n);
                          final isSelected =
                              widget.selectedCategory == category;

                          return _CategoryChip(
                            label: label,
                            selected: isSelected,
                            onTap: () => widget.onCategorySelected(category),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                // Curated Garment Archive Grid (2 Columns, Tall 3:4 aspect ratio, zero drop shadows)
                if (!hasItems)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _WardrobeEmptyView(
                      onAddItem: () => context.push(
                        '/wardrobe/add',
                        extra: widget.userId,
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          if (index >= widget.state.items.length) {
                            return null;
                          }

                          final item = widget.state.items[index];
                          return _WardrobeItemCard(
                            item: item,
                            userId: widget.userId,
                            index: index,
                          );
                        },
                        childCount: widget.state.items.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 18,
                        childAspectRatio: 0.59,
                      ),
                    ),
                  ),

                // Load More Indicator
                if (hasItems && widget.state.hasMore)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                      child: AppButton(
                        label: context.l10n.loadMore,
                        variant: AppButtonVariant.outline,
                        height: 44,
                        radius: 4,
                        isLoading: widget.state.isLoadingMore,
                        onPressed: widget.state.isLoadingMore
                            ? null
                            : widget.onLoadMore,
                      ),
                    ),
                  ),

                // Error message banner if any
                if (widget.state.operationError != null)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: _OperationError(
                        message: widget.state.operationError!,
                      ),
                    ),
                  ),

                // Safe Inset for Floating Navigation Dock
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 120 + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _categoryLabel(WardrobeCategory category, AppLocalizations l10n) {
  return switch (category) {
    WardrobeCategory.tops => l10n.categoryTops,
    WardrobeCategory.bottoms => l10n.categoryBottoms,
    WardrobeCategory.outerwear => l10n.categoryOuterwear,
    WardrobeCategory.footwear => l10n.categoryFootwear,
    WardrobeCategory.accessories => l10n.categoryAccessories,
  };
}

class _EditorialCircleButton extends StatelessWidget {
  const _EditorialCircleButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.accent = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Pressable(
        scale: 0.94,
        onTap: onPressed,
        child: Container(
          height: 38,
          width: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent ? AppColors.deepLuxuryAccent : AppColors.primaryCanvas,
            shape: BoxShape.circle,
            border: Border.all(
              color: accent ? AppColors.deepLuxuryAccent : AppColors.hairlineDivider,
              width: 0.8,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: accent ? AppColors.primaryCanvas : AppColors.primaryTypographyInk,
          ),
        ),
      ),
    );
  }
}

/// Redesigned Category Filter: Soft Sage Pill when selected, clean text tab when unselected
class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.95,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.sageSurfaceTint : Colors.transparent, // Soft Sage pill
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.deepLuxuryAccent : AppColors.hairlineDivider,
            width: selected ? 1.0 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.dmMono(
            fontSize: 10,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.deepLuxuryAccent : AppColors.secondaryMutedText,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}

/// Curated Wardrobe Item Card in 3:4 Aspect Ratio on Warm Stone canvas (#F2EFE9)
class _WardrobeItemCard extends StatelessWidget {
  const _WardrobeItemCard({
    required this.item,
    required this.userId,
    required this.index,
  });

  final WardrobeItemModel item;
  final String? userId;
  final int index;

  @override
  Widget build(BuildContext context) {
    return WardrobeItemCard.fromModel(
      item: item,
      onTap: userId == null
          ? null
          : () {
              context.push(
                '/wardrobe/${item.id}',
                extra: userId,
              );
            },
    );
  }
}

class _WardrobeSortSheet extends StatelessWidget {
  const _WardrobeSortSheet({required this.current});

  final _WardrobeSortOption current;

  @override
  Widget build(BuildContext context) {
    final options = _WardrobeSortOption.values;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: ColoredBox(
            color: AppColors.secondarySurface, // #F2EFE9
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 36,
                    decoration: BoxDecoration(
                      color: AppColors.hairlineDivider,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'CURATE ARCHIVE',
                      style: GoogleFonts.dmMono(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sort Collection',
                      style: GoogleFonts.cormorantGaramond(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryTypographyInk,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ...options.map((option) {
                    final selected = option == current;
                    return _SortOptionTile(
                      label: option.localizedLabel(context.l10n),
                      selected: selected,
                      onTap: () => Navigator.of(context).pop(option),
                    );
                  }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SortOptionTile extends StatelessWidget {
  const _SortOptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        scale: 0.98,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: selected ? AppColors.sageSurfaceTint : AppColors.primaryCanvas,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: selected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.hairlineDivider,
              width: selected ? 1.0 : 0.6,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected
                      ? AppColors.deepLuxuryAccent
                      : AppColors.primaryTypographyInk,
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_rounded,
                  size: 16,
                  color: AppColors.deepLuxuryAccent,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WardrobeEmptyView extends StatelessWidget {
  const _WardrobeEmptyView({required this.onAddItem});

  final VoidCallback onAddItem;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondarySurface,
                border: Border.all(color: AppColors.hairlineDivider),
              ),
              child: const Icon(
                Icons.checkroom_outlined,
                size: 28,
                color: AppColors.primaryBrandAccent,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.l10n.wardrobeEmptyTitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.cormorantGaramond(
                fontSize: 26,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryTypographyInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.l10n.wardrobeEmptyDesc,
              textAlign: TextAlign.center,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.secondaryMutedText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 22),
            AppButton(
              label: context.l10n.addGarment,
              icon: Icons.add_rounded,
              variant: AppButtonVariant.filled,
              height: 44,
              radius: 4,
              onPressed: onAddItem,
            ),
          ],
        ),
      ),
    );
  }
}

class _WardrobeErrorView extends StatelessWidget {
  const _WardrobeErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.secondarySurface,
                  border: Border.all(color: AppColors.hairlineDivider),
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  size: 28,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                context.l10n.wardrobeErrorTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryTypographyInk,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.wardrobeErrorDesc,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.secondaryMutedText,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              AppButton(
                label: context.l10n.tryAgain,
                variant: AppButtonVariant.filled,
                height: 44,
                radius: 4,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OperationError extends StatelessWidget {
  const _OperationError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.danger,
            size: 16,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                color: AppColors.primaryTypographyInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WardrobeLoadingView extends StatelessWidget {
  const _WardrobeLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.deepLuxuryAccent,
        ),
      ),
    );
  }
}

class _SessionRequiredView extends StatelessWidget {
  const _SessionRequiredView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 64,
                  width: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.secondarySurface,
                    border: Border.all(color: AppColors.hairlineDivider),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    size: 28,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Sign in to view your wardrobe',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cormorantGaramond(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Your curated digital wardrobe will appear here once authenticated.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.secondaryMutedText,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 22),
                AppButton(
                  label: 'Go to sign in',
                  variant: AppButtonVariant.filled,
                  height: 44,
                  radius: 4,
                  onPressed: () => context.go('/auth/login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
