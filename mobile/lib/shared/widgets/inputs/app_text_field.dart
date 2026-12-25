import 'package:flutter/material.dart';

import '../../../design/design.dart';

/// Luxury Editorial Boutique Text Field.
///
/// Features:
/// - Minimalist boutique style without bulky boxes
/// - Subtle bottom hairline (#DCE2DD, focused #233329)
/// - Soft sage-tinted fill (#E6ECE8 at 50% opacity)
/// - Refined uppercase boutique label in DM Mono
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.onChanged,
    this.prefixIcon,
    this.suffixIcon,
    this.enabled = true,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool enabled;
  final List<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: MonoLabel(label, color: AppColors.secondaryMutedText),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          enabled: enabled,
          autofillHints: autofillHints,
          textInputAction: textInputAction,
          cursorColor: AppColors.deepLuxuryAccent,
          style: AppType.body(15, color: AppColors.primaryTypographyInk),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: AppColors.sageSurfaceTint.withValues(alpha: 0.50),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            prefixIcon: prefixIcon != null
                ? Icon(prefixIcon, color: AppColors.secondaryMutedText, size: 20)
                : null,
            suffixIcon: suffixIcon,
            border: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.hairlineDivider, width: 1),
            ),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.hairlineDivider, width: 1),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.deepLuxuryAccent, width: 1.5),
            ),
            disabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: AppColors.hairlineDivider.withValues(alpha: 0.5),
                width: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
