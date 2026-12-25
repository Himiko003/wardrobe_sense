import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../providers/auth_providers.dart';

/// Wardrobe Sense — Light Sage Green Luxury Editorial Forgot Password Screen.
///
/// Features:
/// - Editorial hero arch framed with soft sage background blocks (#E6ECE8).
/// - Asymmetric typography with italic Cormorant Garamond accents.
/// - Clean, quiet input form on warm ivory canvas (#FBF9F5).
/// - Keyboard-safe single-child scroll view.
/// - Responsive horizontal split on desktop/tablet (width >= 900px).
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const String editorialHeroImageUrl =
      'https://images.unsplash.com/photo-1509631179647-0177331693ae?auto=format&fit=crop&w=1200&q=85';

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  bool _submitted = false;
  bool _isSubmitting = false;
  String? _serverMessage;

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

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final message = await ref
          .read(authRepositoryProvider)
          .forgotPassword(_emailController.text.trim());

      if (!mounted) return;
      setState(() {
        _serverMessage = message;
        _submitted = true;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      final data = e.response?.data;
      final msg = data is Map<String, dynamic> && data['message'] is String
          ? data['message'] as String
          : 'Unable to send reset instructions right now. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to send reset instructions right now.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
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
          final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(bottom: keyboardInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildEditorialHero(isWide: false),
                Container(
                  color: AppColors.primaryCanvas,
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                  child: _submitted
                      ? _buildSuccess(isWide: false)
                      : _buildForm(isWide: false),
                ),
              ],
            ),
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
        fit: isWide ? StackFit.expand : StackFit.loose,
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
                        'WARDROBE SENSE',
                        style: AppType.label(size: 10.5, color: AppColors.sageInk, weight: FontWeight.w600, tracking: 1.8),
                      ),
                    ],
                  ),

                  if (isWide) const Spacer() else const SizedBox(height: 16),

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
                            Text.rich(
                              TextSpan(
                                children: [
                                  const TextSpan(text: 'Recover\nyour '),
                                  TextSpan(
                                    text: 'access',
                                    style: AppType.heading(18, weight: FontWeight.w600, color: AppColors.deepLuxuryAccent, italic: true).copyWith(fontSize: null),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                              style: AppType.heading(isWide ? 42 : 30, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.5, height: 1.08),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Restore entry to your curated wardrobe collection.',
                              style: AppType.body(isWide ? 13 : 11.5, color: AppColors.secondaryMutedText, height: 1.4),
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
                            height: isWide ? 320 : 175,
                            width: isWide ? 200 : 115,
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
              style: AppType.heading(isWide ? 34 : 28, weight: FontWeight.w600, color: AppColors.primaryTypographyInk, letterSpacing: -0.4, height: 1.08),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter your registered email address. If an account exists, you will receive password reset instructions.',
              style: AppType.body(13, color: AppColors.secondaryMutedText, height: 1.45),
            ),
            const SizedBox(height: 24),
            AppTextField(
              label: 'Email',
              hint: 'curator@wardrobesense.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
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
              isLoading: _isSubmitting,
              onPressed: _isSubmitting ? null : _submit,
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => context.push('/auth/reset-password'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                child: Text(
                  'Already have a reset token?',
                  style: AppType.body(13, weight: FontWeight.w500, color: AppColors.sageInk),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: TextButton(
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/auth/login');
                  }
                },
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                child: Text(
                  'Back to sign in',
                  style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.deepLuxuryAccent),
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
            style: AppType.heading(isWide ? 32 : 28, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
          ),
          const SizedBox(height: 8),
          Text(
            _serverMessage ??
                'We have dispatched instructions to ${_emailController.text.trim()} if an active account is linked to it.',
            textAlign: TextAlign.center,
            style: AppType.body(13, color: AppColors.secondaryMutedText, height: 1.5),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Enter Reset Token',
            onPressed: () => context.push('/auth/reset-password'),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => context.go('/auth/login'),
            style: TextButton.styleFrom(minimumSize: const Size(44, 44)),
            child: Text(
              'Back to Sign In',
              style: AppType.body(13.5, weight: FontWeight.w600, color: AppColors.deepLuxuryAccent),
            ),
          ),
        ],
      ),
    );
  }
}
