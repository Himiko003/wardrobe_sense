import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Segmented editorial progress bar for the onboarding journey.
/// Displays animated step capsules and phase label.
class OnboardingStepperBar extends StatelessWidget {
  const OnboardingStepperBar({
    super.key,
    required this.currentStep,
    this.totalSteps = 5,
    required this.stepLabels,
  });

  final int currentStep;
  final int totalSteps;
  final List<String> stepLabels;

  @override
  Widget build(BuildContext context) {
    final label = currentStep < stepLabels.length
        ? stepLabels[currentStep]
        : 'SETUP';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(totalSteps, (index) {
              final isPassed = index < currentStep;
              final isCurrent = index == currentStep;

              return Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: index < totalSteps - 1 ? 6.0 : 0.0,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: AppMotion.expoOut,
                    height: isCurrent ? 4 : 3,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.deepLuxuryAccent
                          : isPassed
                              ? AppColors.sageInk
                              : AppColors.hairlineDivider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'PHASE 0${currentStep + 1} / 0$totalSteps',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppType.label(
                    size: 10,
                    weight: FontWeight.w700,
                    color: AppColors.secondaryMutedText,
                    tracking: 1.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.sageSurfaceTint,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(color: AppColors.hairlineDivider),
                  ),
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
                      tracking: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

