import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../design/design.dart';
import '../../../ai/presentation/providers/ai_providers.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../cart/presentation/providers/cart_providers.dart';
import '../../../shop/data/models/product_model.dart';
import '../../../shop/data/models/product_variant_model.dart';
import '../../../shop/presentation/providers/shop_providers.dart';
import '../../../wardrobe/data/models/wardrobe_enums.dart';
import '../../../wardrobe/data/models/wardrobe_item_model.dart';
import '../../../wardrobe/presentation/providers/wardrobe_list_controller.dart';

class StylistChatScreen extends ConsumerStatefulWidget {
  const StylistChatScreen({super.key});

  @override
  ConsumerState<StylistChatScreen> createState() => _StylistChatScreenState();
}

class _StylistChatScreenState extends ConsumerState<StylistChatScreen> {
  final _textController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  final Set<String> _addingProductIds = <String>{};

  static const _quickPrompts = [
    'What should I wear today for a casual look?',
    'How do I style my black pants?',
    'What gaps exist in my capsule wardrobe?',
    'Suggest a smart-casual dinner outfit',
    'Which items have I not worn recently?',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage([String? customText]) {
    final notifier = ref.read(stylistChatNotifierProvider.notifier);
    if (ref.read(stylistChatNotifierProvider).isLoading) return;

    final text = customText ?? _textController.text;
    if (text.trim().isEmpty) return;

    if (customText == null) {
      _textController.clear();
    }

    notifier.sendMessage(text);
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    final chatState = ref.watch(stylistChatNotifierProvider);

    // Auto-scroll on new message
    ref.listen(stylistChatNotifierProvider, (_, next) {
      _scrollToBottom();
    });

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: AppColors.warmIvory,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 64,
        leading: EditorialBackButton(
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/stylist');
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'AI PERSONAL STYLIST',
              style: AppType.label(
                size: 9.5,
                tracking: 1.4,
                weight: FontWeight.w700,
                color: AppColors.secondaryMutedText,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.aiStylistConsultation,
              style: AppType.heading(
                22,
                weight: FontWeight.w600,
                color: AppColors.deepLuxuryAccent,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: AppColors.deepOlive),
            tooltip: 'New Consultation',
            onPressed: () {
              ref.read(stylistChatNotifierProvider.notifier).clearConversation();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              children: [
                // Messages List
                Expanded(
                  child: ClipRect(
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      itemCount: chatState.messages.length + (chatState.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == chatState.messages.length && chatState.isLoading) {
                          return _buildTypingIndicator();
                        }

                        final message = chatState.messages[index];
                        return _buildMessageBubble(context, message);
                      },
                    ),
                  ),
                ),

                // Footer Dock (error notice + quick prompts + input bar)
                DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppColors.warmIvory,
                    border: Border(
                      top: BorderSide(color: AppColors.hairline, width: 0.75),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Error Notice if any
                      if (chatState.error != null)
                        Container(
                          margin: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: AppColors.dangerTint,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.info_outline, size: 16, color: AppColors.danger),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  chatState.error!,
                                  style: AppType.body(12, color: AppColors.softBlack),
                                ),
                              ),
                              if (chatState.lastFailedMessage != null)
                                AppButton(
                                  label: 'Retry',
                                  variant: AppButtonVariant.ghost,
                                  expand: false,
                                  height: 44,
                                  onPressed: chatState.isLoading
                                      ? null
                                      : () => ref
                                          .read(stylistChatNotifierProvider.notifier)
                                          .retryLastMessage(),
                                ),
                            ],
                          ),
                        ),

                      // Quick Starter Chips
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: _buildQuickPrompts(chatState.isLoading),
                      ),

                      // Input Bar
                      _buildInputBar(chatState.isLoading),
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

  Widget _buildMessageBubble(
    BuildContext context,
    ChatMessage message,
  ) {
    final isUser = message.isUser;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              margin: const EdgeInsets.only(top: 2, right: 10),
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.deepLuxuryAccent,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Center(
                child: Text(
                  'WS',
                  style: AppType.heading(
                    13,
                    weight: FontWeight.w700,
                    color: AppColors.primaryCanvas,
                  ),
                ),
              ),
            ),
          ],
          Flexible(
            child: isUser
                ? Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.deepLuxuryAccent,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      message.text,
                      style: AppType.body(
                        14,
                        color: AppColors.primaryCanvas,
                        weight: FontWeight.w500,
                        height: 1.45,
                      ),
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.warmStone,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: AppColors.lightSage,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'ATELIER CONSULTANT',
                              style: AppType.label(
                                size: 9.5,
                                tracking: 1.2,
                                weight: FontWeight.w700,
                                color: AppColors.mutedSageGray,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        _buildFormattedMessageText(message.text),

                        // Rich Editorial Wardrobe & Shop Recommendation Cards
                        _buildStylistRichSections(context, message),
                      ],
                    ),
                  ),
          ),
          if (isUser) const SizedBox(width: 4),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            margin: const EdgeInsets.only(right: 10),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.deepLuxuryAccent,
              borderRadius: BorderRadius.circular(AppRadius.xs),
            ),
            child: Center(
              child: Text(
                'WS',
                style: AppType.heading(
                  13,
                  weight: FontWeight.w700,
                  color: AppColors.primaryCanvas,
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.warmStone,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.hairline),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.deepOlive,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Consulting wardrobe intelligence...',
                  style: AppType.body(
                    13,
                    color: AppColors.mutedSageGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStylistRichSections(BuildContext context, ChatMessage message) {
    final userId = ref.watch(authControllerProvider).userId;
    final hasSuggestions = message.suggestedItemIds.isNotEmpty;
    final hasGaps = message.referencedGaps.isNotEmpty;

    if (!hasSuggestions && !hasGaps) {
      return const SizedBox.shrink();
    }

    final matchedItems = (userId == null || !hasSuggestions)
        ? const <WardrobeItemModel>[]
        : (ref
                    .watch(wardrobeListControllerProvider(userId))
                    .asData
                    ?.value
                    .items ??
                const <WardrobeItemModel>[])
            .where((item) =>
                item.status == WardrobeItemStatus.active &&
                message.suggestedItemIds.contains(item.id))
            .toList(growable: false);

    final shopRecommendations = !hasGaps
        ? const <ProductModel>[]
        : _pickShopProductsForGaps(
            allRecommended:
                ref.watch(recommendedProductsProvider).asData?.value ??
                    const <ProductModel>[],
            gaps: message.referencedGaps,
            limit: 2,
          );

    final estimatedShopTotal = shopRecommendations.fold<double>(
      0,
      (sum, p) => sum + p.numericPrice,
    );

    final hasOwned = matchedItems.isNotEmpty;
    final hasShop = shopRecommendations.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasOwned || hasShop) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildMetaPill(
                hasOwned && hasShop
                    ? 'OWNED + SHOP'
                    : (hasOwned ? 'IN YOUR WARDROBE' : 'SHOP PICKS'),
                highlighted: hasOwned && hasShop,
              ),
              if (hasOwned)
                _buildMetaPill(
                  '${matchedItems.length} OWNED',
                ),
              if (hasShop)
                _buildMetaPill(
                  '${shopRecommendations.length} TO COMPLETE',
                ),
            ],
          ),
        ],

        // ALREADY IN YOUR WARDROBE (photo cards)
        if (hasOwned) ...[
          const SizedBox(height: 14),
          Text(
            'ALREADY IN YOUR WARDROBE (${matchedItems.length})',
            style: AppType.label(
              size: 9.5,
              weight: FontWeight.w700,
              tracking: 1.2,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 8),
          ...matchedItems.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildOwnedItemCard(context, item),
              )),
        ],

        // COMPLETE THE LOOK (real Shop products)
        if (hasShop) ...[
          const SizedBox(height: 12),
          Text(
            'COMPLETE THE LOOK (${shopRecommendations.length})',
            style: AppType.label(
              size: 9.5,
              weight: FontWeight.w700,
              tracking: 1.2,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 8),
          ...shopRecommendations.map((product) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildShopProductCard(
                  context,
                  product,
                  message.referencedGaps,
                ),
              )),
        ],

        // WHY THIS WORKS / Wardrobe gap insights
        if (hasGaps) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.sageSurfaceTint,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WARDROBE INSIGHTS',
                  style: AppType.label(
                    size: 9.5,
                    weight: FontWeight.w700,
                    tracking: 1.2,
                    color: AppColors.deepOlive,
                  ),
                ),
                const SizedBox(height: 6),
                ...message.referencedGaps.map(
                  (gap) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '•  ',
                          style: AppType.body(
                            12,
                            weight: FontWeight.w700,
                            color: AppColors.deepOlive,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            gap,
                            softWrap: true,
                            style: AppType.body(
                              12,
                              color: AppColors.botanicalCharcoal,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        // ESTIMATED ADDITIONAL COST
        if (hasShop) ...[
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.warmIvory,
              borderRadius: BorderRadius.circular(AppRadius.xs),
              border: Border.all(color: AppColors.hairline),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'ESTIMATED ADDITIONAL COST',
                    style: AppType.label(
                      size: 9.5,
                      weight: FontWeight.w700,
                      tracking: 1.1,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatIdr(estimatedShopTotal),
                  style: AppType.monoStyle(
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: AppColors.deepLuxuryAccent,
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  List<ProductModel> _pickShopProductsForGaps({
    required List<ProductModel> allRecommended,
    required List<String> gaps,
    required int limit,
  }) {
    if (allRecommended.isEmpty) return const <ProductModel>[];
    final joinedGaps = gaps.join(' ').toLowerCase();
    final keywords = <String, List<String>>{
      'TOPS': ['top', 'shirt', 'blouse', 'tee'],
      'BOTTOMS': ['bottom', 'pant', 'trouser', 'jean', 'chino', 'jogger'],
      'OUTERWEAR': ['outerwear', 'jacket', 'blazer', 'coat'],
      'FOOTWEAR': ['footwear', 'shoe', 'boot', 'sneaker', 'loafer'],
      'ACCESSORIES': ['accessor', 'watch', 'belt', 'bag', 'cap'],
    };

    final targetCategories = <String>{};
    for (final entry in keywords.entries) {
      if (entry.value.any(joinedGaps.contains)) {
        targetCategories.add(entry.key);
      }
    }

    final prioritized = <ProductModel>[];
    final others = <ProductModel>[];
    for (final p in allRecommended) {
      if (targetCategories.contains(p.wardrobeCategory.toUpperCase())) {
        prioritized.add(p);
      } else {
        others.add(p);
      }
    }

    final picked = <ProductModel>[];
    final usedCategories = <String>{};
    for (final p in [...prioritized, ...others]) {
      final cat = p.wardrobeCategory.toUpperCase();
      if (picked.length < limit && !usedCategories.contains(cat)) {
        picked.add(p);
        usedCategories.add(cat);
      }
    }
    if (picked.length < limit) {
      for (final p in [...prioritized, ...others]) {
        if (picked.length >= limit) break;
        if (!picked.any((e) => e.id == p.id)) {
          picked.add(p);
        }
      }
    }
    return picked;
  }

  Widget _buildMetaPill(String label, {bool highlighted = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.sageSurfaceTint : AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(
          color: highlighted
              ? AppColors.deepLuxuryAccent.withValues(alpha: 0.25)
              : AppColors.hairline,
        ),
      ),
      child: Text(
        label,
        style: AppType.label(
          size: 9,
          weight: FontWeight.w700,
          tracking: 0.9,
          color: highlighted ? AppColors.deepLuxuryAccent : AppColors.secondaryMutedText,
        ),
      ),
    );
  }

  Widget _buildOwnedItemCard(BuildContext context, WardrobeItemModel item) {
    final firstImage = item.images.isNotEmpty
        ? (item.images.where((img) => img.isPrimary).firstOrNull ??
            item.images.first)
        : null;
    final rawUrl = firstImage?.url ?? firstImage?.objectKey;
    final categoryLabel = _formatEnumLabel(item.category.name);

    return Material(
      color: AppColors.warmIvory,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xs),
        side: const BorderSide(color: AppColors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/wardrobe/${item.id}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                child: SizedBox(
                  width: 60,
                  height: 74,
                  child: AppNetworkImage(
                    rawUrl: rawUrl,
                    fit: BoxFit.cover,
                    placeholder: const ColoredBox(
                      color: AppColors.sageSurfaceTint,
                      child: Center(
                        child: Icon(
                          Icons.checkroom_outlined,
                          size: 22,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMetaPill('IN YOUR WARDROBE', highlighted: true),
                    const SizedBox(height: 6),
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        13.5,
                        weight: FontWeight.w700,
                        color: AppColors.primaryTypographyInk,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$categoryLabel • ${item.primaryColor}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppType.body(
                        12,
                        color: AppColors.secondaryMutedText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'View Wardrobe Item →',
                      style: AppType.body(
                        11.5,
                        weight: FontWeight.w600,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShopProductCard(
    BuildContext context,
    ProductModel product,
    List<String> gaps,
  ) {
    final routeKey = product.slug.trim().isNotEmpty ? product.slug : product.id;
    final brandName = product.brand?.name ?? 'Wardrobe Sense';
    final categoryLabel = _formatEnumLabel(product.wardrobeCategory);
    final compareAt = product.formattedCompareAtPrice;
    final reason = (product.gapRecommendation?.trim().isNotEmpty ?? false)
        ? product.gapRecommendation!.trim()
        : (product.compatibilityExplanation?.trim().isNotEmpty ?? false)
            ? product.compatibilityExplanation!.trim()
            : 'Complements your current wardrobe rotation (${categoryLabel.toLowerCase()}).';
    final isAdding = _addingProductIds.contains(product.id);
    final defaultVariant =
        product.variants.where((v) => v.isPurchasable).firstOrNull;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: SizedBox(
              width: 70,
              height: 88,
              child: AppNetworkImage(
                rawUrl: product.primaryImageUrl,
                fit: BoxFit.cover,
                placeholder: const ColoredBox(
                  color: AppColors.sageSurfaceTint,
                  child: Center(
                    child: Icon(
                      Icons.shopping_bag_outlined,
                      size: 22,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildMetaPill('FROM WARDROBE SENSE SHOP'),
                const SizedBox(height: 6),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(
                    14,
                    weight: FontWeight.w700,
                    color: AppColors.primaryTypographyInk,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$brandName • ${product.primaryColor} • $categoryLabel',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(
                    11.5,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      product.formattedPrice,
                      style: AppType.monoStyle(
                        size: 13.5,
                        weight: FontWeight.w700,
                        color: AppColors.primaryTypographyInk,
                        letterSpacing: 0.4,
                      ),
                    ),
                    if (compareAt != null)
                      Text(
                        compareAt,
                        style: AppType.monoStyle(
                          size: 11.5,
                          color: AppColors.secondaryMutedText,
                          letterSpacing: 0.3,
                        ).copyWith(
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  reason,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.body(
                    11.5,
                    color: AppColors.secondaryMutedText,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'View Product',
                  variant: AppButtonVariant.outline,
                  height: 36,
                  expand: false,
                  onPressed: () => context.push('/shop/product/$routeKey'),
                ),
                const SizedBox(height: 6),
                AppButton(
                  label: isAdding
                      ? 'Adding...'
                      : (defaultVariant != null ? 'Add to Bag' : 'Select Size'),
                  icon: Icons.shopping_bag_outlined,
                  height: 38,
                  expand: false,
                  isLoading: isAdding,
                  onPressed: isAdding
                      ? null
                      : () async {
                          if (defaultVariant == null) {
                            context.push('/shop/product/$routeKey');
                            return;
                          }
                          await _addProductToBag(context, product, defaultVariant);
                        },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addProductToBag(
    BuildContext context,
    ProductModel product,
    ProductVariantModel variant,
  ) async {
    setState(() => _addingProductIds.add(product.id));
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(cartNotifierProvider.notifier).addItem(
            productId: product.id,
            variantId: variant.id,
          );
      if (!mounted) return;
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 3),
          content: Text('Added "${product.name}" (Size ${variant.size}) to bag.'),
          action: SnackBarAction(
            label: 'VIEW BAG',
            onPressed: () {
              messenger.removeCurrentSnackBar();
              if (mounted) context.push('/cart');
            },
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      messenger.removeCurrentSnackBar();
      messenger.showSnackBar(
        const SnackBar(
          persist: false,
          duration: Duration(seconds: 3),
          content: Text('Unable to add item to bag right now.'),
          backgroundColor: AppColors.danger,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _addingProductIds.remove(product.id));
      }
    }
  }

  String _formatEnumLabel(String raw) {
    return raw
        .replaceAll('_', ' ')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => '${s[0].toUpperCase()}${s.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _formatIdr(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  Widget _buildFormattedMessageText(String raw) {
    final baseStyle = AppType.body(
      14,
      color: AppColors.botanicalCharcoal,
      height: 1.5,
    );
    final boldStyle = baseStyle.copyWith(fontWeight: FontWeight.w700);
    final italicStyle = baseStyle.copyWith(fontStyle: FontStyle.italic);

    final normalized = raw.replaceAllMapped(
      RegExp(r'^[ \t]*[\*\-]\s+', multiLine: true),
      (_) => '• ',
    );

    final spans = <TextSpan>[];
    final tokenPattern = RegExp(r'\*\*(.+?)\*\*|\*([^\*\n]+?)\*');
    var cursor = 0;
    for (final match in tokenPattern.allMatches(normalized)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: normalized.substring(cursor, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(text: match.group(1), style: boldStyle));
      } else {
        spans.add(TextSpan(text: match.group(2), style: italicStyle));
      }
      cursor = match.end;
    }
    if (cursor < normalized.length) {
      spans.add(TextSpan(text: normalized.substring(cursor)));
    }

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: spans,
      ),
    );
  }

  Widget _buildQuickPrompts(bool isLoading) {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _quickPrompts.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final prompt = _quickPrompts[index];
          return AppChip(
            label: prompt,
            selected: false,
            onTap: isLoading ? null : () => _sendMessage(prompt),
          );
        },
      ),
    );
  }

  Widget _buildInputBar(bool isLoading) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        MediaQuery.paddingOf(context).bottom + 12,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.warmStone,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.hairline),
        ),
        padding: const EdgeInsets.fromLTRB(18, 4, 6, 4),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _textController,
                focusNode: _focusNode,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.send,
                style: AppType.body(
                  14,
                  color: AppColors.botanicalCharcoal,
                ),
                onSubmitted: (_) => _sendMessage(),
                decoration: InputDecoration(
                  hintText: context.l10n.chatInputHint,
                  hintStyle: AppType.body(
                    14,
                    color: AppColors.mutedSageGray,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: 'Send message',
              child: Pressable(
                onTap: isLoading ? null : () => _sendMessage(),
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isLoading ? AppColors.sageSurfaceTint : AppColors.deepLuxuryAccent,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.arrow_upward,
                      size: 18,
                      color: isLoading ? AppColors.secondaryMutedText : AppColors.primaryCanvas,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
