import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../data/models/product_model.dart';
import '../../data/models/product_review_model.dart';
import '../providers/shop_providers.dart';

class ProductReviewsSection extends ConsumerWidget {
  const ProductReviewsSection({super.key, required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(productReviewsProvider(product.id));
    final isAuthenticated =
        ref.watch(authControllerProvider) is AuthStateAuthenticated;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CLIENT REVIEWS',
          style: AppType.label(
            size: 11,
            weight: FontWeight.w700,
            tracking: 1.3,
            color: AppColors.secondaryMutedText,
          ),
        ),
        const SizedBox(height: 10),
        reviewsAsync.when(
          loading: () => Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Loading reviews...',
                  style: AppType.body(13, color: AppColors.secondaryMutedText),
                ),
              ],
            ),
          ),
          error: (_, _) => const SizedBox.shrink(),
          data: (summary) => _ReviewsContent(
            summary: summary,
            isAuthenticated: isAuthenticated,
          ),
        ),
      ],
    );
  }
}

/// Opens the Shopee-style star + optional comment + optional photo review sheet.
Future<void> showWriteProductReviewSheet(
  BuildContext context,
  WidgetRef ref, {
  required String productId,
  required String productName,
  String? orderId,
}) async {
  final submitted = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.primaryCanvas,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _WriteReviewSheet(
      productId: productId,
      productName: productName,
      orderId: orderId,
    ),
  );

  if (submitted == true) {
    if (orderId != null && orderId.isNotEmpty) {
      ref.invalidate(
        orderItemReviewProvider((productId: productId, orderId: orderId)),
      );
    }
    ref.invalidate(productReviewsProvider(productId));
    ref.invalidate(productDetailProvider(productId));
  }
}

class _ReviewsContent extends StatelessWidget {
  const _ReviewsContent({
    required this.summary,
    required this.isAuthenticated,
  });

  final ProductReviewsSummaryModel summary;
  final bool isAuthenticated;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: AppColors.hairlineDivider),
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        summary.totalReviews > 0
                            ? summary.averageRating.toStringAsFixed(1)
                            : '0.0',
                        style: AppType.display(
                          28,
                          weight: FontWeight.w700,
                          color: AppColors.deepLuxuryAccent,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '/ 5',
                        style: AppType.body(
                          13,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  _StarRow(
                    rating: summary.averageRating,
                    size: 16,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${summary.totalReviews} ${summary.totalReviews == 1 ? 'review' : 'reviews'}',
                    style: AppType.body(
                      12,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: [
                    for (final star in const [5, 4, 3, 2, 1])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 14,
                              child: Text(
                                '$star',
                                style: AppType.label(
                                  size: 11,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.star_rounded,
                              size: 12,
                              color: AppColors.deepLuxuryAccent,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: summary.totalReviews > 0
                                      ? (summary.ratingBreakdown[star] ?? 0) /
                                          summary.totalReviews
                                      : 0,
                                  minHeight: 6,
                                  backgroundColor: AppColors.hairlineDivider,
                                  color: AppColors.deepLuxuryAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 20,
                              child: Text(
                                '${summary.ratingBreakdown[star] ?? 0}',
                                textAlign: TextAlign.end,
                                style: AppType.label(
                                  size: 11,
                                  color: AppColors.secondaryMutedText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (isAuthenticated && !summary.canReview && !summary.hasReviewed) ...[
          const SizedBox(height: 8),
          Text(
            'Only verified buyers whose order has been delivered can leave a review.',
            style: AppType.body(12, color: AppColors.secondaryMutedText),
          ),
        ],
        const SizedBox(height: 14),
        if (summary.reviews.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryCanvas,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairlineDivider),
            ),
            child: Text(
              'No reviews yet. Be the first verified buyer to share your experience.',
              style: AppType.body(13, color: AppColors.secondaryMutedText),
            ),
          )
        else
          Column(
            children: [
              for (final review in summary.reviews) ...[
                _ReviewCard(review: review),
                const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final ProductReviewModel review;

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${review.createdAt.year}-${review.createdAt.month.toString().padLeft(2, '0')}-${review.createdAt.day.toString().padLeft(2, '0')}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.authorName,
                  style: AppType.body(
                    13,
                    weight: FontWeight.w700,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
              if (review.isVerifiedPurchase)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.sageSurfaceTint,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Verified Purchase',
                    style: AppType.label(
                      size: 10,
                      weight: FontWeight.w600,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _StarRow(rating: review.rating.toDouble(), size: 15),
              const SizedBox(width: 8),
              Text(
                dateStr,
                style: AppType.body(11.5, color: AppColors.secondaryMutedText),
              ),
              if (review.variantLabel != null &&
                  review.variantLabel!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  '• ${review.variantLabel}',
                  style: AppType.body(11.5, color: AppColors.secondaryMutedText),
                ),
              ],
            ],
          ),
          if (review.comment != null && review.comment!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              review.comment!.trim(),
              style: AppType.body(
                13.5,
                color: AppColors.primaryTypographyInk,
                height: 1.5,
              ),
            ),
          ],
          if (review.photoUrls.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final url in review.photoUrls)
                  GestureDetector(
                    onTap: () => _showPhotoPreview(context, url),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        resolveImageUrl(url) ?? url,
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 68,
                          height: 68,
                          color: AppColors.secondarySurface,
                          child: const Icon(
                            Icons.broken_image_outlined,
                            size: 20,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showPhotoPreview(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: AppColors.primaryCanvas,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Image.network(
                resolveImageUrl(url) ?? url,
                fit: BoxFit.contain,
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating, required this.size});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        IconData icon;
        if (rating >= starNumber) {
          icon = Icons.star_rounded;
        } else if (rating >= starNumber - 0.5) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_border_rounded;
        }
        return Icon(
          icon,
          size: size,
          color: AppColors.deepLuxuryAccent,
        );
      }),
    );
  }
}

class _PickedPhoto {
  const _PickedPhoto({
    required this.bytes,
    required this.filename,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String filename;
  final String mimeType;
}

class _WriteReviewSheet extends ConsumerStatefulWidget {
  const _WriteReviewSheet({
    required this.productId,
    required this.productName,
    this.orderId,
  });

  final String productId;
  final String productName;
  final String? orderId;

  @override
  ConsumerState<_WriteReviewSheet> createState() => _WriteReviewSheetState();
}

class _WriteReviewSheetState extends ConsumerState<_WriteReviewSheet> {
  final TextEditingController _commentController = TextEditingController();
  final List<_PickedPhoto> _photos = <_PickedPhoto>[];
  int _rating = 5;
  bool _submitting = false;
  String? _error;

  static const _ratingLabels = <int, String>{
    1: 'Poor',
    2: 'Fair',
    3: 'Good',
    4: 'Very Good',
    5: 'Excellent',
  };

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    if (_photos.length >= 5) return;
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(
      imageQuality: 85,
      maxWidth: 1600,
    );
    if (picked.isEmpty || !mounted) return;

    final remaining = 5 - _photos.length;
    for (final file in picked.take(remaining)) {
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty) continue;
      final lower = file.name.toLowerCase();
      final mime = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';
      _photos.add(
        _PickedPhoto(
          bytes: bytes,
          filename: file.name,
          mimeType: mime,
        ),
      );
    }
    if (mounted) setState(() {});
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final repo = ref.read(catalogRepositoryProvider);
      final uploadedUrls = <String>[];
      for (final photo in _photos) {
        final url = await repo.uploadReviewPhoto(
          bytes: photo.bytes,
          filename: photo.filename,
          mimeType: photo.mimeType,
        );
        if (url.isNotEmpty) {
          uploadedUrls.add(url);
        }
      }

      await repo.createProductReview(
        idOrSlug: widget.productId,
        rating: _rating,
        orderId: widget.orderId,
        comment: _commentController.text.trim(),
        photoUrls: uploadedUrls,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 2),
          content: Text(
            'Thank you! Your review has been published.',
            style: AppType.body(14, color: AppColors.primaryCanvas),
          ),
          backgroundColor: AppColors.deepLuxuryAccent,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Review ${widget.productName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.heading(
                      18,
                      weight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'YOUR RATING',
              style: AppType.label(
                size: 11,
                weight: FontWeight.w700,
                tracking: 1.2,
                color: AppColors.secondaryMutedText,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  IconButton(
                    padding: const EdgeInsets.only(right: 4),
                    constraints: const BoxConstraints(),
                    onPressed: _submitting
                        ? null
                        : () => setState(() => _rating = i),
                    icon: Icon(
                      i <= _rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 32,
                      color: AppColors.deepLuxuryAccent,
                    ),
                  ),
                const SizedBox(width: 8),
                Text(
                  _ratingLabels[_rating] ?? '',
                  style: AppType.body(
                    13.5,
                    weight: FontWeight.w600,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'COMMENT (OPTIONAL)',
              style: AppType.label(
                size: 11,
                weight: FontWeight.w700,
                tracking: 1.2,
                color: AppColors.secondaryMutedText,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentController,
              maxLines: 3,
              maxLength: 1000,
              enabled: !_submitting,
              decoration: InputDecoration(
                hintText: 'Share your thoughts on fit, fabric, or quality...',
                filled: true,
                fillColor: AppColors.secondarySurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  borderSide: const BorderSide(color: AppColors.hairlineDivider),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  borderSide: const BorderSide(color: AppColors.hairlineDivider),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'PHOTOS (OPTIONAL, UP TO 5)',
                    style: AppType.label(
                      size: 11,
                      weight: FontWeight.w700,
                      tracking: 1.2,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ),
                if (_photos.length < 5)
                  TextButton.icon(
                    onPressed: _submitting ? null : _pickPhotos,
                    icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                    label: const Text('Add Photo'),
                  ),
              ],
            ),
            if (_photos.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < _photos.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            _photos[i].bytes,
                            width: 68,
                            height: 68,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: _submitting
                                ? null
                                : () => setState(() => _photos.removeAt(i)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: AppColors.deepLuxuryAccent,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: AppColors.primaryCanvas,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: AppType.body(12.5, color: AppColors.danger),
              ),
            ],
            const SizedBox(height: 18),
            PrimaryButton(
              label: _submitting ? 'Submitting...' : 'Submit Review',
              isLoading: _submitting,
              onPressed: _submitting ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
