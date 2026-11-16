import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';
import 'app_language.dart';

/// Manages and persists the active application [Locale].
class LocaleController extends Notifier<Locale> {
  @override
  Locale build() {
    // Default to platform locale if supported, otherwise English.
    final deviceLocale = ui.PlatformDispatcher.instance.locale;
    final defaultCode = AppLanguage.supportedLanguages
            .any((l) => l.code == deviceLocale.languageCode)
        ? deviceLocale.languageCode
        : 'en';

    // Asynchronously load user-persisted language
    _loadPersistedLocale();

    return Locale(defaultCode);
  }

  Future<void> _loadPersistedLocale() async {
    try {
      final storage = ref.read(tokenStorageProvider);
      final storedCode = await storage.getLanguageCode();
      if (storedCode != null && storedCode.isNotEmpty) {
        final matched = AppLanguage.fromCode(storedCode);
        state = matched.locale;
      }
    } catch (_) {
      // Keep initial default if storage read fails
    }
  }

  Future<void> setLocale(Locale newLocale) async {
    state = newLocale;
    try {
      final storage = ref.read(tokenStorageProvider);
      await storage.setLanguageCode(newLocale.languageCode);
      await storage.setHasChosenLanguage(true);
    } catch (_) {
      // Non-fatal
    }
  }

  Future<void> setLanguageCode(String code) async {
    final language = AppLanguage.fromCode(code);
    await setLocale(language.locale);
  }

  Future<bool> hasChosenLanguage() async {
    try {
      final storage = ref.read(tokenStorageProvider);
      return await storage.hasChosenLanguage();
    } catch (_) {
      return false;
    }
  }
}

final localeControllerProvider =
    NotifierProvider<LocaleController, Locale>(LocaleController.new);

/// Provider checking whether the user has explicitly selected a language before.
final hasChosenLanguageProvider = FutureProvider<bool>((ref) async {
  final storage = ref.watch(tokenStorageProvider);
  return storage.hasChosenLanguage();
});

