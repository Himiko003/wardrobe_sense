import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../app_language.dart';
import '../locale_controller.dart';
import 'language_selection_sheet.dart';

/// Compact interactive language selector pill button for AppBars and headers.
class LanguageSelectorButton extends ConsumerWidget {
  const LanguageSelectorButton({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final lang = AppLanguage.fromLocale(locale);

    return Semantics(
      button: true,
      label: 'Change language (${lang.name})',
      child: Pressable(
        onTap: () => LanguageSelectionSheet.show(context),
        scale: 0.96,
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 8 : 10,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.secondarySurface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
            border: Border.all(color: AppColors.hairlineDivider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.language_outlined,
                size: 14,
                color: AppColors.deepLuxuryAccent,
              ),
              const SizedBox(width: 5),
              Text(
                lang.code.toUpperCase(),
                style: AppType.label(
                  size: 10.5,
                  weight: FontWeight.w700,
                  color: AppColors.primaryTypographyInk,
                  tracking: 1.0,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 14,
                color: AppColors.secondaryMutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

