import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../design/design.dart';
import '../../data/models/payment_model.dart';

class PaymentChannelSelector extends StatelessWidget {
  const PaymentChannelSelector({
    super.key,
    required this.selected,
    required this.onSelected,
    this.compact = false,
  });

  final PaymentChannelGroup selected;
  final ValueChanged<PaymentChannelGroup> onSelected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: PaymentChannelGroup.values.map((channel) {
            final isSelected = channel == selected;
            return InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(channel);
              },
              borderRadius: BorderRadius.circular(AppRadius.xs),
              child: Container(
                constraints: BoxConstraints(minHeight: compact ? 36 : 42),
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 9 : 11,
                  vertical: compact ? 7 : 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.deepLuxuryAccent
                      : AppColors.primaryCanvas,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.deepLuxuryAccent
                        : AppColors.controlBorder,
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected) ...[
                      const Icon(
                        Icons.check_rounded,
                        size: 12,
                        color: AppColors.primaryCanvas,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        channel.label.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppType.label(size: compact ? 9.0 : 9.5, color: isSelected
                              ? AppColors.primaryCanvas
                              : AppColors.primaryTypographyInk, weight: FontWeight.w700, tracking: 0.4),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(growable: false),
        ),
        const SizedBox(height: 8),
        Text(
          selected.subtitle,
          style: AppType.body(11.5, color: AppColors.secondaryMutedText, height: 1.35),
        ),
      ],
    );
  }
}
