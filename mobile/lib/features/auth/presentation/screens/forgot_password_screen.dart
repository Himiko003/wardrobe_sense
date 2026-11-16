import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';

/// Wardrobe Sense — Light Sage Green Luxury Editorial Forgot Password Screen.
///
/// Features:
/// - Editorial hero arch framed with soft sage background blocks (#E6ECE8).
/// - Asymmetric typography with italic Cormorant Garamond accents.
/// - Clean, quiet input form on warm ivory canvas (#FBF9F5).
/// - Keyboard-safe single-child scroll view.
/// - Responsive horizontal split on desktop/tablet (width >= 900px).
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const String editorialHeroImageUrl =
      'https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=1200&q=85';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() {
      _submitted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                            child: _submitted
                                ? _buildSuccess(isWide: true)
                                : _buildForm(isWide: true),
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
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                      child: _submitted
                          ? _buildSuccess(isWide: false)
                          : _buildForm(isWide: false),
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

  /// Upper Editorial Hero Section: Soft Sage background block (#E6ECE8) with tall editorial arch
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Back Navigation & Atelier Label
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: AppColors.primaryCanvas,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.hairlineDivider,
                            width: 0.8,
                          ),
                        ),
                        child: IconButton(
                          padding: EdgeInsets.zero,
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.primaryTypographyInk,
                            size: 18,
                          ),
                          tooltip: 'Back',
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
                        'ATELIER SECURITY',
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

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Left: Typography Headline
                      Expanded(
                        flex: 6,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryCanvas,
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: AppColors.hairlineDivider,
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                'CREDENTIAL DISPATCH',
                                style: GoogleFonts.dmMono(
                                  fontSize: 8.5,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.deepLuxuryAccent,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: 'Recover\nyour '),
                                  TextSpan(
                                    text: 'access',
                                    style: GoogleFonts.cormorantGaramond(
                                      fontStyle: FontStyle.italic,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.deepLuxuryAccent,
                                    ),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                              style: GoogleFonts.cormorantGaramond(
                                fontSize: isWide ? 42 : 30,
                                fontWeight: FontWeight.w600,
                                height: 1.08,
                                letterSpacing: -0.5,
                                color: AppColors.primaryTypographyInk,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Restore entry to your curated wardrobe collection.',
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

                      // Right: Editorial arched photo frame
                      Expanded(
                        flex: 4,
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            height: isWide ? 320 : 190,
                            width: isWide ? 200 : 130,
                            decoration: BoxDecoration(
                              color: AppColors.secondarySurface,
                              borderRadius: const BorderRadius.only(
                                topLeft: Radius.circular(80),
                                topRight: Radius.circular(80),
                                bottomLeft: Radius.circular(4),
                                bottomRight: Radius.circular(4),
                              ),
                              border: Border.all(
                                color: AppColors.hairlineDivider,
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.deepLuxuryAccent.withValues(alpha: 0.08),
                                  blurRadius: 18,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.network(
                              ForgotPasswordScreen.editorialHeroImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                color: AppColors.secondarySurface,
                                child: const Center(
                                  child: Icon(
                                    Icons.lock_reset_outlined,
                                    size: 32,
                                    color: AppColors.primaryBrandAccent,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm({required bool isWide}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface, // #F2EFE9 Oatmeal Canvas
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Reset Password',
              style: GoogleFonts.cormorantGaramond(
                fontSize: isWide ? 34 : 28,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.4,
                height: 1.08,
                color: AppColors.primaryTypographyInk,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your registered email address. If an account exists, you will receive password reset instructions.',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: AppColors.secondaryMutedText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Email',
              hint: 'curator@wardrobesense.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              prefixIcon: Icons.email_outlined,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required.';
                }
                final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                if (!emailRegex.hasMatch(value.trim())) {
                  return 'Please enter a valid email address.';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Send Instructions',
              onPressed: _submit,
            ),
            const SizedBox(height: 20),
            Center(
              child: GestureDetector(
                onTap: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/auth/login');
                  }
                },
                child: Text(
                  'Back to sign in',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccess({required bool isWide}) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.secondarySurface, // #F2EFE9 Oatmeal Canvas
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: AppColors.hairlineDivider,
          width: 0.8,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.sageSurfaceTint, // Soft Mist Sage
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.hairlineDivider, width: 0.8),
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              size: 28,
              color: AppColors.deepLuxuryAccent,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Check your inbox',
            style: GoogleFonts.cormorantGaramond(
              fontSize: isWide ? 32 : 28,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryTypographyInk,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We have dispatched instructions to ${_emailController.text.trim()} if an active account is linked to it.',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              color: AppColors.secondaryMutedText,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          PrimaryButton(
            label: 'Back to Sign In',
            onPressed: () => context.go('/auth/login'),
          ),
        ],
      ),
    );
  }
}
