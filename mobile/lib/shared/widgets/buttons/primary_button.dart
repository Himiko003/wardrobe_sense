import 'package:flutter/material.dart';

import '../../../design/design.dart';

/// Primary call-to-action. Thin wrapper over [AppButton] (bone pill).
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.icon,
    this.showArrow = true,
    this.useMonoArrow = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData? icon;
  final bool showArrow;
  final bool useMonoArrow;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      icon: icon,
      showArrow: showArrow,
      useMonoArrow: useMonoArrow,
    );
  }
}
