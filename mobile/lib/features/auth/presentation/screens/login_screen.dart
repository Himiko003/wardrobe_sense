import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/l10n_extension.dart';
import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../providers/auth_providers.dart';

/// Wardrobe Sense — Centered Botanical Editorial Login Screen.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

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

    await ref.read(authControllerProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState.isLoading;
    final canPop = GoRouter.maybeOf(context)?.canPop() ?? false;
    final canReturnToShop = canPop ||
        authState is AuthStateUnauthenticated ||
        authState is AuthStateError;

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
      backgroundColor: AppColors.sageSurfaceTint,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Soft botanical sage backdrop with organic curves & subtle leaves
          const Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _BotanicalBackdropPainter(),
              ),
            ),
          ),

          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    20,
                    canReturnToShop ? 64 : 28,
                    20,
                    28 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight -
                              (canReturnToShop ? 92 : 56))
                          .clamp(0, double.infinity),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: _buildLoginCard(
                          authState: authState,
                          isLoading: isLoading,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Circular back button (top-left) to return to previous route or Shop
          if (canReturnToShop)
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16, top: 10),
                  child: EditorialBackButton(
                    onPressed: () {
                      if (canPop) {
                        context.pop();
                      } else {
                        context.go('/shop');
                      }
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoginCard({
    required AuthState authState,
    required bool isLoading,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(26, 34, 26, 28),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.hairlineDivider.withValues(alpha: 0.7),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepLuxuryAccent.withValues(alpha: 0.08),
            blurRadius: 32,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Centered WS Monogram Logo
            Center(
              child: Image.asset(
                'assets/images/app_logo_transparent.png',
                width: 68,
                height: 68,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Text(
                  'WS',
                  style: AppType.heading(
                    42,
                    weight: FontWeight.w600,
                    color: AppColors.deepLuxuryAccent,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Brand Wordmark
            Text(
              'WARDROBE SENSE',
              textAlign: TextAlign.center,
              style: AppType.heading(
                14.5,
                weight: FontWeight.w600,
                color: AppColors.primaryTypographyInk,
                letterSpacing: 3.2,
              ),
            ),
            const SizedBox(height: 6),

            // Hairline + Atelier Tagline
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 18,
                  height: 0.8,
                  color: AppColors.hairlineDivider,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'PERSONAL STYLE ATELIER',
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.label(
                      size: 8.5,
                      weight: FontWeight.w600,
                      tracking: 1.5,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 18,
                  height: 0.8,
                  color: AppColors.hairlineDivider,
                ),
              ],
            ),
            const SizedBox(height: 22),

            // Heading
            Text(
              context.l10n.welcomeBack,
              textAlign: TextAlign.center,
              style: AppType.heading(
                30,
                weight: FontWeight.w600,
                color: AppColors.primaryTypographyInk,
                letterSpacing: -0.3,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 6),

            // Subtitle
            Text(
              context.l10n.signInSubtitle,
              textAlign: TextAlign.center,
              style: AppType.body(
                12.5,
                color: AppColors.secondaryMutedText,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 24),

            // Error Banner
            if (authState case AuthStateError(:final message)) ...[
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.dangerTint,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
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
                        style: AppType.body(
                          12,
                          weight: FontWeight.w500,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Email Field
            AppTextField(
              label: context.l10n.emailLabel,
              hint: 'curator@wardrobesense.com',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              prefixIcon: Icons.mail_outline,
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

            // Password Field
            AppTextField(
              label: context.l10n.passwordLabel,
              hint: 'Enter your password',
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              autofillHints: const [AutofillHints.password],
              prefixIcon: Icons.lock_outline,
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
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
            const SizedBox(height: 6),

            // Forgot Password
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/auth/forgot-password'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  minimumSize: const Size(44, 44),
                ),
                child: Text(
                  context.l10n.forgotPassword,
                  style: AppType.body(
                    12,
                    weight: FontWeight.w600,
                    color: AppColors.primaryTypographyInk,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Sign In CTA
            PrimaryButton(
              label: context.l10n.signIn,
              isLoading: isLoading,
              useMonoArrow: false,
              onPressed: _submit,
            ),
            const SizedBox(height: 18),

            // Create Account Link
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    "${context.l10n.dontHaveAccount} ",
                    style: AppType.body(
                      12.5,
                      color: AppColors.secondaryMutedText,
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/auth/register'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(44, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      context.l10n.createOne,
                      style: AppType.body(
                        12.5,
                        weight: FontWeight.w700,
                        color: AppColors.primaryTypographyInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle organic sage background wash and delicate botanical sprig silhouettes.
class _BotanicalBackdropPainter extends CustomPainter {
  const _BotanicalBackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final washPaint = Paint()
      ..color = AppColors.primaryCanvas.withValues(alpha: 0.32)
      ..style = PaintingStyle.fill;

    // Bottom-left gentle curved wave
    final bottomWave = Path()
      ..moveTo(0, size.height * 0.62)
      ..quadraticBezierTo(
        size.width * 0.34,
        size.height * 0.72,
        size.width * 0.48,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomWave, washPaint);

    // Top-right soft halo
    final topRightWash = Path()
      ..moveTo(size.width * 0.45, 0)
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.24,
        size.width,
        size.height * 0.16,
      )
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(topRightWash, washPaint);

    final stemPaint = Paint()
      ..color = AppColors.sageInk.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;

    final leafPaint = Paint()
      ..color = AppColors.sageInk.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;

    // Top-left botanical sprig
    _drawSprig(
      canvas,
      stemPaint,
      leafPaint,
      start: const Offset(-6, 98),
      control: const Offset(48, 72),
      end: const Offset(96, 18),
      leaves: const [
        (Offset(26, 82), -0.6, 22.0, 10.0),
        (Offset(48, 72), 0.7, 26.0, 11.0),
        (Offset(68, 48), -0.5, 22.0, 9.5),
        (Offset(84, 30), 0.45, 20.0, 8.5),
      ],
    );

    // Bottom-right botanical sprig
    _drawSprig(
      canvas,
      stemPaint,
      leafPaint,
      start: Offset(size.width + 6, size.height - 135),
      control: Offset(size.width - 52, size.height - 82),
      end: Offset(size.width - 68, size.height + 10),
      leaves: [
        (Offset(size.width - 28, size.height - 108), -2.4, 24.0, 10.5),
        (Offset(size.width - 48, size.height - 86), 2.1, 22.0, 9.5),
        (Offset(size.width - 58, size.height - 52), -2.2, 24.0, 10.5),
        (Offset(size.width - 62, size.height - 26), 1.9, 19.0, 8.5),
      ],
    );

    // Faint curved line on the right edge
    final edgeArc = Path()
      ..moveTo(size.width * 0.88, size.height * 0.34)
      ..quadraticBezierTo(
        size.width * 1.06,
        size.height * 0.48,
        size.width * 0.92,
        size.height * 0.62,
      );
    canvas.drawPath(edgeArc, stemPaint..strokeWidth = 0.8);
  }

  void _drawSprig(
    Canvas canvas,
    Paint stemPaint,
    Paint leafPaint, {
    required Offset start,
    required Offset control,
    required Offset end,
    required List<(Offset, double, double, double)> leaves,
  }) {
    final stem = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);
    canvas.drawPath(stem, stemPaint);

    for (final (center, angle, length, width) in leaves) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.45, -width, length, 0)
        ..quadraticBezierTo(length * 0.45, width, 0, 0)
        ..close();
      canvas.drawPath(leaf, leafPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
