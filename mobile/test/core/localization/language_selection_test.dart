import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wardrobe_sense/core/localization/app_language.dart';
import 'package:wardrobe_sense/core/localization/locale_controller.dart';
import 'package:wardrobe_sense/core/localization/widgets/language_selection_sheet.dart';
import 'package:wardrobe_sense/core/localization/widgets/language_selector_button.dart';
import 'package:wardrobe_sense/l10n/app_localizations.dart';

void main() {
  test('AppLanguage contains expected supported languages', () {
    expect(AppLanguage.supportedLanguages.length, equals(5));
    expect(AppLanguage.fromCode('id').nativeName, equals('Bahasa Indonesia'));
    expect(AppLanguage.fromCode('en').nativeName, equals('English'));
    expect(AppLanguage.fromCode('fr').nativeName, equals('Français'));
    expect(AppLanguage.fromCode('ja').nativeName, equals('日本語'));
    expect(AppLanguage.fromCode('es').nativeName, equals('Español'));
  });

  testWidgets('LanguageSelectorButton displays active language code and opens sheet',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Center(
              child: LanguageSelectorButton(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LanguageSelectorButton), findsOneWidget);

    // Tap selector to open sheet
    await tester.tap(find.byType(LanguageSelectorButton));
    await tester.pumpAndSettle();

    expect(find.text('Choose Language'), findsOneWidget);
    expect(find.text('Bahasa Indonesia'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('日本語'), findsOneWidget);
  });

  testWidgets('Tapping a language in LanguageSelectionSheet updates locale',
      (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: Consumer(
          builder: (context, ref, _) {
            final locale = ref.watch(localeControllerProvider);

            return MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Builder(
                builder: (ctx) => Scaffold(
                  body: Center(
                    child: ElevatedButton(
                      onPressed: () => LanguageSelectionSheet.show(ctx),
                      child: Text('Current: ${locale.languageCode}'),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Current: en'), findsOneWidget);

    // Open sheet
    await tester.tap(find.text('Current: en'));
    await tester.pumpAndSettle();

    // Select Bahasa Indonesia
    await tester.tap(find.text('Bahasa Indonesia'));
    await tester.pumpAndSettle();

    // Verify locale changed to 'id'
    expect(container.read(localeControllerProvider).languageCode, equals('id'));
    expect(find.text('Current: id'), findsOneWidget);
  });
}

