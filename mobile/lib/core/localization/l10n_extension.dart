import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// Convenient extension for accessing localized strings from any [BuildContext].
extension AppLocalizationsX on BuildContext {
  /// Returns the nearest [AppLocalizations] instance, or falls back to
  /// English localizations if none is found in the current context
  /// (e.g. in isolated widget tests).
  AppLocalizations get l10n {
    return AppLocalizations.of(this) ?? lookupAppLocalizations(const Locale('en'));
  }
}

