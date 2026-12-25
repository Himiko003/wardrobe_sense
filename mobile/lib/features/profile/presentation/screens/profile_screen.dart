import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/localization/widgets/language_selection_sheet.dart';
import '../../../../core/localization/widgets/language_selector_button.dart';
import '../../../../core/network/image_url_resolver.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/dev_host_selection_sheet.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/dialogs/confirm_dialog.dart';
import '../../../auth/data/models/user_preferences.dart';
import '../../../auth/data/models/user_profile.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../widgets/style_preferences_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final authState = ref.watch(authControllerProvider);
    final appConfig = ref.watch(appConfigProvider);

    final email = authState is AuthStateAuthenticated ? authState.email : '';
    final displayName = authState is AuthStateAuthenticated
        ? authState.displayName ?? 'Fashion Enthusiast'
        : 'User';
    final role = authState is AuthStateAuthenticated ? authState.role : 'CUSTOMER';

    final activeLocale = ref.watch(localeControllerProvider);
    final activeLanguage = AppLanguage.fromLocale(activeLocale);
    final prefsAsync = ref.watch(userPreferencesProvider);
    final profileAsync = ref.watch(userProfileProvider);
    final UserProfile? profile = profileAsync.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final String? avatarKey = profile?.avatarObjectKey;
    final UserPreferences? prefs = prefsAsync.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final String preferencesSubtitle = prefs != null &&
            (prefs.preferredStyles.isNotEmpty ||
                prefs.preferredColors.isNotEmpty ||
                prefs.occasions.isNotEmpty)
        ? '${prefs.preferredStyles.take(2).map(_formatEnumLabel).join(', ')}'
            '${prefs.preferredColors.isNotEmpty ? ' • ${prefs.preferredColors.length} colors' : ''}'
            '${prefs.occasions.isNotEmpty ? ' • ${prefs.occasions.length} occasions' : ''}'
        : (l10n?.stylePreferencesSubtitle ??
            'Re-tune your aesthetic, colors, and contexts');

    Widget editorialGroup({required List<Widget> children}) {
      return Material(
        color: AppColors.secondarySurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xs),
          side: const BorderSide(color: AppColors.hairlineDivider),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: children,
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          l10n?.navProfile ?? 'Profile',
          style: AppType.display(
            28,
            color: AppColors.primaryTypographyInk,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 840),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Identity Header
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.secondarySurface,
                      borderRadius: BorderRadius.circular(AppRadius.xs),
                      border: Border.all(color: AppColors.hairlineDivider),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppColors.sageSurfaceTint,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.hairlineDivider,
                              width: 1.0,
                            ),
                          ),
                          child: ClipOval(
                            child: (avatarKey != null && avatarKey.isNotEmpty)
                                ? AppNetworkImage(
                                    rawUrl: avatarKey,
                                    fit: BoxFit.cover,
                                    placeholder: Center(
                                      child: Text(
                                        displayName.isNotEmpty
                                            ? displayName[0].toUpperCase()
                                            : 'W',
                                        style: AppType.display(
                                          28,
                                          color: AppColors.deepLuxuryAccent,
                                        ),
                                      ),
                                    ),
                                  )
                                : Center(
                                    child: Text(
                                      displayName.isNotEmpty
                                          ? displayName[0].toUpperCase()
                                          : 'W',
                                      style: AppType.display(
                                        28,
                                        color: AppColors.deepLuxuryAccent,
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      displayName,
                                      style: AppType.body(
                                        17,
                                        weight: FontWeight.w700,
                                        color: AppColors.primaryTypographyInk,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryCanvas,
                                      borderRadius: BorderRadius.circular(AppRadius.xs),
                                      border: Border.all(color: AppColors.hairlineDivider),
                                    ),
                                    child: Text(
                                      role,
                                      style: AppType.label(
                                        size: 9.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.sageInk,
                                        tracking: 1.0,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                email,
                                style: AppType.body(
                                  13,
                                  color: AppColors.secondaryMutedText,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Section: Account Management
                  _buildSectionTitle(l10n?.accountAndIdentity ?? 'ACCOUNT & IDENTITY'),
                  const SizedBox(height: 10),
                  editorialGroup(
                    children: [
                      _buildListTile(
                        context,
                        icon: Icons.language_outlined,
                        title: l10n?.languageSettingTitle ?? 'Language / Bahasa',
                        subtitle: '${activeLanguage.nativeName} (${activeLanguage.name})',
                        trailing: const LanguageSelectorButton(compact: true),
                        onTap: () => LanguageSelectionSheet.show(context),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.edit_outlined,
                        title: l10n?.editProfileTitle ?? 'Edit Profile',
                        subtitle: l10n?.editProfileSubtitle ?? 'Update your display name and personal details',
                        onTap: () => context.push('/profile/edit'),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.style_outlined,
                        title: l10n?.stylePreferencesTitle ?? 'Style Preferences',
                        subtitle: preferencesSubtitle,
                        onTap: () => StylePreferencesSheet.show(
                          context,
                          initialPreferences: prefs,
                        ),
                      ),
                      if (prefs != null &&
                          (prefs.preferredStyles.isNotEmpty ||
                              prefs.preferredColors.isNotEmpty ||
                              prefs.occasions.isNotEmpty)) ...[
                        _buildDivider(),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CURATOR PROFILE • ${displayName.toUpperCase()}',
                                style: AppType.label(
                                  size: 9,
                                  weight: FontWeight.w700,
                                  color: AppColors.secondaryMutedText,
                                  tracking: 1.2,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  ...prefs.preferredStyles.map(
                                    (s) => _PreferenceTagChip(
                                      label: _formatEnumLabel(s),
                                    ),
                                  ),
                                  ...prefs.preferredColors.take(4).map(
                                    (c) => _PreferenceTagChip(label: c),
                                  ),
                                  ...prefs.occasions.take(3).map(
                                    (o) => _PreferenceTagChip(
                                      label: _formatEnumLabel(o),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      _buildDivider(),
                      const _EmailVerificationTile(),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.lock_reset_outlined,
                        title: 'Change Password',
                        subtitle: 'Update your password and sign out other devices',
                        onTap: () => context.push('/profile/change-password'),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.devices_outlined,
                        title: 'Active Sessions',
                        subtitle: 'Review and revoke signed-in devices',
                        onTap: () => context.push('/profile/sessions'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),

                  // Section: Orders & Transactions
                  _buildSectionTitle('ORDERS & PURCHASES'),
                  const SizedBox(height: 10),
                  editorialGroup(
                    children: [
                      _buildListTile(
                        context,
                        icon: Icons.receipt_long_outlined,
                        title: 'My Orders & Payments',
                        subtitle: 'Track orders, pending payments & receipts',
                        onTap: () => context.push('/orders'),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.checkroom_outlined,
                        title: l10n?.digitalWardrobeTitle ?? 'Digital Wardrobe',
                        subtitle: l10n?.digitalWardrobeSubtitle ?? 'View, filter, and manage your digitized pieces',
                        onTap: () => context.go('/wardrobe'),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.bar_chart_outlined,
                        title: 'Wardrobe Analytics',
                        subtitle: 'Utilization, category balance, unused items & CPW',
                        onTap: () => context.push('/wardrobe/analytics'),
                      ),
                      _buildDivider(),
                      _buildListTile(
                        context,
                        icon: Icons.bookmark_outline_rounded,
                        title: 'Saved Looks',
                        subtitle: 'Revisit curated outfits saved from AI Stylist',
                        onTap: () => context.push('/stylist/saved'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  const Divider(height: 1, color: AppColors.hairlineDivider),
                  const SizedBox(height: 20),

                  // Section: Developer & System
                  _buildSectionTitle('${l10n?.systemAndEnvironmentTitle ?? 'SYSTEM & ENVIRONMENT'} • DEVELOPER'),
                  const SizedBox(height: 10),
                  editorialGroup(
                    children: [
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        leading: const Icon(Icons.cloud_outlined, color: AppColors.deepLuxuryAccent, size: 22),
                        title: Text(
                          l10n?.environmentLabel ?? 'Environment',
                          style: AppType.body(14, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primaryCanvas,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                            border: Border.all(color: AppColors.hairlineDivider),
                          ),
                          child: Text(
                            appConfig.environment.name.toUpperCase(),
                            style: AppType.label(
                              size: 10,
                              weight: FontWeight.w700,
                              color: AppColors.deepLuxuryAccent,
                              tracking: 1.0,
                            ),
                          ),
                        ),
                      ),
                      _buildDivider(),
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                        leading: const Icon(Icons.api_outlined, color: AppColors.sageInk, size: 22),
                        title: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              l10n?.apiBaseUrlLabel ?? 'API Base URL',
                              style: AppType.body(14, weight: FontWeight.w600, color: AppColors.primaryTypographyInk),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryCanvas,
                                borderRadius: BorderRadius.circular(AppRadius.xs),
                                border: Border.all(color: AppColors.hairlineDivider),
                              ),
                              child: Text(
                                'CHANGE',
                                style: AppType.label(
                                  size: 8.5,
                                  weight: FontWeight.w700,
                                  color: AppColors.sageInk,
                                  tracking: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ),
                    subtitle: ValueListenableBuilder<String?>(
                      valueListenable: AppConfig.runtimeBaseUrlNotifier,
                      builder: (context, runtimeUrl, _) {
                        final display = runtimeUrl ?? appConfig.effectiveApiBaseUrl;
                        return Text(
                          display,
                          style: AppType.label(
                            size: 10.5,
                            color: AppColors.muted,
                            tracking: 0.5,
                          ),
                        );
                      },
                    ),
                    trailing: const Icon(
                      Icons.tune,
                      size: 20,
                      color: AppColors.muted,
                    ),
                    onTap: () => DevHostSelectionSheet.show(context),
                  ),
                  _buildDivider(),
                  _buildListTile(
                    context,
                    icon: Icons.dataset_outlined,
                    title: 'JSON Catalog Archive (Dev)',
                    subtitle: 'Inspect offline sample catalog payload',
                    onTap: () => context.push('/shop/json-catalog'),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Logout Button (Archival Destructive Action)
              Pressable(
                onTap: () async {
                  final confirmed = await ConfirmDialog.show(
                    context,
                    title: l10n?.signOutConfirmTitle ?? 'Sign Out',
                    message: l10n?.signOutConfirmMessage ?? 'Are you sure you want to log out of Wardrobe Sense?',
                    confirmLabel: l10n?.signOut ?? 'Sign Out',
                    isDestructive: true,
                  );

                  if (confirmed == true) {
                    await ref.read(authControllerProvider.notifier).logout();
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(AppRadius.xs),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.4),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.logout,
                        size: 18,
                        color: AppColors.danger,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n?.signOut ?? 'Sign Out',
                        style: AppType.body(
                          14,
                          weight: FontWeight.w700,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Spacer for floating dock
              const SizedBox(height: 110),
            ],
          ),
        ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(
        title,
        style: AppType.label(
          size: 10,
          weight: FontWeight.w700,
          tracking: 1.6,
          color: AppColors.secondaryMutedText,
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      leading: Icon(icon, color: AppColors.deepLuxuryAccent, size: 22),
      title: Text(
        title,
        style: AppType.body(
          14,
          weight: FontWeight.w600,
          color: AppColors.primaryTypographyInk,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppType.body(
          12,
          color: AppColors.secondaryMutedText,
        ),
      ),
      trailing: trailing ??
          const Icon(
            Icons.chevron_right,
            size: 20,
            color: AppColors.secondaryMutedText,
          ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.hairlineDivider,
      indent: 18,
      endIndent: 18,
    );
  }
}

class _EmailVerificationTile extends ConsumerStatefulWidget {
  const _EmailVerificationTile();

  @override
  ConsumerState<_EmailVerificationTile> createState() =>
      _EmailVerificationTileState();
}

class _EmailVerificationTileState
    extends ConsumerState<_EmailVerificationTile> {
  DateTime? _verifiedAt;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final verifiedAt =
          await ref.read(authRepositoryProvider).getEmailVerifiedAt();
      if (!mounted) return;
      setState(() {
        _verifiedAt = verifiedAt;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _resendAndVerifyPrompt() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final res = await ref.read(authRepositoryProvider).resendVerification();
      if (!mounted) return;
      if (res.verified) {
        await _loadStatus();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
      await _showVerifyTokenDialog();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to send verification email.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showVerifyTokenDialog() async {
    final controller = TextEditingController();
    final submittedToken = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.primaryCanvas,
        title: Text('Verify Email', style: AppType.display(22)),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Verification Token',
            hintText: 'Paste token from your email',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Verify'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (submittedToken == null || submittedToken.isEmpty || !mounted) {
      return;
    }

    try {
      final verifiedAt =
          await ref.read(authRepositoryProvider).verifyEmail(submittedToken);
      if (!mounted) return;
      setState(() {
        _verifiedAt = verifiedAt ?? DateTime.now();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email verified successfully.')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid or expired verification token.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = _verifiedAt != null;
    final subtitle = _loading
        ? 'Checking verification status...'
        : isVerified
            ? 'Verified account email'
            : 'Not verified — tap to verify or resend token';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      leading: Icon(
        isVerified ? Icons.verified_outlined : Icons.mark_email_unread_outlined,
        color: isVerified
            ? AppColors.deepLuxuryAccent
            : AppColors.secondaryMutedText,
        size: 22,
      ),
      title: Text(
        'Email Verification',
        style: AppType.body(
          14,
          weight: FontWeight.w600,
          color: AppColors.primaryTypographyInk,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppType.body(12.5, color: AppColors.secondaryMutedText),
      ),
      trailing: isVerified
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.sageSurfaceTint,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
              child: Text(
                'VERIFIED',
                style: AppType.label(
                  size: 9.5,
                  weight: FontWeight.w700,
                  color: AppColors.deepLuxuryAccent,
                ),
              ),
            )
          : const Icon(
              Icons.chevron_right,
              size: 20,
              color: AppColors.secondaryMutedText,
            ),
      onTap: isVerified || _loading ? null : _resendAndVerifyPrompt,
    );
  }
}

String _formatEnumLabel(String raw) {
  final parts = raw.trim().split('_').where((p) => p.isNotEmpty);
  return parts
      .map(
        (word) =>
            '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
      )
      .join(' ');
}

class _PreferenceTagChip extends StatelessWidget {
  const _PreferenceTagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryCanvas,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.hairlineDivider),
      ),
      child: Text(
        label,
        style: AppType.label(
          size: 9.5,
          weight: FontWeight.w600,
          color: AppColors.deepLuxuryAccent,
          tracking: 0.4,
        ),
      ),
    );
  }
}
