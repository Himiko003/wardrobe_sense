import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wardrobe_sense/features/payments/data/services/hosted_checkout_launcher.dart';

void main() {
  group('DefaultHostedCheckoutLauncher', () {
    test('rejects non-HTTPS URLs without invoking OS launcher', () async {
      var called = false;
      final launcher = DefaultHostedCheckoutLauncher(
        launcher: (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
          called = true;
          return true;
        },
      );

      final httpResult = await launcher.launch('http://checkout-staging.xendit.co/123');
      expect(httpResult.outcome, HostedCheckoutLaunchOutcome.invalidUrl);
      expect(called, isFalse);

      final jsResult = await launcher.launch('javascript:alert(1)');
      expect(jsResult.outcome, HostedCheckoutLaunchOutcome.invalidUrl);
      expect(called, isFalse);
    });

    test('detects synthetic MOCK local sandbox URL cleanly', () async {
      var called = false;
      final launcher = DefaultHostedCheckoutLauncher(
        launcher: (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
          called = true;
          return true;
        },
      );

      final mockResult = await launcher.launch(
        'https://mock-checkout.wardrobesense.local/sessions/mock_sess_1',
      );
      expect(mockResult.outcome, HostedCheckoutLaunchOutcome.mockSandbox);
      expect(called, isFalse);

      final forced = await launcher.launch(
        'https://mock-checkout.wardrobesense.local/sessions/mock_sess_1',
        openMockUrlInBrowser: true,
      );
      expect(forced.outcome, HostedCheckoutLaunchOutcome.launched);
      expect(called, isTrue);
    });

    test('opens Xendit hosted URL and falls back to externalApplication if inApp fails', () async {
      final modes = <LaunchMode>[];
      final launcher = DefaultHostedCheckoutLauncher(
        launcher: (uri, {LaunchMode mode = LaunchMode.platformDefault}) async {
          modes.add(mode);
          return mode == LaunchMode.externalApplication;
        },
      );

      final result = await launcher.launch(
        'https://checkout-staging.xendit.co/sessions/ps-123',
      );
      expect(result.outcome, HostedCheckoutLaunchOutcome.launched);
      expect(modes, <LaunchMode>[
        LaunchMode.inAppBrowserView,
        LaunchMode.externalApplication,
      ]);
    });
  });
}
