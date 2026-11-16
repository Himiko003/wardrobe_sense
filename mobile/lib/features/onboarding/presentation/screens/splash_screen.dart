import 'package:flutter/material.dart';

import '../../../../core/localization/widgets/language_selector_button.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      body: Stack(
        children: [
          const Positioned.fill(child: GrainOverlay()),
          SafeArea(
            child: Stack(
              children: [
                const Positioned(
                  top: 12,
                  right: 20,
                  child: LanguageSelectorButton(),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.pureWhite,
                            border: Border.all(
                              color: AppColors.hairlineStrong,
                              width: 1.0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.charcoal.withValues(alpha: 0.04),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.mutedTaupe.withValues(alpha: 0.4),
                                  width: 0.8,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'WS',
                                  style: AppType.display(
                                    26,
                                    italic: true,
                                    color: AppColors.charcoal,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        Text(
                          l10n?.appTitle ?? 'WARDROBE SENSE',
                          style: AppType.label(
                            size: 11.5,
                            weight: FontWeight.w800,
                            tracking: 3.5,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n?.appTaglineBreak ??
                              'Know Your Wardrobe.\nDress Smarter. Shop Better.',
                          textAlign: TextAlign.center,
                          style: AppType.display(
                            26,
                            color: AppColors.charcoal,
                          ),
                        ),
                        const Spacer(),
                        const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.8,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.oliveGrey,
                            ),
                          ),
                        ),
                        const SizedBox(height: 48),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
