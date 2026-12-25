import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Returns `true` if the user is currently authenticated.
///
/// When unauthenticated, shows a brief editorial prompt and navigates to
/// `/auth/login` so guests can sign in before purchasing or saving items.
bool ensureAuthenticatedOrPromptLogin(
  BuildContext context,
  WidgetRef ref, {
  required String message,
}) {
  if (ref.read(authControllerProvider) is AuthStateAuthenticated) {
    return true;
  }

  final messenger = ScaffoldMessenger.maybeOf(context);
  messenger?.removeCurrentSnackBar();
  messenger?.showSnackBar(
    SnackBar(
      persist: false,
      duration: const Duration(seconds: 2),
      content: Text(
        message,
        style: AppType.body(14, color: AppColors.primaryCanvas),
      ),
      backgroundColor: AppColors.deepLuxuryAccent,
    ),
  );

  GoRouter.maybeOf(context)?.push('/auth/login');
  return false;
}
