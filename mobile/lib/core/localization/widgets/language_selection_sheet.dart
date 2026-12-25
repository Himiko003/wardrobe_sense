import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../app_language.dart';
import '../locale_controller.dart';

/// Editorial Noir Atelier modal bottom sheet for selecting and switching languages.
class LanguageSelectionSheet extends ConsumerWidget {
  const LanguageSelectionSheet({
    super.key,
    this.isFirstLaunch = false,
  });

  final bool isFirstLaunch;

  static Future<void> show(
    BuildContext context, {
    bool isFirstLaunch = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguageSelectionSheet(
        isFirstLaunch: isFirstLaunch,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeControllerProvider);

    return Center(
      heightFactor: 1.0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.md)),
            border: Border(
              top: BorderSide(color: AppColors.hairlineStrong, width: 1.2),
              left: BorderSide(color: AppColors.hairlineStrong, width: 1.2),
              right: BorderSide(color: AppColors.hairlineStrong, width: 1.2),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).padding.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.faint,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.sageSurfaceTint,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      border: Border.all(
                        color: AppColors.hairlineDivider,
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.language_outlined,
                        size: 18,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'LOCALIZATION // LANG',
                        style: AppType.label(
                          size: 9.5,
                          weight: FontWeight.w700,
                          color: AppColors.acid,
                          tracking: 2.0,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Choose Language',
                        style: AppType.display(
                          20,
                          color: AppColors.bone,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GlassIconButton(
                icon: Icons.close_rounded,
                size: 34,
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 8),

          Text(
            'Select your preferred language for the Wardrobe Sense fashion assistant.',
            style: AppType.body(
              13,
              color: AppColors.muted,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),

          // List of Supported Languages
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: AppLanguage.supportedLanguages.map((lang) {
                  final isSelected =
                      lang.code == currentLocale.languageCode.toLowerCase();

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Pressable(
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        await ref
                            .read(localeControllerProvider.notifier)
                            .setLocale(lang.locale);

                        if (context.mounted) {
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Language updated to ${lang.nativeName}',
                              ),
                              duration: const Duration(milliseconds: 1400),
                              backgroundColor: AppColors.raised,
                            ),
                          );
                        }
                      },
                      scale: 0.98,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.raised
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.acid
                                : AppColors.hairline,
                            width: isSelected ? 1.5 : 1.0,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppColors.acid
                                        .withValues(alpha: 0.1),
                                    blurRadius: 12,
                                    spreadRadius: -2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.paperRaised,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.charcoal
                                      : AppColors.hairlineStrong,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  lang.flagEmoji,
                                  style: const TextStyle(fontSize: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        lang.nativeName,
                                        style: AppType.body(
                                          15,
                                          weight: FontWeight.w700,
                                          color: isSelected
                                              ? AppColors.bone
                                              : AppColors.boneDim,
                                        ),
                                      ),
                                      if (lang.name != lang.nativeName) ...[
                                        const SizedBox(width: 6),
                                        Text(
                                          '(${lang.name})',
                                          style: AppType.body(
                                            12.5,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    lang.sublabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppType.body(
                                      11.5,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? AppColors.acid
                                    : Colors.transparent,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.acid
                                      : AppColors.faint,
                                  width: 1.5,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(
                                      Icons.check,
                                      size: 13,
                                      color: AppColors.pureWhite,
                                    )
                                  : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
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

