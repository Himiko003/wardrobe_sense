import 'package:flutter/material.dart';

/// Supported languages in Wardrobe Sense with native and atelier metadata.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.sublabel,
    required this.flagEmoji,
  });

  final String code;
  final String name;
  final String nativeName;
  final String sublabel;
  final String flagEmoji;

  Locale get locale => Locale(code);

  static const List<AppLanguage> supportedLanguages = [
    AppLanguage(
      code: 'en',
      name: 'English',
      nativeName: 'English',
      sublabel: 'Global Atelier & Archival System',
      flagEmoji: '🌐',
    ),
    AppLanguage(
      code: 'id',
      name: 'Indonesian',
      nativeName: 'Bahasa Indonesia',
      sublabel: 'Kurasi Mode, Gaya & Lemari Pribadi',
      flagEmoji: '🇮🇩',
    ),
    AppLanguage(
      code: 'fr',
      name: 'French',
      nativeName: 'Français',
      sublabel: 'Haute Couture & Élégance Parisienne',
      flagEmoji: '🇫🇷',
    ),
    AppLanguage(
      code: 'ja',
      name: 'Japanese',
      nativeName: '日本語',
      sublabel: '東京ストリート＆ミニマリズム',
      flagEmoji: '🇯🇵',
    ),
    AppLanguage(
      code: 'es',
      name: 'Spanish',
      nativeName: 'Español',
      sublabel: 'Moda Contemporánea y Estilo',
      flagEmoji: '🇪🇸',
    ),
  ];

  static AppLanguage fromCode(String code) {
    return supportedLanguages.firstWhere(
      (lang) => lang.code.toLowerCase() == code.toLowerCase(),
      orElse: () => supportedLanguages.first,
    );
  }

  static AppLanguage fromLocale(Locale locale) {
    return fromCode(locale.languageCode);
  }
}

