import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../data/models/wardrobe_enums.dart';
import '../../data/models/wardrobe_item_model.dart';

String formatWardrobeEnumLabel(String value) {
  return value
      .replaceAll('_', ' ')
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map(
        (word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

class WardrobeItemGallery extends StatefulWidget {
  const WardrobeItemGallery({
    super.key,
    required this.item,
    required this.itemId,
    this.desktopFrame = false,
  });

  final WardrobeItemModel item;
  final String itemId;
  final bool desktopFrame;

  @override
  State<WardrobeItemGallery> createState() => _WardrobeItemGalleryState();
}

class _WardrobeItemGalleryState extends State<WardrobeItemGallery> {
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
    final archived = widget.item.status == WardrobeItemStatus.archived;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.secondarySurface,
        borderRadius: BorderRadius.circular(
          widget.desktopFrame ? AppRadius.xs : 0,
        ),
        border: widget.desktopFrame
            ? Border.all(color: AppColors.hairlineDivider)
            : const Border(
                bottom: BorderSide(color: AppColors.hairlineDivider),
              ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (urls.isEmpty)
            const _HeroPlaceholder()
          else
            PageView.builder(
              controller: _pageController,
              physics: const BouncingScrollPhysics(),
              itemCount: urls.length,
              onPageChanged: (index) => setState(() => _activeIndex = index),
              itemBuilder: (context, index) {
                return Hero(
                  tag: index == 0
                      ? 'wardrobe-item-${widget.itemId}'
                      : 'wardrobe-item-${widget.itemId}-$index',
                  child: AppNetworkImage(
                    rawUrl: urls[index],
                    fit: BoxFit.cover,
                    placeholder: const _HeroPlaceholder(),
                  ),
                );
              },
            ),
          if (!widget.desktopFrame)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 92,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.34),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _OverlayTag(
                      label: formatWardrobeEnumLabel(
                        widget.item.category.name,
                      ).toUpperCase(),
                    ),
                    _OverlayTag(
                      label: archived ? 'ARCHIVED' : 'IN WARDROBE',
                      isWarning: archived,
                    ),
                  ],
                ),
                if (urls.length > 1)
                  _GalleryIndicator(
                    count: urls.length,
                    activeIndex: _activeIndex,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPlaceholder extends StatelessWidget {
  const _HeroPlaceholder();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: AppColors.secondarySurface,
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 72,
          color: AppColors.sageInk,
        ),
      ),
    );
  }
}

class _OverlayTag extends StatelessWidget {
  const _OverlayTag({
    required this.label,
    this.isWarning = false,
  });

  final String label;
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isWarning
            ? AppColors.dangerTint.withValues(alpha: 0.96)
            : AppColors.primaryCanvas.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: isWarning ? AppColors.danger : AppColors.controlBorder,
          width: 0.9,
        ),
      ),
      child: Text(
        label,
        style: AppType.label(
          size: 10.5,
          weight: FontWeight.w700,
          tracking: 0.9,
          color: isWarning ? AppColors.danger : AppColors.primaryTypographyInk,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: AppColors.controlBorder, width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(math.min(count, 6), (index) {
          final active = index == activeIndex;
          return AnimatedContainer(
            duration: AppMotion.fast,
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            height: 4,
            width: active ? 16 : 5,
            decoration: BoxDecoration(
              color: active
                  ? AppColors.deepLuxuryAccent
                  : AppColors.controlBorder,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
          );
        }),
      ),
    );
  }
}

class WardrobeDetailActionIconButton extends StatelessWidget {
  const WardrobeDetailActionIconButton({
    super.key,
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
      child: Pressable(
        semanticLabel: tooltip,
        focusRadius: AppRadius.pill,
        scale: 0.94,
        onTap: onPressed,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: Container(
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primaryCanvas.withValues(alpha: 0.94),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.controlBorder,
                  width: 0.9,
                ),
              ),
              child: Icon(
                icon,
                color: AppColors.deepLuxuryAccent,
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
