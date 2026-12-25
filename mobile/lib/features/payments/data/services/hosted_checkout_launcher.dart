import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

enum HostedCheckoutLaunchOutcome {
  launched,
  mockSandbox,
  invalidUrl,
  failed,
}

@immutable
class HostedCheckoutLaunchResult {
  const HostedCheckoutLaunchResult({
    required this.outcome,
    this.uri,
    this.message,
  });

  final HostedCheckoutLaunchOutcome outcome;
  final Uri? uri;
  final String? message;

  bool get didOpenExternalOrMock =>
      outcome == HostedCheckoutLaunchOutcome.launched ||
      outcome == HostedCheckoutLaunchOutcome.mockSandbox;
}

typedef PlatformUrlLauncher = Future<bool> Function(
  Uri uri, {
  LaunchMode mode,
});

abstract interface class HostedCheckoutLauncher {
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  });
}

final class DefaultHostedCheckoutLauncher implements HostedCheckoutLauncher {
  DefaultHostedCheckoutLauncher({
    PlatformUrlLauncher? launcher,
  }) : _launcher = launcher ?? _defaultLauncher;

  final PlatformUrlLauncher _launcher;

  static Future<bool> _defaultLauncher(
    Uri uri, {
    LaunchMode mode = LaunchMode.platformDefault,
  }) {
    return launchUrl(uri, mode: mode);
  }

  static bool isMockSandboxHost(Uri uri) {
    final host = uri.host.toLowerCase();
    return host == 'mock-checkout.wardrobesense.local' ||
        host.endsWith('.wardrobesense.local');
  }

  @override
  Future<HostedCheckoutLaunchResult> launch(
    String hostedUrl, {
    bool openMockUrlInBrowser = false,
  }) async {
    final trimmed = hostedUrl.trim();
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasAuthority || uri.scheme.toLowerCase() != 'https') {
      return const HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.invalidUrl,
        message: 'Invalid hosted checkout URL. HTTPS checkout link required.',
      );
    }

    if (!openMockUrlInBrowser && isMockSandboxHost(uri)) {
      return HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.mockSandbox,
        uri: uri,
        message:
            'Backend MOCK sandbox session active (${uri.host}). External Xendit checkout is skipped in MOCK mode.',
      );
    }

    try {
      final preferredMode =
          kIsWeb ? LaunchMode.platformDefault : LaunchMode.inAppBrowserView;
      var opened = await _launcher(uri, mode: preferredMode);
      if (!opened && !kIsWeb) {
        opened = await _launcher(uri, mode: LaunchMode.externalApplication);
      }

      if (!opened) {
        return HostedCheckoutLaunchResult(
          outcome: HostedCheckoutLaunchOutcome.failed,
          uri: uri,
          message: 'Unable to open browser for hosted checkout.',
        );
      }

      return HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.launched,
        uri: uri,
      );
    } catch (error) {
      return HostedCheckoutLaunchResult(
        outcome: HostedCheckoutLaunchOutcome.failed,
        uri: uri,
        message: 'Failed to open hosted checkout: $error',
      );
    }
  }
}
