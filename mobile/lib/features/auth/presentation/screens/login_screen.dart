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

/// Wardrobe Sense — Light Sage Green Luxury Editorial Login Screen.
///
/// Layout:
/// - Minimalist fashion magazine cover / editorial spread.
/// - Value proposition header: "Your wardrobe, your identity, your personal style."
///   with "identity" rendered in italic Serif (Cormorant Garamond).
/// - Fashion photography framed in tall editorial arches with soft sage background blocks (#E6ECE8).
/// - Keyboard-safe single child scroll view avoiding RenderFlex overflow.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const String editorialHeroImageUrl =
      'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?auto=format&fit=crop&w=1200&q=85';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    await ref.read(authControllerProvider.notifier).login(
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
      backgroundColor: AppColors.primaryCanvas, // #FBF9F5 Warm Ivory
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
                            child: _buildAuthenticationForm(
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

          // Mobile Viewport: Magazine Editorial Spread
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
                      child: _buildAuthenticationForm(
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

  /// Upper Editorial Hero Section: Fashion photography framed in tall editorial arches
  /// with soft sage background blocks (#E6ECE8) and the value proposition header.
  Widget _buildEditorialHero({required bool isWide}) {
    return Container(
      color: AppColors.sageSurfaceTint, // #E6ECE8 Soft Sage block
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background subtle botanical border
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Typography & Value Proposition Header
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Masthead Label
                        Text(
                          'WARDROBE SENSE // ISSUE 01',
                          style: GoogleFonts.dmMono(
                            fontSize: 10,
                            letterSpacing: 1.6,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondaryMutedText,
                          ),
                        ),
                        const SizedBox(height: 12),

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
                            fontSize: isWide ? 38 : 28,
                            fontWeight: FontWeight.w600,
                            height: 1.08,
                            letterSpacing: -0.5,
                            color: AppColors.primaryTypographyInk,
                          ),
                        ),
                        const SizedBox(height: 8),

                        Text(
                          'A curated archive and thoughtful personal atelier.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: isWide ? 13 : 11.5,
                            color: AppColors.secondaryMutedText,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 14),

                  // Right: Fashion photography framed in tall editorial arch
                  Expanded(
                    flex: 4,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        height: isWide ? 360 : 230,
                        width: isWide ? 220 : 145,
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          // Tall editorial arch: rounded top, sharp bottom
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
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              LoginScreen.editorialHeroImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                color: AppColors.secondarySurface,
                                child: const Center(
                                  child: Icon(
                                    Icons.auto_awesome,
                                    color: AppColors.secondaryMutedText,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    AppColors.deepLuxuryAccent.withValues(alpha: 0.25),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Lower Authentication Section: Refined form on Warm Ivory canvas
  Widget _buildAuthenticationForm({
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
          // Overline for section
          Text(
            'ACCOUNT VERIFICATION',
            style: GoogleFonts.dmMono(
              fontSize: 10,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w600,
              color: AppColors.secondaryMutedText,
            ),
          ),
          const SizedBox(height: 8),

          // Welcome Back Header
          Text(
            context.l10n.welcomeBack,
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
            context.l10n.signInSubtitle,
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

          // Card canvas for fields (#F2EFE9 Oatmeal canvas with 1px hairline)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.secondarySurface, // #F2EFE9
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
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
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
                const SizedBox(height: 10),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/auth/forgot-password'),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Text(
                      context.l10n.forgotPassword,
                      style: GoogleFonts.dmMono(
                        fontSize: 10.5,
                        letterSpacing: 0.8,
                        fontWeight: FontWeight.w600,
                        color: AppColors.deepLuxuryAccent,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Primary CTA in Deep Olive (#233329) with Warm Ivory text (#FBF9F5)
                PrimaryButton(
                  label: context.l10n.signIn,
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
                  "${context.l10n.dontHaveAccount} ",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.secondaryMutedText,
                  ),
                ),
                Pressable(
                  onTap: () => context.push('/auth/register'),
                  child: Text(
                    context.l10n.createOne,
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
