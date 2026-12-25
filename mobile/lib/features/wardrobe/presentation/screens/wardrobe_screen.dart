import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/wardrobe_enums.dart';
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
    if (userId == null) return;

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
    if (userId == null) return;

    setState(() => _selectedCategory = category);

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
    if (userId == null) return;

    ref.read(wardrobeListControllerProvider(userId).notifier).setSort(
          sortBy: option.sortBy,
          sortOrder: option.sortOrder,
        );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.userId ?? ref.watch(authControllerProvider).userId;

    if (userId == null) {
      return const _SessionRequiredView();
    }

    final asyncState = ref.watch(wardrobeListControllerProvider(userId));

    return asyncState.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.primaryCanvas,
        body: Center(child: LoadingState(message: 'Loading wardrobe...')),
      ),
      error: (error, stackTrace) {
        return Scaffold(
          backgroundColor: AppColors.primaryCanvas,
          body: Center(
            child: ErrorState(
              title: context.l10n.wardrobeErrorTitle,
              message: context.l10n.wardrobeErrorDesc,
              retryLabel: context.l10n.tryAgain,
              onRetry: () {
                ref
                    .read(wardrobeListControllerProvider(userId).notifier)
                    .refresh();
              },
            ),
          ),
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
    if (_autoLoading) return;
    _autoLoading = true;
    try {
      await widget.onLoadMore();
    } finally {
      if (mounted) {
        _autoLoading = false;
      }
    }
  }

  _WardrobeSortOption get _currentSort => switch (widget.state.sortBy) {
        'wearCount' when widget.state.sortOrder == 'desc' =>
          _WardrobeSortOption.mostWorn,
        'wearCount' when widget.state.sortOrder == 'asc' =>
          _WardrobeSortOption.leastWorn,
        'name' => _WardrobeSortOption.nameAsc,
        _ => _WardrobeSortOption.recent,
      };

  Future<void> _showSortSheet(BuildContext context) async {
    final selected = await showModalBottomSheet<_WardrobeSortOption>(
      context: context,
      useRootNavigator: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => _WardrobeSortSheet(current: _currentSort),
    );

    if (selected != null) {
      widget.onSortSelected(selected);
    }
  }

  Widget _editorialWidth(Widget child) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasItems = widget.state.items.isNotEmpty;
    final topPadding = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = math.min(constraints.maxWidth, 1120.0);
          final crossAxisCount = availableWidth >= 900
              ? 4
              : availableWidth >= 560
                  ? 3
                  : 2;
          const horizontalPadding = 20.0;
          const crossAxisSpacing = 14.0;
          final gridContentWidth =
              availableWidth - (horizontalPadding * 2);
          final tileWidth =
              (gridContentWidth - (crossAxisSpacing * (crossAxisCount - 1))) /
                  crossAxisCount;
          final textScale = MediaQuery.textScalerOf(context).scale(1.0);
          final captionHeight = 76.0 * textScale.clamp(1.0, 1.45);
          final mainAxisExtent = tileWidth * (4 / 3) + captionHeight;

          return RefreshIndicator(
            color: AppColors.deepLuxuryAccent,
            backgroundColor: AppColors.primaryCanvas,
            edgeOffset: topPadding + 40,
            onRefresh: widget.onRefresh,
            child: FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: CustomScrollView(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: SizedBox(height: topPadding + 14),
                  ),
                  SliverToBoxAdapter(
                    child: _editorialWidth(
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.myWardrobe,
                                    style: AppType.heading(34, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, height: 1.08),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 4,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        widget.state.total == 0
                                            ? 'Start cataloging your closet.'
                                            : (widget.state.total == 1
                                                ? '1 ${context.l10n.itemInWardrobe}'
                                                : '${widget.state.total} ${context.l10n.itemsInWardrobe}'),
                                        style: AppType.body(13.5, color: AppColors.secondaryMutedText),
                                      ),
                                      if (widget.state.total > 0)
                                        Text(
                                          '· ${_currentSort.localizedLabel(context.l10n)}',
                                          style: AppType.label(
                                            size: 11,
                                            color: AppColors.sageInk,
                                            tracking: 0.4,
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            _WardrobeHeaderActions(
                              showLabels: availableWidth >= 600,
                              sortTooltip: context.l10n.sortWardrobeTooltip,
                              addLabel: context.l10n.addGarment,
                              onSort: () => _showSortSheet(context),
                              onAdd: () => context.push(
                                '/wardrobe/add',
                                extra: widget.userId,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: _editorialWidth(
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 46),
                          decoration: BoxDecoration(
                            color: AppColors.secondarySurface,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            border: Border.all(
                              color: AppColors.hairlineDivider,
                              width: 0.9,
                            ),
                          ),
                          child: TextField(
                            controller: widget.searchController,
                            onChanged: widget.onSearchChanged,
                            textInputAction: TextInputAction.search,
                            style: AppType.body(13.5, color: AppColors.primaryTypographyInk),
                            decoration: InputDecoration(
                              hintText: context.l10n.searchWardrobeHint,
                              hintStyle: AppType.body(13.5, color: AppColors.secondaryMutedText),
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.secondaryMutedText,
                                size: 19,
                              ),
                              suffixIcon:
                                  widget.searchController.text.isNotEmpty
                                      ? IconButton(
                                          tooltip: context.l10n.clearSearch,
                                          icon: const Icon(
                                            Icons.close_rounded,
                                            color:
                                                AppColors.secondaryMutedText,
                                            size: 18,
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
                  ),
                  SliverToBoxAdapter(
                    child: _editorialWidth(
                      Padding(
                        padding: const EdgeInsets.only(top: 14, bottom: 16),
                        child: SizedBox(
                          height: 44,
                          child: ListView.separated(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 20),
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            itemCount: WardrobeCategory.values.length + 1,
                            separatorBuilder: (_, _) =>
                                const SizedBox(width: 8),
                            itemBuilder: (context, index) {
                              final category = index == 0
                                  ? null
                                  : WardrobeCategory.values[index - 1];
                              final label = category == null
                                  ? context.l10n.categoryAll
                                  : _categoryLabel(category, context.l10n);
                              final isSelected =
                                  widget.selectedCategory == category;

                              return AppChip(
                                label: label,
                                selected: isSelected,
                                onTap: () => widget.onCategorySelected(category),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (!hasItems)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _editorialWidth(
                        EmptyState(
                          icon: Icons.checkroom_outlined,
                          title: context.l10n.wardrobeEmptyTitle,
                          message: context.l10n.wardrobeEmptyDesc,
                          actionLabel: context.l10n.addGarment,
                          onAction: () => context.push(
                            '/wardrobe/add',
                            extra: widget.userId,
                          ),
                        ),
                      ),
                    )
                  else
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: widget.state.items.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: crossAxisSpacing,
                              mainAxisSpacing: 20,
                              mainAxisExtent: mainAxisExtent,
                            ),
                            itemBuilder: (context, index) {
                              final item = widget.state.items[index];
                              return WardrobeItemCard.fromModel(
                                item: item,
                                onTap: widget.userId == null
                                    ? null
                                    : () => context.push(
                                          '/wardrobe/${item.id}',
                                          extra: widget.userId,
                                        ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  if (hasItems && widget.state.hasMore)
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          child: AppButton(
                            label: context.l10n.loadMore,
                            variant: AppButtonVariant.outline,
                            height: 44,
                            radius: AppRadius.xs,
                            isLoading: widget.state.isLoadingMore,
                            onPressed: widget.state.isLoadingMore
                                ? null
                                : widget.onLoadMore,
                          ),
                        ),
                      ),
                    ),
                  if (widget.state.operationError != null)
                    SliverToBoxAdapter(
                      child: _editorialWidth(
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                          child: _OperationError(
                            message: widget.state.operationError!,
                          ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(child: SizedBox(height: 36)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WardrobeHeaderActions extends StatelessWidget {
  const _WardrobeHeaderActions({
    required this.showLabels,
    required this.sortTooltip,
    required this.addLabel,
    required this.onSort,
    required this.onAdd,
  });

  final bool showLabels;
  final String sortTooltip;
  final String addLabel;
  final VoidCallback onSort;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (showLabels) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton(
            label: 'Sort',
            icon: Icons.tune_rounded,
            variant: AppButtonVariant.outline,
            expand: false,
            height: 44,
            onPressed: onSort,
          ),
          const SizedBox(width: 10),
          AppButton(
            label: addLabel,
            icon: Icons.add_rounded,
            variant: AppButtonVariant.filled,
            expand: false,
            height: 44,
            onPressed: onAdd,
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _EditorialIconControl(
          icon: Icons.tune_rounded,
          tooltip: sortTooltip,
          onPressed: onSort,
        ),
        const SizedBox(width: 8),
        _EditorialIconControl(
          icon: Icons.add_rounded,
          tooltip: addLabel,
          accent: true,
          onPressed: onAdd,
        ),
      ],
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

class _EditorialIconControl extends StatelessWidget {
  const _EditorialIconControl({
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
        semanticLabel: tooltip,
        focusRadius: AppRadius.pill,
        scale: 0.94,
        onTap: onPressed,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent
                    ? AppColors.deepLuxuryAccent
                    : AppColors.primaryCanvas,
                shape: BoxShape.circle,
                border: Border.all(
                  color: accent
                      ? AppColors.deepLuxuryAccent
                      : AppColors.controlBorder,
                  width: 0.9,
                ),
              ),
              child: Icon(
                icon,
                size: 19,
                color: accent
                    ? AppColors.primaryCanvas
                    : AppColors.primaryTypographyInk,
              ),
            ),
          ),
        ),
      ),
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
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: ColoredBox(
                color: AppColors.secondarySurface,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          height: 4,
                          width: 36,
                          decoration: BoxDecoration(
                            color: AppColors.controlBorder,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Sort Collection',
                        style: AppType.heading(26, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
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
        semanticLabel: label,
        focusRadius: AppRadius.xs,
        scale: 0.985,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.sageSurfaceTint : AppColors.primaryCanvas,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(
              color: selected
                  ? AppColors.deepLuxuryAccent
                  : AppColors.controlBorder,
              width: selected ? 1.2 : 0.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppType.body(13.5, weight: selected ? FontWeight.w700 : FontWeight.w500, color: selected
                      ? AppColors.deepLuxuryAccent
                      : AppColors.primaryTypographyInk),
              ),
              if (selected)
                const Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: AppColors.deepLuxuryAccent,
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
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.dangerTint,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.danger, width: 0.9),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.danger,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppType.body(13, weight: FontWeight.w500, color: AppColors.danger),
              ),
            ),
          ],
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
          child: EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'Sign in to view your wardrobe',
            message:
                'Your digital wardrobe will appear here once you are signed in.',
            actionLabel: 'Go to sign in',
            onAction: () => context.go('/auth/login'),
          ),
        ),
      ),
    );
  }
}
