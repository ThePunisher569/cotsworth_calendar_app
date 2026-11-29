import 'dart:ui' show Locale;

import 'package:equatable/equatable.dart';

/// User-selectable theme resolution strategy.
enum AppThemePreference {
  autoDaylight('Auto Daylight'),
  system('System'),
  light('Light'),
  dark('Dark');

  const AppThemePreference(this.label);
  final String label;
}

/// Curated cross-platform theme presets matching the Cotsworth visual system.
enum AppPalettePreset {
  crimsonHybrid(
    'Crimson Hybrid',
    'Signature high-contrast dark & red gradient',
  ),
  lunarIndigo('Lunar Indigo', 'Deep cobalt night sky with silver glow'),
  solarAmber('Solar Amber', 'Warm golden solstice & terracotta highlights'),
  forestEmerald('Forest Emerald', 'Botanical slate & vibrant emerald clarity'),
  oledMonochrome('OLED Monochrome', 'Pure black ink surfaces & crisp silver');

  const AppPalettePreset(this.label, this.subtitle);
  final String label;
  final String subtitle;
}

/// Supported UI & numeral localization options including RTL languages.
enum AppLocaleCode {
  en('en', 'English', false),
  mr('mr', 'मराठी (Marathi)', false),
  ur('ur', 'اردو (Urdu)', true),
  ar('ar', 'العربية (Arabic)', true),
  fr('fr', 'Français', false),
  pt('pt', 'Português', false),
  zh('zh', '中文 (Chinese)', false);

  const AppLocaleCode(this.code, this.displayName, this.isRtl);
  final String code;
  final String displayName;
  final bool isRtl;

  Locale get toLocale => Locale(code);
}

enum NumeralScript {
  western('Western (1–28)'),
  localeNative('Locale-Native');

  const NumeralScript(this.label);
  final String label;
}

enum DateShareFormat {
  compact('Compact'),
  fullCard('Full Formatted Card');

  const DateShareFormat(this.label);
  final String label;
}

enum SkyLocationMode {
  gps('Automatic GPS'),
  manualCity('Manual City');

  const SkyLocationMode(this.label);
  final String label;
}

enum TemperatureUnit {
  celsius('°C'),
  fahrenheit('°F');

  const TemperatureUnit(this.symbol);
  final String symbol;
}

enum LunarHemisphere {
  auto('Auto'),
  northern('Northern'),
  southern('Southern');

  const LunarHemisphere(this.label);
  final String label;
}

enum CalendarGridDensity {
  compact('Compact'),
  spacious('Spacious');

  const CalendarGridDensity(this.label);
  final String label;
}

enum EventReminderOffset {
  none('None', 0),
  min10('10 min', 10),
  min30('30 min', 30),
  hour1('1 hour', 60),
  day1('1 day', 1440);

  const EventReminderOffset(this.label, this.minutes);
  final String label;
  final int minutes;
}

enum WidgetThemeStyle {
  matchApp('Match App'),
  darkCard('Dark Glass'),
  lightCard('Light Clean');

  const WidgetThemeStyle(this.label);
  final String label;
}

/// Immutable domain entity holding both cloud-synced user preferences and
/// device-local preferences for the Cotsworth Calendar app.
class AppSettings extends Equatable {
  const AppSettings({
    // Cloud-synced preferences
    this.themeModePref = AppThemePreference.autoDaylight,
    this.palettePreset = AppPalettePreset.crimsonHybrid,
    this.localeCode = AppLocaleCode.en,
    this.numeralScript = NumeralScript.western,
    this.showGregorianSubtitles = true,
    this.use24HourFormat = false,
    this.dateShareFormat = DateShareFormat.fullCard,
    this.showIndianFestivalsAndPurnima = true,
    this.celebrateIntercalaryDays = true,
    this.customSolLabel = '',
    this.locationMode = SkyLocationMode.gps,
    this.manualCity = '',
    this.temperatureUnit = TemperatureUnit.celsius,
    this.lunarHemisphere = LunarHemisphere.auto,
    this.groupCycleWeeks = true,
    this.trackerDefaultLeadMinutes = 30,
    this.preserveStreakOnIntercalary = true,
    this.enableAiFeatures = true,
    this.preferOnDeviceAi = true,
    this.defaultReminderOffset = EventReminderOffset.min30,
    this.dailyCotsworthDigest = false,
    this.specialDayAlerts = true,
    // Device-local preferences (SharedPreferences only)
    this.gridDensity = CalendarGridDensity.compact,
    this.reduceMotion = false,
    this.hapticsEnabled = true,
    this.swipeSensitivity = 1.0,
    this.enableWebHoverPreviews = true,
    this.enableSideInspectorPanel = true,
    this.useMaterialYou = false,
    this.widgetThemeStyle = WidgetThemeStyle.matchApp,
    this.showWidgetGregorianSubtitle = true,
    this.showBadgeCount = true,
  });

  final AppThemePreference themeModePref;
  final AppPalettePreset palettePreset;
  final AppLocaleCode localeCode;
  final NumeralScript numeralScript;
  final bool showGregorianSubtitles;
  final bool use24HourFormat;
  final DateShareFormat dateShareFormat;
  final bool showIndianFestivalsAndPurnima;
  final bool celebrateIntercalaryDays;
  final String customSolLabel;
  final SkyLocationMode locationMode;
  final String manualCity;
  final TemperatureUnit temperatureUnit;
  final LunarHemisphere lunarHemisphere;
  final bool groupCycleWeeks;
  final int trackerDefaultLeadMinutes;
  final bool preserveStreakOnIntercalary;
  final bool enableAiFeatures;
  final bool preferOnDeviceAi;
  final EventReminderOffset defaultReminderOffset;
  final bool dailyCotsworthDigest;
  final bool specialDayAlerts;

  // Device-local
  final CalendarGridDensity gridDensity;
  final bool reduceMotion;
  final bool hapticsEnabled;
  final double swipeSensitivity;
  final bool enableWebHoverPreviews;
  final bool enableSideInspectorPanel;
  final bool useMaterialYou;
  final WidgetThemeStyle widgetThemeStyle;
  final bool showWidgetGregorianSubtitle;
  final bool showBadgeCount;

  Locale get locale => localeCode.toLocale;
  bool get isRtl => localeCode.isRtl;

  String get resolvedSolLabel {
    final trimmed = customSolLabel.trim();
    return trimmed.isEmpty ? 'Sol' : trimmed;
  }

  /// Formats ASCII digits (`0-9`) in [input] into locale-native numerals when
  /// [numeralScript] is [NumeralScript.localeNative].
  String formatDigits(String input) {
    if (numeralScript == NumeralScript.western) return input;
    final List<String>? digits = switch (localeCode) {
      AppLocaleCode.mr => const [
        '०',
        '१',
        '२',
        '३',
        '४',
        '५',
        '६',
        '७',
        '८',
        '९',
      ],
      AppLocaleCode.ur => const [
        '۰',
        '۱',
        '۲',
        '۳',
        '۴',
        '۵',
        '۶',
        '۷',
        '۸',
        '۹',
      ],
      AppLocaleCode.ar => const [
        '٠',
        '١',
        '٢',
        '٣',
        '٤',
        '٥',
        '٦',
        '٧',
        '٨',
        '٩',
      ],
      _ => null,
    };
    if (digits == null) return input;
    final buf = StringBuffer();
    for (final code in input.runes) {
      if (code >= 48 && code <= 57) {
        buf.write(digits[code - 48]);
      } else {
        buf.writeCharCode(code);
      }
    }
    return buf.toString();
  }

  String formatTemperature(double celsius) {
    if (temperatureUnit == TemperatureUnit.fahrenheit) {
      final f = (celsius * 9 / 5) + 32;
      return '${f.round()}°F';
    }
    return '${celsius.round()}°C';
  }

  AppSettings copyWith({
    AppThemePreference? themeModePref,
    AppPalettePreset? palettePreset,
    AppLocaleCode? localeCode,
    NumeralScript? numeralScript,
    bool? showGregorianSubtitles,
    bool? use24HourFormat,
    DateShareFormat? dateShareFormat,
    bool? showIndianFestivalsAndPurnima,
    bool? celebrateIntercalaryDays,
    String? customSolLabel,
    SkyLocationMode? locationMode,
    String? manualCity,
    TemperatureUnit? temperatureUnit,
    LunarHemisphere? lunarHemisphere,
    bool? groupCycleWeeks,
    int? trackerDefaultLeadMinutes,
    bool? preserveStreakOnIntercalary,
    bool? enableAiFeatures,
    bool? preferOnDeviceAi,
    EventReminderOffset? defaultReminderOffset,
    bool? dailyCotsworthDigest,
    bool? specialDayAlerts,
    CalendarGridDensity? gridDensity,
    bool? reduceMotion,
    bool? hapticsEnabled,
    double? swipeSensitivity,
    bool? enableWebHoverPreviews,
    bool? enableSideInspectorPanel,
    bool? useMaterialYou,
    WidgetThemeStyle? widgetThemeStyle,
    bool? showWidgetGregorianSubtitle,
    bool? showBadgeCount,
  }) {
    return AppSettings(
      themeModePref: themeModePref ?? this.themeModePref,
      palettePreset: palettePreset ?? this.palettePreset,
      localeCode: localeCode ?? this.localeCode,
      numeralScript: numeralScript ?? this.numeralScript,
      showGregorianSubtitles:
          showGregorianSubtitles ?? this.showGregorianSubtitles,
      use24HourFormat: use24HourFormat ?? this.use24HourFormat,
      dateShareFormat: dateShareFormat ?? this.dateShareFormat,
      showIndianFestivalsAndPurnima:
          showIndianFestivalsAndPurnima ?? this.showIndianFestivalsAndPurnima,
      celebrateIntercalaryDays:
          celebrateIntercalaryDays ?? this.celebrateIntercalaryDays,
      customSolLabel: customSolLabel ?? this.customSolLabel,
      locationMode: locationMode ?? this.locationMode,
      manualCity: manualCity ?? this.manualCity,
      temperatureUnit: temperatureUnit ?? this.temperatureUnit,
      lunarHemisphere: lunarHemisphere ?? this.lunarHemisphere,
      groupCycleWeeks: groupCycleWeeks ?? this.groupCycleWeeks,
      trackerDefaultLeadMinutes:
          trackerDefaultLeadMinutes ?? this.trackerDefaultLeadMinutes,
      preserveStreakOnIntercalary:
          preserveStreakOnIntercalary ?? this.preserveStreakOnIntercalary,
      enableAiFeatures: enableAiFeatures ?? this.enableAiFeatures,
      preferOnDeviceAi: preferOnDeviceAi ?? this.preferOnDeviceAi,
      defaultReminderOffset:
          defaultReminderOffset ?? this.defaultReminderOffset,
      dailyCotsworthDigest: dailyCotsworthDigest ?? this.dailyCotsworthDigest,
      specialDayAlerts: specialDayAlerts ?? this.specialDayAlerts,
      gridDensity: gridDensity ?? this.gridDensity,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      swipeSensitivity: swipeSensitivity ?? this.swipeSensitivity,
      enableWebHoverPreviews:
          enableWebHoverPreviews ?? this.enableWebHoverPreviews,
      enableSideInspectorPanel:
          enableSideInspectorPanel ?? this.enableSideInspectorPanel,
      useMaterialYou: useMaterialYou ?? this.useMaterialYou,
      widgetThemeStyle: widgetThemeStyle ?? this.widgetThemeStyle,
      showWidgetGregorianSubtitle:
          showWidgetGregorianSubtitle ?? this.showWidgetGregorianSubtitle,
      showBadgeCount: showBadgeCount ?? this.showBadgeCount,
    );
  }

  @override
  List<Object?> get props => [
    themeModePref,
    palettePreset,
    localeCode,
    numeralScript,
    showGregorianSubtitles,
    use24HourFormat,
    dateShareFormat,
    showIndianFestivalsAndPurnima,
    celebrateIntercalaryDays,
    customSolLabel,
    locationMode,
    manualCity,
    temperatureUnit,
    lunarHemisphere,
    groupCycleWeeks,
    trackerDefaultLeadMinutes,
    preserveStreakOnIntercalary,
    enableAiFeatures,
    preferOnDeviceAi,
    defaultReminderOffset,
    dailyCotsworthDigest,
    specialDayAlerts,
    gridDensity,
    reduceMotion,
    hapticsEnabled,
    swipeSensitivity,
    enableWebHoverPreviews,
    enableSideInspectorPanel,
    useMaterialYou,
    widgetThemeStyle,
    showWidgetGregorianSubtitle,
    showBadgeCount,
  ];
}
