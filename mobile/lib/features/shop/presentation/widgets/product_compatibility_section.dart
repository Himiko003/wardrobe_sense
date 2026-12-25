import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/product_compatibility_model.dart';
import '../../data/models/product_model.dart';
import '../providers/shop_providers.dart';

/// Formats raw enum values like `ALL_SEASON` or `SMART_CASUAL` into `All Season`
/// or `Smart Casual` for readable garment details.
String formatCatalogEnumLabel(String raw) {
  final words = raw
      .replaceAll('_', ' ')
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty);

  return words
      .map(
        (w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
      )
      .join(' ');
}

class ProductCompatibilitySection extends ConsumerWidget {
  const ProductCompatibilitySection({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated =
        ref.watch(authControllerProvider) is AuthStateAuthenticated;
    if (!isAuthenticated) {
      return Container(
        decoration: BoxDecoration(
          color: AppColors.sageSurfaceTint,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.auto_awesome_outlined,
              size: 18,
              color: AppColors.deepLuxuryAccent,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Sign in to see how this piece pairs with your wardrobe.',
                style: AppType.body(13, color: AppColors.primaryTypographyInk),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => context.push('/auth/login'),
              child: Text(
                'Sign In',
                style: AppType.label(
                  size: 12,
                  weight: FontWeight.w600,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final compatAsync = ref.watch(productCompatibilityProvider(product.id));

    return compatAsync.when(
      data: (compat) => _CompatibilityCard(compat: compat),
      loading: () => Container(
        decoration: BoxDecoration(
          color: AppColors.sageSurfaceTint,
          borderRadius: BorderRadius.circular(AppRadius.xs),
          border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
        ),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Checking wardrobe match...',
                style: AppType.body(13, color: AppColors.deepLuxuryAccent),
              ),
            ),
          ],
        ),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _CompatibilityCard extends StatelessWidget {
  const _CompatibilityCard({required this.compat});

  final ProductCompatibilityModel compat;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.sageSurfaceTint,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'WARDROBE COMPATIBILITY',
                  style: AppType.label(
                    size: 11,
                    weight: FontWeight.w700,
                    tracking: 1.2,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(
                    color: AppColors.controlBorder,
                    width: 0.8,
                  ),
                ),
                child: Text(
                  '${compat.overallScore}% MATCH',
                  style: AppType.label(
                    size: 10.5,
                    weight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                    tracking: 0.7,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(left: 12),
            decoration: const BoxDecoration(
              border: Border(
                left: BorderSide(
                  color: AppColors.sageInk,
                  width: 2.0,
                ),
              ),
            ),
            child: Text(
              compat.explanation,
              style: AppType.heading(17, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, height: 1.35, italic: true),
            ),
          ),
          if (compat.gapRecommendation != null &&
              compat.gapRecommendation!.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.primaryCanvas,
                borderRadius: BorderRadius.circular(AppRadius.xs),
                border: Border.all(
                  color: AppColors.hairlineDivider,
                  width: 0.9,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.deepLuxuryAccent,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Fills Gap: ${compat.gapRecommendation!}',
                      style: AppType.body(12.5, weight: FontWeight.w600, color: AppColors.deepLuxuryAccent),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  title: 'Color Harmony',
                  score: compat.colorScore,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  title: 'Style Fit',
                  score: compat.styleScore,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MetricTile(
                  title: 'Occasion',
                  score: compat.occasionScore,
                ),
              ),
            ],
          ),
          if (compat.pairedItems.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              'PAIRS SEAMLESSLY WITH YOUR CLOSET',
              style: AppType.label(
                size: 10.5,
                weight: FontWeight.w700,
                tracking: 1.1,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 126,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: compat.pairedItems.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final owned = compat.pairedItems[index];
                  return Pressable(
                    semanticLabel: owned.name,
                    focusRadius: AppRadius.xs,
                    onTap: () => context.push('/wardrobe/${owned.id}'),
                    child: Container(
                      width: 96,
                      decoration: BoxDecoration(
                        color: AppColors.primaryCanvas,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        border: Border.all(
                          color: AppColors.hairlineDivider,
                          width: 0.9,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: AppNetworkImage(
                              rawUrl: resolveImageUrl(owned.imageUrl),
                              fit: BoxFit.cover,
                              placeholder: Container(
                                color: AppColors.secondarySurface,
                                child: const Center(
                                  child: Icon(
                                    Icons.checkroom_outlined,
                                    size: 22,
                                    color: AppColors.secondaryMutedText,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            child: Text(
                              owned.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppType.body(11, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.title, required this.score});

  final String title;
  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider, width: 0.9),
      ),
      child: Column(
        children: [
          Text(
            '$score%',
            style: AppType.label(size: 14, color: AppColors.deepLuxuryAccent, weight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppType.body(10.5, weight: FontWeight.w500, color: AppColors.secondaryMutedText),
          ),
        ],
      ),
    );
  }
}
