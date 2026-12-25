import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../stylist/data/models/saved_outfit_model.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';
import '../../../wardrobe/data/models/wardrobe_item_model.dart';

class _EnsembleTileData {
  const _EnsembleTileData({
    required this.name,
    required this.slotLabel,
    required this.imageUrl,
    this.wardrobeItemId,
  });

  final String name;
  final String slotLabel;
  final String? imageUrl;
  final String? wardrobeItemId;
}

/// Editorial look spread for the Home screen.
///
/// Uses only authentic saved outfits or actual user wardrobe garments with
/// zero overlapping image layers and zero synthetic match scores or stock fillers.
class HomeOutfitFeature extends StatelessWidget {
  const HomeOutfitFeature({
    super.key,
    required this.items,
    required this.savedOutfits,
    required this.userId,
  });

  final List<WardrobeItemModel> items;
  final List<SavedOutfitModel> savedOutfits;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    if (savedOutfits.isNotEmpty && savedOutfits.first.items.isNotEmpty) {
      final outfit = savedOutfits.first;
      final tiles = outfit.items
          .take(4)
          .map(
            (item) => _EnsembleTileData(
              name: item.name,
              slotLabel: _formatCategory(item.category),
              imageUrl: resolveImageUrl(item.imageUrl),
              wardrobeItemId: item.id,
            ),
          )
          .toList(growable: false);

      return _EditorialEnsembleCard(
        kicker: 'SAVED OUTFIT',
        title: outfit.name?.trim().isNotEmpty == true
            ? outfit.name!.trim()
            : _buildCompositeTitle(tiles.map((t) => t.name).toList()),
        subtitle: outfit.explanation?.trim().isNotEmpty == true
            ? outfit.explanation!.trim()
            : '${tiles.length} ${tiles.length == 1 ? 'piece' : 'pieces'} from your personal collection.',
        scoreBadge: outfit.score != null
            ? '${outfit.score!.round()}% Match'
            : null,
        tiles: tiles,
        userId: userId,
        primaryCtaLabel: 'Open in Stylist',
        onPrimaryAction: () => context.go('/stylist'),
      );
    }

    if (items.isNotEmpty) {
      final picked = _pickRepresentativePieces(items);
      final tiles = picked
          .map(
            (item) => _EnsembleTileData(
              name: item.name,
              slotLabel: _formatCategory(item.category.name),
              imageUrl: item.images.isNotEmpty
                  ? resolveImageUrl(
                      item.images.first.url ?? item.images.first.objectKey,
                    )
                  : null,
              wardrobeItemId: item.id,
            ),
          )
          .toList(growable: false);

      return _EditorialEnsembleCard(
        kicker: 'WARDROBE SELECTION',
        title: _buildCompositeTitle(tiles.map((t) => t.name).toList()),
        subtitle:
            'Composed from pieces currently in your wardrobe. Open Stylist to generate tailored combinations.',
        scoreBadge: null,
        tiles: tiles,
        userId: userId,
        primaryCtaLabel: 'Compose Look',
        onPrimaryAction: () => context.go('/stylist'),
      );
    }

    return _EmptyArchiveHero(userId: userId);
  }

  List<WardrobeItemModel> _pickRepresentativePieces(
    List<WardrobeItemModel> all,
  ) {
    final result = <WardrobeItemModel>[];
    final preferredOrder = [
      WardrobeCategory.tops,
      WardrobeCategory.bottoms,
      WardrobeCategory.outerwear,
      WardrobeCategory.footwear,
      WardrobeCategory.accessories,
    ];

    for (final category in preferredOrder) {
      final match = all.where((i) => i.category == category).firstOrNull;
      if (match != null && !result.any((r) => r.id == match.id)) {
        result.add(match);
      }
      if (result.length == 4) return result;
    }

    for (final item in all) {
      if (!result.any((r) => r.id == item.id)) {
        result.add(item);
      }
      if (result.length == 4) break;
    }
    return result;
  }

  String _buildCompositeTitle(List<String> names) {
    if (names.isEmpty) return 'Daily Selection';
    if (names.length == 1) return names.first;
    return '${names[0]} & ${names[1]}';
  }

  String _formatCategory(String raw) {
    final clean = raw.replaceAll('_', ' ').trim();
    if (clean.isEmpty) return 'PIECE';
    return clean.toUpperCase();
  }
}

class _EditorialEnsembleCard extends StatelessWidget {
  const _EditorialEnsembleCard({
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.scoreBadge,
    required this.tiles,
    required this.userId,
    required this.primaryCtaLabel,
    required this.onPrimaryAction,
  });

  final String kicker;
  final String title;
  final String subtitle;
  final String? scoreBadge;
  final List<_EnsembleTileData> tiles;
  final String? userId;
  final String primaryCtaLabel;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 720;

          final header = Wrap(
            spacing: 8,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                kicker,
                style: AppType.label(
                  size: 11,
                  weight: FontWeight.w700,
                  tracking: 1.4,
                  color: AppColors.secondaryMutedText,
                ),
              ),
              if (scoreBadge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepLuxuryAccent,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                  ),
                  child: Text(
                    scoreBadge!,
                    style: AppType.label(
                      size: 10.5,
                      weight: FontWeight.w700,
                      tracking: 0.8,
                      color: AppColors.primaryCanvas,
                    ),
                  ),
                ),
            ],
          );

          final photoGrid = _EnsemblePhotoGrid(tiles: tiles, userId: userId);

          final narrative = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (isDesktop) ...[
                    header,
                    const SizedBox(height: 14),
                  ],
                  Text(
                    title,
                    style: AppType.heading(isDesktop ? 30 : 25, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.3, height: 1.12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: AppType.body(13, color: AppColors.secondaryMutedText, height: 1.45),
                  ),
                  if (tiles.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    const Divider(height: 1, color: AppColors.hairlineDivider),
                    const SizedBox(height: 10),
                    ...tiles.map(
                      (tile) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 88,
                              child: Text(
                                tile.slotLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.label(
                                  size: 10.5,
                                  color: AppColors.sageInk,
                                  tracking: 0.8,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                tile.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.body(
                                  13,
                                  weight: FontWeight.w600,
                                  color: AppColors.primaryTypographyInk,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  AppButton(
                    label: primaryCtaLabel,
                    variant: AppButtonVariant.filled,
                    expand: false,
                    onPressed: onPrimaryAction,
                  ),
                  AppButton(
                    label: 'Browse Shop',
                    variant: AppButtonVariant.outline,
                    expand: false,
                    onPressed: () => context.go('/shop'),
                  ),
                ],
              ),
            ],
          );

          if (isDesktop) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: photoGrid),
                const SizedBox(width: 24),
                Expanded(flex: 5, child: narrative),
              ],
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              const SizedBox(height: 12),
              photoGrid,
              const SizedBox(height: 16),
              narrative,
            ],
          );
        },
      ),
    );
  }
}

class _EnsemblePhotoGrid extends StatelessWidget {
  const _EnsemblePhotoGrid({required this.tiles, required this.userId});

  final List<_EnsembleTileData> tiles;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    if (tiles.length == 1) {
      return AspectRatio(
        aspectRatio: 4 / 3,
        child: _EnsembleImageTile(tile: tiles.first, userId: userId),
      );
    }

    if (tiles.length == 2) {
      return Row(
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: _EnsembleImageTile(tile: tiles[0], userId: userId),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AspectRatio(
              aspectRatio: 3 / 4,
              child: _EnsembleImageTile(tile: tiles[1], userId: userId),
            ),
          ),
        ],
      );
    }

    if (tiles.length == 3) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final spacing = 10.0;
          final leftWidth = (constraints.maxWidth - spacing) * 0.56;
          final rightWidth = constraints.maxWidth - spacing - leftWidth;
          final rightTileHeight = rightWidth * 0.95;
          final totalHeight = rightTileHeight * 2 + spacing;

          return SizedBox(
            height: totalHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: leftWidth,
                  child: _EnsembleImageTile(tile: tiles[0], userId: userId),
                ),
                SizedBox(width: spacing),
                SizedBox(
                  width: rightWidth,
                  child: Column(
                    children: [
                      Expanded(
                        child: _EnsembleImageTile(
                          tile: tiles[1],
                          userId: userId,
                        ),
                      ),
                      SizedBox(height: spacing),
                      Expanded(
                        child: _EnsembleImageTile(
                          tile: tiles[2],
                          userId: userId,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 4 / 4.4,
      ),
      itemBuilder: (context, index) => _EnsembleImageTile(
        tile: tiles[index],
        userId: userId,
      ),
    );
  }
}

class _EnsembleImageTile extends StatelessWidget {
  const _EnsembleImageTile({required this.tile, required this.userId});

  final _EnsembleTileData tile;
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final canOpen = tile.wardrobeItemId != null && tile.wardrobeItemId!.isNotEmpty;

    final frame = Container(
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppNetworkImage(
            rawUrl: tile.imageUrl,
            fit: BoxFit.cover,
            placeholder: Container(
              color: AppColors.primaryCanvas,
              child: const Center(
                child: Icon(
                  Icons.checkroom_outlined,
                  size: 28,
                  color: AppColors.sageInk,
                ),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 8,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 140),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryCanvas.withValues(alpha: 0.95),
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(
                    color: AppColors.controlBorder,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  tile.slotLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(
                    size: 10.5,
                    weight: FontWeight.w700,
                    tracking: 0.7,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (!canOpen) return frame;

    return Pressable(
      semanticLabel: '${tile.slotLabel}: ${tile.name}',
      focusRadius: AppRadius.xs,
      scale: 0.985,
      onTap: () => context.push('/wardrobe/${tile.wardrobeItemId}', extra: userId),
      child: frame,
    );
  }
}

class _EmptyArchiveHero extends StatelessWidget {
  const _EmptyArchiveHero({required this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.checkroom_outlined,
            size: 26,
            color: AppColors.deepLuxuryAccent,
          ),
          const SizedBox(height: 14),
          Text(
            'Start Your Wardrobe Archive',
            style: AppType.heading(30, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
          ),
          const SizedBox(height: 8),
          Text(
            'Add garments from your closet to view rotation tracking, color pairing, and outfit suggestions.',
            style: AppType.body(13.5, color: AppColors.secondaryMutedText, height: 1.45),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: 'Add First Garment',
            variant: AppButtonVariant.filled,
            expand: false,
            onPressed: () => context.push('/wardrobe/add', extra: userId),
          ),
        ],
      ),
    );
  }
}
