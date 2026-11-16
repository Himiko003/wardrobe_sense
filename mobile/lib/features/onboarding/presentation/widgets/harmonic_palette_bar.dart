import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Interactive Dynamic Harmonic Palette ribbon that generates a fluid gradient
/// based on the user's selected wardrobe colors in real-time.
class HarmonicPaletteBar extends StatelessWidget {
  const HarmonicPaletteBar({
    super.key,
    required this.selectedColors,
    required this.selectedColorNames,
  });

  final List<Color> selectedColors;
  final List<String> selectedColorNames;

  String _calculateHarmonyVibe() {
    if (selectedColors.isEmpty) return 'AWAITING SELECTION';
    if (selectedColors.length <= 2) return 'MINIMAL DUALITY';

    var warmCount = 0;
    var coolCount = 0;
    var neutralCount = 0;

    for (final c in selectedColors) {
      final r = (c.r * 255).round();
      final g = (c.g * 255).round();
      final b = (c.b * 255).round();

      if ((r - b).abs() < 25 && (r - g).abs() < 25) {
        neutralCount++;
      } else if (r > b) {
        warmCount++;
      } else {
        coolCount++;
      }
    }

    if (neutralCount >= selectedColors.length - 1) {
      return 'MONOCHROMATIC & NOIR BALANCE';
    } else if (warmCount > coolCount) {
      return 'WARM EARTHEN SPECTRUM';
    } else if (coolCount > warmCount) {
      return 'COOL ARCHIVAL DEPTH';
    } else {
      return 'HIGH CHROMA EQUILIBRIUM';
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = selectedColors.length >= 2
        ? selectedColors
        : [
            AppColors.raised,
            AppColors.surface,
          ];

    final harmonyVibe = _calculateHarmonyVibe();

    return GlassSurface(
      radius: 20,
      borderColor: AppColors.hairlineStrong,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.acid,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'SPECTRUM HARMONY',
                    style: AppType.label(
                      size: 9.5,
                      weight: FontWeight.w700,
                      color: AppColors.boneDim,
                      tracking: 1.8,
                    ),
                  ),
                ],
              ),
              Text(
                '${selectedColors.length} SELECTED',
                style: AppType.label(
                  size: 9.5,
                  weight: FontWeight.w700,
                  color: AppColors.acid,
                  tracking: 1.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Fluid Gradient Ribbon
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: AppMotion.expoOut,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              border: Border.all(
                color: AppColors.bone.withValues(alpha: 0.15),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: (selectedColors.isNotEmpty ? selectedColors.first : AppColors.acid)
                      .withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  harmonyVibe,
                  style: AppType.label(
                    size: 9,
                    weight: FontWeight.w600,
                    color: AppColors.muted,
                    tracking: 1.2,
                  ),
                ),
              ),
              Text(
                'RESONANCE: 98%',
                style: AppType.label(
                  size: 9,
                  weight: FontWeight.w700,
                  color: AppColors.acid,
                  tracking: 1.0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

