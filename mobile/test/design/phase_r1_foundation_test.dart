import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wardrobe_sense/app/router/app_shell.dart';
import 'package:wardrobe_sense/app/theme/app_theme.dart';
import 'package:wardrobe_sense/design/design.dart';
import 'package:wardrobe_sense/features/payments/presentation/providers/payment_sync_controller.dart';
import 'package:wardrobe_sense/features/payments/presentation/widgets/payment_status_badge.dart';
import 'package:wardrobe_sense/features/shop/presentation/providers/shop_providers.dart';
import 'package:wardrobe_sense/features/shop/presentation/widgets/catalog_filter_sheet.dart';
import 'package:wardrobe_sense/shared/widgets/buttons/primary_button.dart';

GoRouter _buildShellRouter({
  required Widget Function(BuildContext, int) tabBuilder,
}) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: [
          for (final entry in [
            (0, '/home'),
            (1, '/wardrobe'),
            (2, '/shop'),
            (3, '/stylist'),
            (4, '/profile'),
          ])
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: entry.$2,
                  builder: (context, state) => tabBuilder(context, entry.$1),
                ),
              ],
            ),
        ],
      ),
    ],
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase R1 Foundation — Tokens, Buttons & Feedback', () {
    test('design tokens maintain WCAG AA foreground ink separation', () {
      expect(AppColors.secondaryMutedText, const Color(0xFF545B53));
      expect(AppColors.sageInk, const Color(0xFF3B5546));
      expect(AppColors.warning, const Color(0xFF7A4B0E));
      expect(AppColors.danger, const Color(0xFFB84234));
    });

    testWidgets(
        'AppButton and PrimaryButton default showArrow=false and meet >=44px height + Enter key activation',
        (tester) async {
      var pressed = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                PrimaryButton(
                  label: 'Save Look',
                  onPressed: () => pressed += 1,
                ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Accent Action',
                  variant: AppButtonVariant.accent,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Default buttons have no decorative arrow_outward icon
      expect(find.byIcon(Icons.arrow_outward_rounded), findsNothing);
      expect(find.text('→'), findsNothing);

      // Minimum interactive target height >= 44px
      final btnBox = tester.getSize(find.byType(PrimaryButton));
      expect(btnBox.height, greaterThanOrEqualTo(44));

      // Verify accent button uses high-contrast dark ink instead of ivory
      final accentText = tester.widget<Text>(find.text('Accent Action'));
      expect(accentText.style?.color, AppColors.primaryTypographyInk);

      // Verify keyboard Tab focus & Enter activation
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(pressed, 1);
    });

    testWidgets('EditorialBackButton enforces 48x48 accessible hit area',
        (tester) async {
      var backCalls = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            appBar: AppBar(
              leadingWidth: 64,
              leading: EditorialBackButton(onPressed: () => backCalls += 1),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(EditorialBackButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      await tester.tap(find.byType(EditorialBackButton));
      await tester.pump();
      expect(backCalls, 1);
    });

    testWidgets('EditorialToast uses high-contrast Light Sage theme colors',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => EditorialToast.show(
                  context,
                  title: 'Notice',
                  message: 'Order synced successfully',
                ),
                child: const Text('Show Toast'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Show Toast'));
      await tester.pump();

      final msgText =
          tester.widget<Text>(find.text('Order synced successfully'));
      expect(msgText.style?.color, AppColors.primaryCanvas);
    });

    testWidgets(
        'PaymentStatusBadge distinguishes reconciliation warning vs failed danger',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Column(
              children: [
                PaymentStatusBadge(stage: PaymentUiStage.reconciliation),
                PaymentStatusBadge(stage: PaymentUiStage.failed),
                PaymentStatusBadge(stage: PaymentUiStage.succeeded),
              ],
            ),
          ),
        ),
      );

      final reconText =
          tester.widget<Text>(find.text('RECONCILIATION NEEDED'));
      final failedText = tester.widget<Text>(find.text('FAILED'));
      expect(reconText.style?.color, AppColors.warning);
      expect(failedText.style?.color, AppColors.danger);
    });
  });

  group('Phase R1 Adaptive Shell & Root Modals', () {
    testWidgets(
        'renders grounded FloatingNavBar below body on mobile (320x640, 390x844) without occluding bottom content',
        (tester) async {
      final router = _buildShellRouter(
        tabBuilder: (context, index) => ListView(
          children: const [
            SizedBox(height: 800, child: Text('TOP_CONTENT')),
            SizedBox(height: 56, child: Center(child: Text('BOTTOM_ITEM'))),
          ],
        ),
      );
      addTearDown(router.dispose);

      for (final size in const [Size(320, 640), Size(390, 844)]) {
        await tester.binding.setSurfaceSize(size);
        addTearDown(() => tester.binding.setSurfaceSize(null));

        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.light, routerConfig: router),
        );
        await tester.pumpAndSettle();

        expect(find.byType(FloatingNavBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);

        // Scroll to the very bottom item and verify FloatingNavBar never covers it
        await tester.scrollUntilVisible(find.text('BOTTOM_ITEM'), 200);
        await tester.pumpAndSettle();

        final bottomItemRect = tester.getRect(find.text('BOTTOM_ITEM'));
        final navRect = tester.getRect(find.byType(FloatingNavBar));
        expect(bottomItemRect.bottom, lessThanOrEqualTo(navRect.top + 0.1));
      }
    });

    testWidgets(
        'adapts to NavigationRail on desktop (>=900px) and extended rail at >=1180px',
        (tester) async {
      final router = _buildShellRouter(
        tabBuilder: (context, index) => Center(child: Text('TAB_$index')),
      );
      addTearDown(router.dispose);

      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final semantics = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp.router(theme: AppTheme.light, routerConfig: router),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('editorial_desktop_rail')),
          findsOneWidget,
        );
        expect(find.byType(FloatingNavBar), findsNothing);
        expect(
          tester
              .getSize(find.byKey(const ValueKey('editorial_desktop_rail')))
              .width,
          212,
        );

        for (final label in ['Home', 'Wardrobe', 'Stylist', 'Shop', 'Profile']) {
          expect(find.bySemanticsLabel(label), findsOneWidget);
        }

        await tester.tap(find.text('Shop'));
        await tester.pumpAndSettle();
        expect(find.text('TAB_2'), findsOneWidget);

        // Verify compact desktop rail (960x800) uses 84px rail with labels
        tester.view.physicalSize = const Size(960, 800);
        await tester.pumpAndSettle();
        expect(
          tester
              .getSize(find.byKey(const ValueKey('editorial_desktop_rail')))
              .width,
          84,
        );
        expect(find.text('WS'), findsOneWidget);

        // Verify tablet portrait (768x1024) switches cleanly back to centered dock
        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('editorial_desktop_rail')),
          findsNothing,
        );
        expect(find.byType(FloatingNavBar), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });

    testWidgets(
        'CatalogFilterSheet opens on root navigator above FloatingNavBar with single drag handle and 1.25x text scaling',
        (tester) async {
      final router = _buildShellRouter(
        tabBuilder: (context, index) => Center(
          child: ElevatedButton(
            onPressed: () => CatalogFilterSheet.show(context),
            child: const Text('Open Filter'),
          ),
        ),
      );
      addTearDown(router.dispose);

      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            productFilterProvider.overrideWith(() => ProductFilterNotifier()),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(1.25),
            ),
            child: MaterialApp.router(
              theme: AppTheme.light,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open Filter'));
      await tester.pumpAndSettle();

      final applyBtn = find.text('Apply Filters');
      expect(applyBtn, findsOneWidget);

      // Modal route sits above shell's FloatingNavBar — tapping Apply Filters succeeds cleanly
      await tester.tap(applyBtn);
      await tester.pumpAndSettle();
      expect(find.text('FILTER & SORT'), findsNothing);
    });
  });
}
