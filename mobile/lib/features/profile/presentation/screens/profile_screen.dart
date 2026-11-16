import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/locale_controller.dart';
import '../../../../core/localization/widgets/language_selection_sheet.dart';
import '../../../../core/localization/widgets/language_selector_button.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/widgets/dev_host_selection_sheet.dart';
import '../../../../design/design.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/dialogs/confirm_dialog.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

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

    return Scaffold(
      backgroundColor: AppColors.warmIvory,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          l10n?.navProfile ?? 'Profile',
          style: AppType.display(
            28,
            color: AppColors.charcoal,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Identity Header Card (Editorial Dossier)
              Container(
                decoration: BoxDecoration(
                  color: AppColors.pureWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.hairline),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.charcoal.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppColors.paperRaised,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.hairlineStrong,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'W',
                          style: AppType.display(
                            30,
                            color: AppColors.charcoal,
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
                                    color: AppColors.charcoal,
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
                                  color: AppColors.paperRaised,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.hairline),
                                ),
                                child: Text(
                                  role,
                                  style: AppType.label(
                                    size: 9,
                                    weight: FontWeight.w700,
                                    color: AppColors.olive,
                                    tracking: 1.2,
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
                              color: AppColors.muted,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Section: Account Management
              _buildSectionTitle(l10n?.accountAndIdentity ?? 'ACCOUNT & IDENTITY'),
              const SizedBox(height: 10),
              _buildSettingsCard(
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
                    subtitle: l10n?.stylePreferencesSubtitle ?? 'Re-tune your aesthetic, colors, and contexts',
                    onTap: () => context.push('/onboarding'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Section: Wardrobe Shortcuts
              _buildSectionTitle(l10n?.wardrobeIntelligenceTitle ?? 'WARDROBE INTELLIGENCE'),
              const SizedBox(height: 10),
              _buildSettingsCard(
                children: [
                  _buildListTile(
                    context,
                    icon: Icons.checkroom_outlined,
                    title: l10n?.digitalWardrobeTitle ?? 'Digital Wardrobe',
                    subtitle: l10n?.digitalWardrobeSubtitle ?? 'View, filter, and manage your digitized pieces',
                    onTap: () => context.go('/wardrobe'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Section: Environment & System
              _buildSectionTitle(l10n?.systemAndEnvironmentTitle ?? 'SYSTEM & ENVIRONMENT'),
              const SizedBox(height: 10),
              _buildSettingsCard(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    leading: const Icon(Icons.cloud_outlined, color: AppColors.charcoal, size: 22),
                    title: Text(
                      l10n?.environmentLabel ?? 'Environment',
                      style: AppType.body(14, weight: FontWeight.w600, color: AppColors.charcoal),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.paperRaised,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppColors.hairline),
                      ),
                      child: Text(
                        appConfig.environment.name.toUpperCase(),
                        style: AppType.label(
                          size: 10,
                          weight: FontWeight.w700,
                          color: AppColors.charcoal,
                          tracking: 1.2,
                        ),
                      ),
                    ),
                  ),
                  _buildDivider(),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
                    leading: const Icon(Icons.api_outlined, color: AppColors.olive, size: 22),
                    title: Row(
                      children: [
                        Text(
                          l10n?.apiBaseUrlLabel ?? 'API Base URL',
                          style: AppType.body(14, weight: FontWeight.w600, color: AppColors.charcoal),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.paperRaised,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: AppColors.hairline),
                          ),
                          child: Text(
                            'CHANGE',
                            style: AppType.label(
                              size: 8.5,
                              weight: FontWeight.w800,
                              color: AppColors.olive,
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
                    color: AppColors.pureWhite,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.terracotta.withValues(alpha: 0.35)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.charcoal.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.logout,
                        size: 18,
                        color: AppColors.terracotta,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        l10n?.signOut ?? 'Sign Out',
                        style: AppType.body(
                          14,
                          weight: FontWeight.w700,
                          color: AppColors.terracotta,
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
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppType.label(
          size: 10,
          weight: FontWeight.w700,
          tracking: 2.0,
          color: AppColors.muted,
        ),
      ),
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.hairline),
        boxShadow: [
          BoxShadow(
            color: AppColors.charcoal.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: children,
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
      leading: Icon(icon, color: AppColors.charcoal, size: 22),
      title: Text(
        title,
        style: AppType.body(
          14,
          weight: FontWeight.w600,
          color: AppColors.charcoal,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppType.body(
          12,
          color: AppColors.muted,
        ),
      ),
      trailing: trailing ??
          const Icon(
            Icons.chevron_right,
            size: 20,
            color: AppColors.muted,
          ),
      onTap: onTap,
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: AppColors.hairline,
      indent: 18,
      endIndent: 18,
    );
  }
}
