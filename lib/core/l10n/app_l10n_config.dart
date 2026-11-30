import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Localization delegates and supported locales wired to `material_ui` and
/// `cupertino_ui` runtime delegates so all 7 locales (including `ur`, `ar`, `mr`)
/// resolve Material, Cupertino, and Widgets localizations identically.
abstract final class AppL10nConfig {
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    cupertino.GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales =
      AppLocalizations.supportedLocales;
}
