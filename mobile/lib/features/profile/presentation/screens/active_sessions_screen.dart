import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/design.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../auth/data/models/session_info.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

class ActiveSessionsScreen extends ConsumerStatefulWidget {
  const ActiveSessionsScreen({super.key});

  @override
  ConsumerState<ActiveSessionsScreen> createState() =>
      _ActiveSessionsScreenState();
}

class _ActiveSessionsScreenState extends ConsumerState<ActiveSessionsScreen> {
  List<SessionInfo> _sessions = const [];
  bool _isLoading = true;
  bool _isMutating = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final items = await ref.read(authRepositoryProvider).listSessions();
      if (!mounted) return;
      setState(() {
        _sessions = items;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Unable to load active sessions.';
        _isLoading = false;
      });
    }
  }

  Future<void> _revokeSession(SessionInfo session) async {
    if (_isMutating) return;
    setState(() => _isMutating = true);

    try {
      await ref.read(authRepositoryProvider).revokeSession(session.id);
      if (!mounted) return;

      if (session.isCurrent) {
        await ref.read(authControllerProvider.notifier).logout();
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session revoked.')),
      );
      await _loadSessions();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to revoke session.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  Future<void> _revokeOtherSessions() async {
    if (_isMutating) return;
    setState(() => _isMutating = true);

    try {
      final count =
          await ref.read(authRepositoryProvider).revokeOtherSessions();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            count == 0
                ? 'No other active sessions found.'
                : 'Signed out $count other session(s).',
          ),
        ),
      );
      await _loadSessions();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to revoke other sessions.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isMutating = false);
      }
    }
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Unknown';
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$min';
  }

  @override
  Widget build(BuildContext context) {
    final hasOtherSessions = _sessions.any((s) => !s.isCurrent);

    return Scaffold(
      backgroundColor: AppColors.primaryCanvas,
      appBar: AppBar(
        backgroundColor: AppColors.primaryCanvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryTypographyInk),
          tooltip: 'Back',
          onPressed: () => context.pop(),
        ),
        title: Text(
          'ACTIVE SESSIONS',
          style: AppType.label(
            size: 11,
            weight: FontWeight.w700,
            color: AppColors.sageInk,
            tracking: 1.5,
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.deepLuxuryAccent,
                    ),
                  )
                : _error != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _error!,
                              style: AppType.body(
                                14,
                                color: AppColors.secondaryMutedText,
                              ),
                            ),
                            const SizedBox(height: 16),
                            PrimaryButton(
                              label: 'Retry',
                              onPressed: _loadSessions,
                            ),
                          ],
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            'Signed-in Devices',
                            style: AppType.display(26),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Manage active sessions across your devices.',
                            style: AppType.body(
                              13,
                              color: AppColors.secondaryMutedText,
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (hasOtherSessions) ...[
                            PrimaryButton(
                              label: 'Sign Out All Other Sessions',
                              isLoading: _isMutating,
                              onPressed:
                                  _isMutating ? null : _revokeOtherSessions,
                            ),
                            const SizedBox(height: 16),
                          ],
                          ..._sessions.map(
                            (session) => Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.secondarySurface,
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                                border: Border.all(
                                  color: session.isCurrent
                                      ? AppColors.deepLuxuryAccent
                                      : AppColors.hairlineDivider,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    session.isCurrent
                                        ? Icons.verified_user_outlined
                                        : Icons.devices_outlined,
                                    color: AppColors.deepLuxuryAccent,
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                (session.userAgent != null &&
                                                        session.userAgent!
                                                            .trim()
                                                            .isNotEmpty)
                                                    ? session.userAgent!
                                                    : 'Wardrobe Sense Session',
                                                style: AppType.body(
                                                  14,
                                                  weight: FontWeight.w600,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (session.isCurrent) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: AppColors.sageSurfaceTint,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                    AppRadius.xs,
                                                  ),
                                                ),
                                                child: Text(
                                                  'CURRENT',
                                                  style: AppType.label(
                                                    size: 9.5,
                                                    weight: FontWeight.w700,
                                                    color: AppColors
                                                        .deepLuxuryAccent,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'Last active: ${_formatDate(session.lastSeenAt ?? session.createdAt)}',
                                          style: AppType.body(
                                            12,
                                            color: AppColors.secondaryMutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _isMutating
                                        ? null
                                        : () => _revokeSession(session),
                                    style: TextButton.styleFrom(
                                      minimumSize: const Size(44, 44),
                                    ),
                                    child: Text(
                                      session.isCurrent ? 'Sign Out' : 'Revoke',
                                      style: AppType.body(
                                        13,
                                        weight: FontWeight.w600,
                                        color: AppColors.danger,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
          ),
        ),
      ),
    );
  }
}
