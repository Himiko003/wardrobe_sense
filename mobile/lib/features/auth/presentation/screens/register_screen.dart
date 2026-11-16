import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../providers/auth_providers.dart';

/// Wardrobe Sense — Light Sage Green Luxury Editorial Register Screen.
///
/// Features:
/// - Minimalist fashion magazine cover / editorial spread.
/// - Value proposition header: "Your wardrobe, your identity, your personal style."
///   with "identity" rendered in italic Serif (Cormorant Garamond).
/// - Fashion photography framed in tall editorial arch with soft sage background block (#E6ECE8).
/// - Keyboard-safe single child scroll view avoiding RenderFlex overflow.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  static const String editorialHeroImageUrl =
      'https://images.unsplash.com/photo-1490481651871-ab68de25d43d?auto=format&fit=crop&w=1200&q=85';

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    await ref.read(authControllerProvider.notifier).register(
          email: email,
          password: password,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;

    ref.listen(authControllerProvider, (previous, next) {
      if (next is AuthStateError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.message),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas, // #FBF9F5
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          if (isWide) {
            return Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _buildEditorialHero(isWide: true),
                ),
                Expanded(
                  flex: 5,
                  child: Container(
                    color: AppColors.primaryCanvas,
                    height: constraints.maxHeight,
                    child: SafeArea(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 36,
                              vertical: 36,
                            ),
                            child: _buildRegistrationForm(
                              authState: authState,
                              isLoading: isLoading,
                              isWide: true,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          // Mobile Viewport: Editorial Spread
          final heroHeight = math.max(
            300.0,
            constraints.maxHeight * 0.44,
          );

          return Stack(
            children: [
              const Positioned.fill(child: GrainOverlay()),
              SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: heroHeight,
                      child: _buildEditorialHero(isWide: false),
                    ),
                    Container(
                      color: AppColors.primaryCanvas,
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                      child: _buildRegistrationForm(
                        authState: authState,
                        isLoading: isLoading,
                        isWide: false,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Upper Editorial Hero Section: Fashion photography framed in tall editorial arch
  /// with soft sage background block (#E6ECE8) and the value proposition header.
  Widget _buildEditorialHero({required bool isWide}) {
    return Container(
      color: AppColors.sageSurfaceTint, // #E6ECE8 Soft Sage block
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background bottom divider
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 1,
              color: AppColors.hairlineDivider,
            ),
          ),

          SafeArea(
            bottom: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 36.0 : 20.0,
                vertical: isWide ? 32.0 : 16.0,
              ),
              child: Column(
                children: [
                  // Top Back & Brand Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.hairlineDivider,
                            width: 0.8,
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.deepLuxuryAccent,
                            size: 18,
                          ),
                          tooltip: context.l10n.backButton,
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/auth/login');
                            }
                          },
                        ),
                      ),
                      Text(
                        'ATELIER REGISTRATION',
                        style: GoogleFonts.dmMono(
                          fontSize: 9.5,
                          letterSpacing: 2.0,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryMutedText,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // Value Proposition & Framed Photography
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Typography & Value Proposition Header
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Asymmetrical Value Proposition Header with italic Serif "identity"
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: 'Your wardrobe,\nyour '),
                                  TextSpan(
                                    text: 'identity',
                                    style: GoogleFonts.cormorantGaramond(
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepLuxuryAccent,
                                    ),
                                  ),
                                  const TextSpan(text: ',\nyour personal style.'),
                                ],
                              ),
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: isWide ? 38 : 27,
                                fontWeight: FontWeight.w600,
                                height: 1.08,
                                letterSpacing: -0.5,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Claim your archive and start an intentional style journey.',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: isWide ? 13 : 11,
                                color: AppColors.secondaryMutedText,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Right: Fashion photography in tall editorial arch
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            height: isWide ? 320 : 190,
                            width: isWide ? 200 : 130,
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(999),
                                bottom: Radius.circular(4),
                              ),
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepLuxuryAccent.withValues(alpha: 0.06),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              RegisterScreen.editorialHeroImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: AppColors.secondarySurface,
                                child: const Center(
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.secondaryMutedText,
                                    size: 24,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Lower Registration Section on Warm Ivory
  Widget _buildRegistrationForm({
    required AuthState authState,
    required bool isLoading,
    required bool isWide,
  }) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'NEW CURATOR PASS',
            style: GoogleFonts.dmMono(
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 8),

          Text(
            context.l10n.signUp,
            style: GoogleFonts.cormorantGaramond(
              fontSize: isWide ? 36 : 30,
              fontWeight: FontWeight.w600,
              letterSpacing: -0.4,
              height: 1.08,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 6),

          Text(
            context.l10n.registerSubtitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.secondaryMutedText,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 22),

          if (authState case AuthStateError(:final message)) ...[
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppColors.danger.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 16,
                    color: AppColors.danger,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      message,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: AppColors.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Oatmeal Card Container (#F2EFE9)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: AppColors.hairlineDivider,
                width: 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: context.l10n.emailLabel,
                  hint: 'curator@wardrobesense.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  prefixIcon: Icons.email_outlined,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return context.l10n.emailRequired;
                    }
                    final emailRegex =
                        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value.trim())) {
                      return context.l10n.validEmailRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                AppTextField(
                  label: context.l10n.passwordLabel,
                  hint: '••••••••',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.secondaryMutedText,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.passwordRequired;
                    }
                    if (value.length < 8) {
                      return context.l10n.passwordLengthRequired;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                AppTextField(
                  label: context.l10n.confirmPasswordLabel,
                  hint: '••••••••',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  textInputAction: TextInputAction.done,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.secondaryMutedText,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword = !_obscureConfirmPassword;
                      });
                    },
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return context.l10n.confirmPasswordRequired;
                    }
                    if (value != _passwordController.text) {
                      return context.l10n.passwordsDoNotMatch;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 22),

                // Primary CTA Button
                PrimaryButton(
                  label: context.l10n.signUp,
                  isLoading: isLoading,
                  useMonoArrow: true,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          Center(
            child: Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  "${context.l10n.alreadyHaveAccount} ",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                Pressable(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/auth/login');
                    }
                  },
                  child: Text(
                    context.l10n.signIn,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.deepLuxuryAccent,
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
