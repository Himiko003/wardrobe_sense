import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/feedback/empty_state.dart';
import '../../../../shared/widgets/feedback/error_state.dart';
import '../../../../shared/widgets/feedback/loading_state.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../stylist/presentation/providers/stylist_providers.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';
import '../../presentation/providers/wardrobe_providers.dart';
import '../widgets/wardrobe_item_action_sheet.dart';
import '../widgets/wardrobe_item_details_panel.dart';
import '../widgets/wardrobe_item_gallery.dart';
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

    if (resolvedUserId == null) return null;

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
      loading: () => const Scaffold(
        backgroundColor: AppColors.primaryCanvas,
        body: Center(child: LoadingState(message: 'Loading garment...')),
      ),
      error: (error, stackTrace) {
        return Scaffold(
          backgroundColor: AppColors.primaryCanvas,
          appBar: AppBar(
            backgroundColor: AppColors.primaryCanvas,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leadingWidth: 64,
            leading: EditorialBackButton(
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          body: Center(
            child: ErrorState(
              title: 'Couldn\'t load this item',
              message:
                  'Something went wrong while loading your wardrobe. Check your connection and try again.',
              retryLabel: 'Try again',
              onRetry: () => ref.invalidate(wardrobeItemDetailProvider(args)),
            ),
          ),
        );
      },
      data: (item) => _buildDetailPage(context: context, item: item, args: args),
    );
  }

  Widget _buildDetailPage({
    required BuildContext context,
    required WardrobeItemModel item,
    required WardrobeItemDetailArgs args,
  }) {
    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          final rightPanel = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WardrobeItemHeaderMeta(item: item),
              const SizedBox(height: 20),
              WardrobeItemQuickStats(item: item),
              const SizedBox(height: 20),
              WardrobeWearActionCard(
                item: item,
                onPressed: item.status == WardrobeItemStatus.archived
                    ? null
                    : () => _markAsWorn(context, args),
              ),
              const SizedBox(height: 28),
              Text(
                'ITEM DETAILS',
                style: AppType.label(
                  size: 11,
                  weight: FontWeight.w700,
                  tracking: 1.2,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Specifications',
                style: AppType.heading(26, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
              ),
              const SizedBox(height: 12),
              WardrobeDetailsCard(item: item),
              if (item.notes != null && item.notes!.trim().isNotEmpty) ...[
                const SizedBox(height: 18),
                WardrobeNotesCard(notes: item.notes!),
              ],
              const SizedBox(height: 20),
              AppButton(
                label: 'Manage item',
                icon: Icons.tune_rounded,
                variant: AppButtonVariant.outline,
                height: 46,
                onPressed: () => _openActions(context, item: item, args: args),
              ),
              const SizedBox(height: 24),
            ],
          );

          if (isDesktop) {
            return Column(
              children: [
                SafeArea(
                  bottom: false,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            EditorialBackButton(
                              onPressed: () => Navigator.of(context).maybePop(),
                            ),
                            WardrobeDetailActionIconButton(
                              icon: Icons.more_horiz_rounded,
                              tooltip: 'Item actions',
                              onPressed: () =>
                                  _openActions(context, item: item, args: args),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
                    physics: const BouncingScrollPhysics(
                      parent: AlwaysScrollableScrollPhysics(),
                    ),
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1080),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: AspectRatio(
                                  aspectRatio: 3 / 3.7,
                                  child: WardrobeItemGallery(
                                    item: item,
                                    itemId: widget.itemId,
                                    desktopFrame: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 36),
                              Expanded(flex: 6, child: rightPanel),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.only(bottom: 40),
                physics: const BouncingScrollPhysics(
                  parent: AlwaysScrollableScrollPhysics(),
                ),
                children: [
                  SizedBox(
                    height: 440,
                    child: WardrobeItemGallery(
                      item: item,
                      itemId: widget.itemId,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
                    child: rightPanel,
                  ),
                ],
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        EditorialBackButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        WardrobeDetailActionIconButton(
                          icon: Icons.more_horiz_rounded,
                          tooltip: 'Item actions',
                          onPressed: () =>
                              _openActions(context, item: item, args: args),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _openActions(
    BuildContext context, {
    required WardrobeItemModel item,
    required WardrobeItemDetailArgs args,
  }) async {
    final action = await showModalBottomSheet<WardrobeItemAction>(
      context: context,
      useRootNavigator: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      isScrollControlled: true,
      builder: (_) => WardrobeActionSheet(item: item),
    );

    if (!context.mounted || action == null) return;

    switch (action) {
      case WardrobeItemAction.edit:
        await _edit(context, args, item);
      case WardrobeItemAction.markAsWorn:
        await _markAsWorn(context, args);
      case WardrobeItemAction.archive:
        await _archive(context, args);
      case WardrobeItemAction.restore:
        await _restore(context, args);
      case WardrobeItemAction.delete:
        await _deletePermanently(context, item, args);
    }
  }

  Future<void> _edit(
    BuildContext context,
    WardrobeItemDetailArgs args,
    WardrobeItemModel item,
  ) async {
    final updatedItem = await Navigator.of(context).push<WardrobeItemModel>(
      MaterialPageRoute(
        builder: (_) => WardrobeItemEditScreen(item: item, userId: args.userId),
      ),
    );

    if (updatedItem == null) return;

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);

    if (!context.mounted) return;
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

    if (!success) return;
    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(savedOutfitsProvider);
  }

  Future<void> _archive(
    BuildContext context,
    WardrobeItemDetailArgs args,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.primaryCanvas,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            side: const BorderSide(color: AppColors.hairlineDivider),
          ),
          title: Text(
            'Archive item?',
            style: AppType.heading(24, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
          ),
          content: Text(
            'This piece will disappear from your active wardrobe. You can restore it later.',
            style: AppType.body(13.5, color: AppColors.secondaryMutedText, height: 1.45),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryMutedText),
              ),
            ),
            AppButton(
              label: 'Archive',
              expand: false,
              height: 44,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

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

    if (!success || !context.mounted) return;

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(savedOutfitsProvider);

    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Item archived.')));
  }

  Future<void> _deletePermanently(
    BuildContext context,
    WardrobeItemModel item,
    WardrobeItemDetailArgs args,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.primaryCanvas,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            side: const BorderSide(color: AppColors.hairlineDivider),
          ),
          title: Text(
            'Delete permanently?',
            style: AppType.heading(
              24,
              weight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          content: Text(
            '"${item.name}" along with its photos and wear history will be permanently removed. This cannot be undone.',
            style: AppType.body(
              13.5,
              color: AppColors.secondaryMutedText,
              height: 1.45,
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.secondaryMutedText),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: AppColors.primaryCanvas,
                minimumSize: const Size(0, 44),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final success = await _runWithProgress(
      context: context,
      operation: () async {
        final repository = ref.read(wardrobeRepositoryProvider);
        await repository.deleteItemPermanently(
          userId: args.userId,
          itemId: args.itemId,
        );
      },
      successMessage: 'Item deleted permanently.',
      showSuccessSnack: false,
    );

    if (!success || !context.mounted) return;

    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(savedOutfitsProvider);

    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Item deleted permanently.')),
    );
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

    if (!success) return;
    ref.invalidate(wardrobeItemDetailProvider(args));
    ref.invalidate(wardrobeListControllerProvider(args.userId));
    ref.invalidate(wardrobeGapsProvider);
    ref.invalidate(outfitGeneratorProvider);
    ref.invalidate(productCompatibilityProvider);
    ref.invalidate(recommendedProductsProvider);
    ref.invalidate(savedOutfitsProvider);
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
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (_) => const WardrobeUpdatingDialog(),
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
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          backgroundColor:
              error ? AppColors.danger : AppColors.deepLuxuryAccent,
          content: Row(
            children: [
              Icon(
                error
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_outline_rounded,
                size: 20,
                color: AppColors.primaryCanvas,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppType.body(13.5, weight: FontWeight.w500, color: AppColors.primaryCanvas),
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
    return const Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      body: SafeArea(
        child: Center(
          child: EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'Sign in to view this item',
            message: 'Sign in to view garments in your wardrobe.',
          ),
        ),
      ),
    );
  }
}
