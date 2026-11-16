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

    return Pressable(
      onTap: () => LanguageSelectionSheet.show(context),
      scale: 0.94,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 10,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: AppColors.raised.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.hairlineStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(lang.flagEmoji, style: const TextStyle(fontSize: 13)),
            const SizedBox(width: 5),
            Text(
              lang.code.toUpperCase(),
              style: AppType.label(
                size: 10.5,
                weight: FontWeight.w700,
                color: AppColors.bone,
                tracking: 1.0,
              ),
            ),
            const SizedBox(width: 3),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 14,
              color: AppColors.muted,
            ),
          ],
        ),
      ),
    );
  }
}

