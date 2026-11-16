import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';
import '../../presentation/providers/wardrobe_providers.dart';
import 'wardrobe_item_edit_screen.dart';

final class WardrobeItemDetailArgs {
  const WardrobeItemDetailArgs({required this.userId, required this.itemId});

  final String userId;
  final String itemId;

  @override
  bool operator ==(Object other) {
    return other is WardrobeItemDetailArgs &&
        other.userId == userId &&
        other.itemId == itemId;
  }

  @override
  int get hashCode => Object.hash(userId, itemId);
}

final wardrobeItemDetailProvider = FutureProvider.autoDispose
    .family<WardrobeItemModel, WardrobeItemDetailArgs>((ref, args) {
      final repository = ref.read(wardrobeRepositoryProvider);

      return repository.getItem(userId: args.userId, itemId: args.itemId);
    });

class WardrobeItemDetailScreen extends ConsumerStatefulWidget {
  const WardrobeItemDetailScreen({
    super.key,
    required this.itemId,
    this.userId,
  });

  final String itemId;
  final String? userId;

  @override
  ConsumerState<WardrobeItemDetailScreen> createState() =>
      _WardrobeItemDetailScreenState();
}

class _WardrobeItemDetailScreenState
    extends ConsumerState<WardrobeItemDetailScreen> {
  WardrobeItemDetailArgs? _resolveArgs(WidgetRef ref) {
    final resolvedUserId =
        widget.userId ?? ref.watch(authControllerProvider).userId;

    if (resolvedUserId == null) {
      return null;
    }

    return WardrobeItemDetailArgs(
      userId: resolvedUserId,
      itemId: widget.itemId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = _resolveArgs(ref);

    if (args == null) {
      return const _SessionRequiredView();
    }

    final asyncItem = ref.watch(wardrobeItemDetailProvider(args));

    return asyncItem.when(
      loading: () {
        return const Scaffold(
          backgroundColor: AppColors.warmIvory,
          body: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.mutedOlive,
            ),
          ),
        );
      },
      error: (error, stackTrace) {
        return Scaffold(
          backgroundColor: AppColors.warmIvory,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: _GlassBackButton(
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          body: _DetailErrorView(
            onRetry: () {
              ref.invalidate(wardrobeItemDetailProvider(args));
            },
          ),
        );
      },
      data: (item) {
        return _buildDetailPage(context: context, item: item, args: args);
      },
    );
  }

  Widget _buildDetailPage({
    required BuildContext context,
    required WardrobeItemModel item,
    required WardrobeItemDetailArgs args,
  }) {
    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.only(bottom: 60),
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            children: [
              SizedBox(
                height: 480,
                child: _HeroGallery(item: item, itemId: widget.itemId),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 48),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Reveal(
                      delay: const Duration(milliseconds: 30),
                      child: _HeroMeta(item: item),
                    ),
                    const SizedBox(height: 20),
                    _Reveal(
                      delay: const Duration(milliseconds: 90),
                      child: _QuickStats(item: item),
                    ),
                    const SizedBox(height: 28),
                    _Reveal(
                      delay: const Duration(milliseconds: 140),
                      child: _WearActionCard(
                        item: item,
                        onPressed: item.status == WardrobeItemStatus.archived
                            ? null
                            : () => _markAsWorn(context, args),
                      ),
                    ),
                    const SizedBox(height: 28),
                    _Reveal(
                      delay: const Duration(milliseconds: 190),
                      child: const _SectionHeader(
                        eyebrow: 'DETAILS',
                        title: 'Everything about this piece',
                      ),
                    ),
                    const SizedBox(height: 14),
                    _Reveal(
                      delay: const Duration(milliseconds: 230),
                      child: _DetailsCard(item: item),
                    ),
                    if (item.notes != null && item.notes!.trim().isNotEmpty) ...[
                      const SizedBox(height: 20),
                      _Reveal(
                        delay: const Duration(milliseconds: 270),
                        child: _NotesCard(notes: item.notes!),
                      ),
                    ],
                    const SizedBox(height: 26),
                    _Reveal(
                      delay: const Duration(milliseconds: 320),
                      child: _BottomActionsHint(
                        item: item,
                        onPressed: () {
                          _openActions(context, item: item, args: args);
                        },
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ),
              ),
            ],
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _GlassBackButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  _GlassActionButton(
                    icon: Icons.more_horiz_rounded,
                    tooltip: 'Item actions',
                    onPressed: () {
                      _openActions(context, item: item, args: args);
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openActions(
    BuildContext context, {
    required WardrobeItemModel item,
    required WardrobeItemDetailArgs args,
  }) async {
    final action = await showModalBottomSheet<_WardrobeItemAction>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      isScrollControlled: true,
      builder: (_) {
        return _WardrobeActionSheet(item: item);
      },
    );

    if (!context.mounted || action == null) {
      return;
    }

    switch (action) {
      case _WardrobeItemAction.edit:
        await _edit(context, args, item);

      case _WardrobeItemAction.markAsWorn:
        await _markAsWorn(context, args);

      case _WardrobeItemAction.archive:
        await _archive(context, args);

      case _WardrobeItemAction.restore:
        await _restore(context, args);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WardrobeItemDetailArgs args,
    WardrobeItemModel item,
  ) async {
    final updatedItem = await Navigator.of(context).push<WardrobeItemModel>(
      MaterialPageRoute(
        builder: (_) {
          return WardrobeItemEditScreen(item: item, userId: args.userId);
        },
      ),
    );

    if (updatedItem == null) {
      return;
    }

    ref.invalidate(wardrobeItemDetailProvider(args));

    ref.invalidate(wardrobeListControllerProvider(args.userId));

    if (!context.mounted) {
      return;
    }

    _showSnack(context, message: 'Item updated.');
  }

  Future<void> _markAsWorn(
    BuildContext context,
    WardrobeItemDetailArgs args,
  ) async {
    final success = await _runWithProgress(
      context: context,
      operation: () async {
        final repository = ref.read(wardrobeRepositoryProvider);

        await repository.recordWear(userId: args.userId, itemId: args.itemId);
      },
      successMessage: 'Item marked as worn.',
    );

    if (!success) {
      return;
    }

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
  }

  Future<void> _archive(
    BuildContext context,
    WardrobeItemDetailArgs args,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.raised,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Archive item?',
            style: AppType.display(22, color: AppColors.bone),
          ),
          content: Text(
            'This piece will disappear from your active wardrobe. '
            'You can restore it later.',
            style: AppType.body(14, color: AppColors.muted, height: 1.45),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.muted),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Archive'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    final success = await _runWithProgress(
      context: context,
      operation: () async {
        final repository = ref.read(wardrobeRepositoryProvider);

        await repository.archiveItem(userId: args.userId, itemId: args.itemId);
      },
      successMessage: 'Item archived.',
      showSuccessSnack: false,
    );

    if (!success || !context.mounted) {
      return;
    }

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));

    Navigator.of(context).pop();

    messenger.showSnackBar(const SnackBar(content: Text('Item archived.')));
  }

  Future<void> _restore(
    BuildContext context,
    WardrobeItemDetailArgs args,
  ) async {
    final success = await _runWithProgress(
      context: context,
      operation: () async {
        final repository = ref.read(wardrobeRepositoryProvider);

        await repository.restoreItem(userId: args.userId, itemId: args.itemId);
      },
      successMessage: 'Item restored.',
    );

    if (!success) {
      return;
    }

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
  }

  Future<bool> _runWithProgress({
    required BuildContext context,
    required Future<void> Function() operation,
    required String successMessage,
    bool showSuccessSnack = true,
  }) async {
    final navigator = Navigator.of(context, rootNavigator: true);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (_) {
        return const _UpdatingDialog();
      },
    );

    try {
      await operation();

      navigator.pop();

      if (mounted && showSuccessSnack) {
        _showSnack(this.context, message: successMessage);
      }

      return true;
    } catch (_) {
      navigator.pop();

      if (mounted) {
        _showSnack(
          this.context,
          message: 'Could not update this wardrobe item.',
          error: true,
        );
      }

      return false;
    }
  }

  void _showSnack(
    BuildContext context, {
    required String message,
    bool error = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          backgroundColor: error ? AppColors.danger : AppColors.raised,
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: error ? Colors.white : AppColors.acid,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppType.body(
                    13,
                    color: error ? Colors.white : AppColors.bone,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}

enum _WardrobeItemAction { edit, markAsWorn, archive, restore }

class _HeroGallery extends StatefulWidget {
  const _HeroGallery({required this.item, required this.itemId});

  final WardrobeItemModel item;
  final String itemId;

  @override
  State<_HeroGallery> createState() => _HeroGalleryState();
}

class _HeroGalleryState extends State<_HeroGallery> {
  late final PageController _pageController;

  int _activeIndex = 0;

  List<String> get _imageUrls {
    return widget.item.images
        .map((image) {
          final rawUrl = (image.url != null && image.url!.trim().isNotEmpty)
              ? image.url
              : image.objectKey;

          return resolveImageUrl(rawUrl);
        })
        .whereType<String>()
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();

    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final urls = _imageUrls;

    return Stack(
      fit: StackFit.expand,
      children: [
        if (urls.isEmpty)
          const _HeroPlaceholder()
        else
          PageView.builder(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            itemCount: urls.length,
            onPageChanged: (index) {
              setState(() {
                _activeIndex = index;
              });
            },
            itemBuilder: (context, index) {
              return _PerspectiveImage(
                imageUrl: urls[index],
                heroTag: index == 0
                    ? 'wardrobe-item-${widget.itemId}'
                    : 'wardrobe-item-${widget.itemId}-$index',
                alignment: Alignment.center,
              );
            },
          ),

        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.18, 0.58, 1.0],
                  colors: [
                    Colors.black.withValues(alpha: 0.46),
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned(
          top: 116,
          right: 22,
          child: _HeroStatusBadge(item: widget.item),
        ),

        if (urls.length > 1)
          Positioned(
            left: 22,
            bottom: 92,
            child: _GalleryIndicator(
              count: urls.length,
              activeIndex: _activeIndex,
            ),
          ),

        Positioned(
          left: 22,
          bottom: 88,
          child: _CategoryPill(label: _enumLabel(widget.item.category.name)),
        ),
      ],
    );
  }

  static String _enumLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}'
                    '${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

class _PerspectiveImage extends StatefulWidget {
  const _PerspectiveImage({
    required this.imageUrl,
    required this.heroTag,
    required this.alignment,
  });

  final String imageUrl;
  final String heroTag;
  final Alignment alignment;

  @override
  State<_PerspectiveImage> createState() => _PerspectiveImageState();
}

class _PerspectiveImageState extends State<_PerspectiveImage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snapController;

  double _rotationX = 0;
  double _rotationY = 0;

  double _startRotationX = 0;
  double _startRotationY = 0;

  @override
  void initState() {
    super.initState();

    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    )..addListener(_handleSnapAnimation);
  }

  void _handleSnapAnimation() {
    final t = Curves.easeOutCubic.transform(_snapController.value);

    setState(() {
      _rotationX = _startRotationX * (1 - t);

      _rotationY = _startRotationY * (1 - t);
    });
  }

  void _onPointerMove(PointerMoveEvent event) {
    final size = context.size;

    if (size == null || size.width <= 0 || size.height <= 0) {
      return;
    }

    _snapController.stop();

    final dx = event.localPosition.dx / size.width - 0.5;

    final dy = event.localPosition.dy / size.height - 0.5;

    setState(() {
      _rotationY = (dx * 0.055).clamp(-0.055, 0.055);

      _rotationX = (-dy * 0.055).clamp(-0.055, 0.055);
    });
  }

  void _onPointerUp(PointerUpEvent event) {
    _startRotationX = _rotationX;
    _startRotationY = _rotationY;

    _snapController.forward(from: 0);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _startRotationX = _rotationX;
    _startRotationY = _rotationY;

    _snapController.forward(from: 0);
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.00125)
      ..rotateX(_rotationX)
      ..rotateY(_rotationY);

    return Listener(
      onPointerMove: _onPointerMove,
      onPointerUp: _onPointerUp,
      onPointerCancel: _onPointerCancel,
      child: Transform(
        alignment: Alignment.center,
        transform: transform,
        child: Hero(
          tag: widget.heroTag,
          child: AppNetworkImage(
            rawUrl: widget.imageUrl,
            fit: BoxFit.cover,
            alignment: widget.alignment,
            placeholder: const _HeroPlaceholder(),
          ),
        ),
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surface,
      child: Center(
        child: Transform.rotate(
          angle: -0.08,
          child: Icon(
            Icons.checkroom_rounded,
            size: 92,
            color: AppColors.hairlineStrong,
          ),
        ),
      ),
    );
  }
}

class _HeroStatusBadge extends StatelessWidget {
  const _HeroStatusBadge({required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    final archived = item.status == WardrobeItemStatus.archived;

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.42),
          border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 7,
                width: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: archived ? AppColors.danger : AppColors.acid,
                  boxShadow: [
                    BoxShadow(
                      color: (archived ? AppColors.danger : AppColors.acid)
                          .withValues(alpha: 0.55),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Text(
                archived ? 'ARCHIVED' : 'IN WARDROBE',
                style: AppType.label(
                  size: 10,
                  weight: FontWeight.w800,
                  tracking: 1.25,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.hairlineStrong),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: Text(
          label,
          style: AppType.label(
            size: 10,
            weight: FontWeight.w900,
            tracking: 1.1,
            color: AppColors.softBlack,
          ),
        ),
      ),
    );
  }
}

class _GalleryIndicator extends StatelessWidget {
  const _GalleryIndicator({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(math.min(count, 6), (index) {
        final active = index == activeIndex;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 5),
          height: 4,
          width: active ? 22 : 7,
          decoration: BoxDecoration(
            color: active
                ? AppColors.bone
                : AppColors.bone.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _HeroMeta extends StatelessWidget {
  const _HeroMeta({required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppType.display(34, color: AppColors.bone),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Flexible(
                    child: Text(
                      item.primaryColor,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(14, color: AppColors.muted),
                    ),
                  ),
                  if (item.brand != null) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 7),
                      child: Text(
                        '·',
                        style: TextStyle(color: AppColors.hairlineStrong),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        item.brand!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.body(14, color: AppColors.muted),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        _FavoriteBadge(favorite: item.isFavorite),
      ],
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  const _FavoriteBadge({required this.favorite});

  final bool favorite;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      height: 48,
      width: 48,
      decoration: BoxDecoration(
        color: favorite ? AppColors.terracotta : AppColors.pureWhite,
        shape: BoxShape.circle,
        border: Border.all(
          color: favorite ? AppColors.terracotta : AppColors.hairlineStrong,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: favorite ? AppColors.pureWhite : AppColors.charcoal,
        size: 20,
      ),
    );
  }
}

class _QuickStats extends StatelessWidget {
  const _QuickStats({required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _QuickStatTile(
            icon: Icons.repeat_rounded,
            eyebrow: 'WORN',
            value: '${item.wearCount}×',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickStatTile(
            icon: Icons.palette_outlined,
            eyebrow: 'COLOR',
            value: item.primaryColor,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _QuickStatTile(
            icon: Icons.layers_outlined,
            eyebrow: 'STYLE',
            value: item.style == null ? '—' : _enumLabel(item.style!.name),
          ),
        ),
      ],
    );
  }

  static String _enumLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}'
                    '${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

class _QuickStatTile extends StatelessWidget {
  const _QuickStatTile({
    required this.icon,
    required this.eyebrow,
    required this.value,
  });

  final IconData icon;
  final String eyebrow;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairlineStrong),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 15, 14, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: AppColors.olive),
          const SizedBox(height: 18),
          Text(
            eyebrow,
            style: AppType.label(
              size: 9,
              weight: FontWeight.w800,
              tracking: 1.4,
              color: AppColors.inkMuted,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.body(
              13,
              weight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
        ],
      ),
    );
  }
}

class _WearActionCard extends StatefulWidget {
  const _WearActionCard({required this.item, required this.onPressed});

  final WardrobeItemModel item;
  final VoidCallback? onPressed;

  @override
  State<_WearActionCard> createState() => _WearActionCardState();
}

class _WearActionCardState extends State<_WearActionCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: disabled
          ? null
          : (_) {
              setState(() {
                _pressed = true;
              });
            },
      onTapCancel: disabled
          ? null
          : () {
              setState(() {
                _pressed = false;
              });
            },
      onTapUp: disabled
          ? null
          : (_) {
              setState(() {
                _pressed = false;
              });

              widget.onPressed?.call();
            },
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: disabled ? AppColors.paperRaised : AppColors.charcoal,
            border: Border.all(
              color: disabled
                  ? AppColors.hairlineStrong
                  : AppColors.charcoal,
            ),
            boxShadow: disabled
                ? null
                : [
                    BoxShadow(
                      color: AppColors.charcoal.withValues(alpha: 0.12),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: disabled
                      ? AppColors.paperSurface
                      : AppColors.warmIvory.withValues(alpha: 0.14),
                ),
                child: Icon(
                  Icons.check_rounded,
                  color: disabled ? AppColors.inkMuted : AppColors.warmIvory,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      disabled ? 'ARCHIVED PIECE' : 'ACTIVE ROTATION',
                      style: AppType.label(
                        size: 9,
                        weight: FontWeight.w800,
                        tracking: 1.6,
                        color: disabled
                            ? AppColors.inkMuted
                            : AppColors.olive,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      disabled
                          ? 'Restore to wear this piece'
                          : 'Mark this piece as worn',
                      style: AppType.body(
                        14.5,
                        weight: FontWeight.w700,
                        color: disabled
                            ? AppColors.inkMuted
                            : AppColors.warmIvory,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                color: disabled ? AppColors.inkMuted : AppColors.warmIvory,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.eyebrow, required this.title});

  final String eyebrow;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              eyebrow,
              style: AppType.label(
                size: 10,
                weight: FontWeight.w900,
                tracking: 2.0,
                color: AppColors.acid,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(child: _ScribbleLine()),
          ],
        ),
        const SizedBox(height: 8),
        Text(title, style: AppType.display(24, color: AppColors.bone)),
      ],
    );
  }
}

class _ScribbleLine extends StatelessWidget {
  const _ScribbleLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 12,
      child: CustomPaint(painter: _ScribbleLinePainter()),
    );
  }
}

class _ScribbleLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();

    path.moveTo(0, size.height * 0.58);

    path.quadraticBezierTo(
      size.width * 0.18,
      0,
      size.width * 0.36,
      size.height * 0.54,
    );

    path.quadraticBezierTo(
      size.width * 0.52,
      size.height * 1.0,
      size.width * 0.68,
      size.height * 0.38,
    );

    path.quadraticBezierTo(size.width * 0.86, 0, size.width, size.height * 0.5);

    final paint = Paint()
      ..color = AppColors.acid.withValues(alpha: 0.45)
      ..strokeWidth = 1.15
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _DetailsCard extends StatelessWidget {
  const _DetailsCard({required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairlineStrong),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.palette_outlined,
            label: context.l10n.primaryColorLabel,
            value: item.primaryColor,
          ),
          _DetailRow(
            icon: Icons.grid_view_rounded,
            label: 'Pattern',
            value: _enumLabel(item.pattern.name),
          ),
          if (item.material != null)
            _DetailRow(
              icon: Icons.texture_outlined,
              label: context.l10n.materialLabel,
              value: item.material!,
            ),
          if (item.style != null)
            _DetailRow(
              icon: Icons.auto_awesome_outlined,
              label: context.l10n.styleLabel,
              value: _enumLabel(item.style!.name),
            ),
          if (item.size != null)
            _DetailRow(
              icon: Icons.straighten_outlined,
              label: context.l10n.sizeLabel,
              value: item.size!,
            ),
          if (item.brand != null)
            _DetailRow(
              icon: Icons.sell_outlined,
              label: context.l10n.brandLabel,
              value: item.brand!,
            ),
          _DetailRow(
            icon: Icons.repeat_rounded,
            label: context.l10n.timesWorn,
            value: item.wearCount.toString(),
          ),
          _DetailRow(
            icon: Icons.radio_button_checked_rounded,
            label: 'Status',
            value: _enumLabel(item.status.name),
            valueColor: item.status == WardrobeItemStatus.archived
                ? AppColors.danger
                : AppColors.olive,
            isLast: true,
          ),
        ],
      ),
    );
  }

  static String _enumLabel(String value) {
    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}'
                    '${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: AppColors.paperRaised,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.hairlineStrong, width: 0.8),
            ),
            child: Icon(icon, size: 16, color: AppColors.charcoal),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppType.label(size: 9.5, color: AppColors.inkMuted)),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.body(
                      14,
                      weight: FontWeight.w700,
                      color: valueColor ?? AppColors.charcoal,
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
}

class _NotesCard extends StatelessWidget {
  const _NotesCard({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.paperRaised,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.hairlineStrong),
      ),
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          Positioned(
            right: 0,
            top: 0,
            child: Icon(
              Icons.format_quote_rounded,
              size: 56,
              color: AppColors.charcoal.withValues(alpha: 0.06),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NOTE',
                style: AppType.label(
                  size: 9.5,
                  weight: FontWeight.w900,
                  tracking: 1.8,
                  color: AppColors.terracotta,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                notes.trim(),
                style: AppType.body(14.5, color: AppColors.charcoal, height: 1.55),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BottomActionsHint extends StatelessWidget {
  const _BottomActionsHint({required this.item, required this.onPressed});

  final WardrobeItemModel item;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.muted,
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.tune_rounded, size: 17),
          const SizedBox(width: 8),
          Text(
            'Manage item',
            style: AppType.body(
              13,
              weight: FontWeight.w700,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _WardrobeActionSheet extends StatelessWidget {
  const _WardrobeActionSheet({required this.item});

  final WardrobeItemModel item;

  @override
  Widget build(BuildContext context) {
    final archived = item.status == WardrobeItemStatus.archived;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: ColoredBox(
            color: AppColors.raised,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 4,
                    width: 42,
                    decoration: BoxDecoration(
                      color: AppColors.hairlineStrong,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ITEM ACTIONS',
                              style: AppType.label(
                                size: 9,
                                weight: FontWeight.w900,
                                tracking: 1.8,
                                color: AppColors.acid,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              item.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppType.display(21, color: AppColors.bone),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _ActionSheetTile(
                    icon: Icons.edit_outlined,
                    title: 'Edit item',
                    subtitle: 'Update details and preferences',
                    onTap: () {
                      Navigator.of(context).pop(_WardrobeItemAction.edit);
                    },
                  ),
                  if (!archived)
                    _ActionSheetTile(
                      icon: Icons.check_rounded,
                      title: 'Mark as worn',
                      subtitle: 'Record another wear event',
                      onTap: () {
                        Navigator.of(context)
                            .pop(_WardrobeItemAction.markAsWorn);
                      },
                    ),
                  _ActionSheetTile(
                    icon: archived
                        ? Icons.unarchive_outlined
                        : Icons.archive_outlined,
                    title: archived ? 'Restore' : 'Archive',
                    subtitle: archived
                        ? 'Return it to your active wardrobe'
                        : 'Hide it from your active wardrobe',
                    destructive: !archived,
                    onTap: () {
                      Navigator.of(context).pop(
                        archived
                            ? _WardrobeItemAction.restore
                            : _WardrobeItemAction.archive,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionSheetTile extends StatefulWidget {
  const _ActionSheetTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  State<_ActionSheetTile> createState() => _ActionSheetTileState();
}

class _ActionSheetTileState extends State<_ActionSheetTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.destructive ? AppColors.danger : AppColors.bone;

    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _pressed = true;
        });
      },
      onTapCancel: () {
        setState(() {
          _pressed = false;
        });
      },
      onTapUp: (_) {
        setState(() {
          _pressed = false;
        });

        widget.onTap();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(13),
        transform: Matrix4.translationValues(0.0, _pressed ? 1.5 : 0.0, 0.0),
        decoration: BoxDecoration(
          color: _pressed ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _pressed ? AppColors.hairline : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: widget.destructive
                    ? AppColors.danger.withValues(alpha: 0.10)
                    : AppColors.surface,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(widget.icon, color: accent, size: 20),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: AppType.body(
                      14,
                      weight: FontWeight.w800,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    widget.subtitle,
                    style: AppType.body(12, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}

class _Reveal extends StatefulWidget {
  const _Reveal({required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  State<_Reveal> createState() => _RevealState();
}

class _RevealState extends State<_Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );

    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
      child: widget.child,
      builder: (context, child) {
        final value = _controller.value;

        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }
}

class _GlassBackButton extends StatelessWidget {
  const _GlassBackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _GlassActionButton(
      icon: Icons.arrow_back_rounded,
      tooltip: 'Back',
      onPressed: onPressed,
    );
  }
}

class _GlassActionButton extends StatelessWidget {
  const _GlassActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.black.withValues(alpha: 0.34),
          child: InkWell(
            onTap: onPressed,
            child: Container(
              height: 46,
              width: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: AppColors.bone, size: 20),
            ),
          ),
        ),
      ),
    );
  }
}

class _UpdatingDialog extends StatelessWidget {
  const _UpdatingDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: ColoredBox(
          color: AppColors.raised,
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                const SizedBox(
                  height: 26,
                  width: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.3,
                    color: AppColors.acid,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Updating wardrobe',
                        style: AppType.body(
                          15,
                          weight: FontWeight.w800,
                          color: AppColors.bone,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Applying your changes…',
                        style: AppType.body(12, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


class _DetailErrorView extends StatelessWidget {
  const _DetailErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 82,
              width: 82,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                border: Border.all(color: AppColors.hairline),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 34,
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'Couldn\'t load this item',
              textAlign: TextAlign.center,
              style: AppType.display(27, color: AppColors.bone),
            ),
            const SizedBox(height: 9),
            Text(
              'Something went wrong while loading your wardrobe. '
              'Check your connection and try again.',
              textAlign: TextAlign.center,
              style: AppType.body(13.5, color: AppColors.muted, height: 1.45),
            ),
            const SizedBox(height: 24),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.charcoal,
                foregroundColor: AppColors.pureWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              onPressed: onRetry,
              child: const Text('Try again'),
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
      backgroundColor: AppColors.warmIvory,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 88,
                  width: 88,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.hairline),
                  ),
                  child: const Icon(
                    Icons.lock_outline_rounded,
                    size: 34,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Sign in to view this item',
                  textAlign: TextAlign.center,
                  style: AppType.display(26, color: AppColors.bone),
                ),
                const SizedBox(height: 9),
                Text(
                  'Your wardrobe is waiting.',
                  textAlign: TextAlign.center,
                  style: AppType.body(14, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
