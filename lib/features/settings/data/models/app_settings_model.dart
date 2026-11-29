import '../../domain/entities/app_settings.dart';

/// Serialization model separating cloud-synced preferences from device-local
/// preferences so platform hardware settings never leak across devices.
class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    super.themeModePref,
    super.palettePreset,
    super.localeCode,
    super.numeralScript,
    super.showGregorianSubtitles,
    super.use24HourFormat,
    super.dateShareFormat,
    super.showIndianFestivalsAndPurnima,
    super.celebrateIntercalaryDays,
    super.customSolLabel,
    super.locationMode,
    super.manualCity,
    super.temperatureUnit,
    super.lunarHemisphere,
    super.groupCycleWeeks,
    super.trackerDefaultLeadMinutes,
    super.preserveStreakOnIntercalary,
    super.enableAiFeatures,
    super.preferOnDeviceAi,
    super.defaultReminderOffset,
    super.dailyCotsworthDigest,
    super.specialDayAlerts,
    super.gridDensity,
    super.reduceMotion,
    super.hapticsEnabled,
    super.swipeSensitivity,
    super.enableWebHoverPreviews,
    super.enableSideInspectorPanel,
    super.useMaterialYou,
    super.widgetThemeStyle,
    super.showWidgetGregorianSubtitle,
    super.showBadgeCount,
  });

  factory AppSettingsModel.fromEntity(AppSettings s) => AppSettingsModel(
    themeModePref: s.themeModePref,
    palettePreset: s.palettePreset,
    localeCode: s.localeCode,
    numeralScript: s.numeralScript,
    showGregorianSubtitles: s.showGregorianSubtitles,
    use24HourFormat: s.use24HourFormat,
    dateShareFormat: s.dateShareFormat,
    showIndianFestivalsAndPurnima: s.showIndianFestivalsAndPurnima,
    celebrateIntercalaryDays: s.celebrateIntercalaryDays,
    customSolLabel: s.customSolLabel,
    locationMode: s.locationMode,
    manualCity: s.manualCity,
    temperatureUnit: s.temperatureUnit,
    lunarHemisphere: s.lunarHemisphere,
    groupCycleWeeks: s.groupCycleWeeks,
    trackerDefaultLeadMinutes: s.trackerDefaultLeadMinutes,
    preserveStreakOnIntercalary: s.preserveStreakOnIntercalary,
    enableAiFeatures: s.enableAiFeatures,
    preferOnDeviceAi: s.preferOnDeviceAi,
    defaultReminderOffset: s.defaultReminderOffset,
    dailyCotsworthDigest: s.dailyCotsworthDigest,
    specialDayAlerts: s.specialDayAlerts,
    gridDensity: s.gridDensity,
    reduceMotion: s.reduceMotion,
    hapticsEnabled: s.hapticsEnabled,
    swipeSensitivity: s.swipeSensitivity,
    enableWebHoverPreviews: s.enableWebHoverPreviews,
    enableSideInspectorPanel: s.enableSideInspectorPanel,
    useMaterialYou: s.useMaterialYou,
    widgetThemeStyle: s.widgetThemeStyle,
    showWidgetGregorianSubtitle: s.showWidgetGregorianSubtitle,
    showBadgeCount: s.showBadgeCount,
  );

  /// Only cloud-synced preferences persisted under `users/{uid}/settings/preferences`.
  Map<String, dynamic> toCloudMap() => {
    'themeModePref': themeModePref.name,
    'palettePreset': palettePreset.name,
    'localeCode': localeCode.name,
    'numeralScript': numeralScript.name,
    'showGregorianSubtitles': showGregorianSubtitles,
    'use24HourFormat': use24HourFormat,
    'dateShareFormat': dateShareFormat.name,
    'showIndianFestivalsAndPurnima': showIndianFestivalsAndPurnima,
    'celebrateIntercalaryDays': celebrateIntercalaryDays,
    'customSolLabel': customSolLabel,
    'locationMode': locationMode.name,
    'manualCity': manualCity,
    'temperatureUnit': temperatureUnit.name,
    'lunarHemisphere': lunarHemisphere.name,
    'groupCycleWeeks': groupCycleWeeks,
    'trackerDefaultLeadMinutes': trackerDefaultLeadMinutes,
    'preserveStreakOnIntercalary': preserveStreakOnIntercalary,
    'enableAiFeatures': enableAiFeatures,
    'preferOnDeviceAi': preferOnDeviceAi,
    'defaultReminderOffset': defaultReminderOffset.name,
    'dailyCotsworthDigest': dailyCotsworthDigest,
    'specialDayAlerts': specialDayAlerts,
  };

  /// Full device-local map stored in SharedPreferences (cloud cache fallback + hardware prefs).
  Map<String, dynamic> toLocalMap() => {
    ...toCloudMap(),
    'gridDensity': gridDensity.name,
    'reduceMotion': reduceMotion,
    'hapticsEnabled': hapticsEnabled,
    'swipeSensitivity': swipeSensitivity,
    'enableWebHoverPreviews': enableWebHoverPreviews,
    'enableSideInspectorPanel': enableSideInspectorPanel,
    'useMaterialYou': useMaterialYou,
    'widgetThemeStyle': widgetThemeStyle.name,
    'showWidgetGregorianSubtitle': showWidgetGregorianSubtitle,
    'showBadgeCount': showBadgeCount,
  };

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? raw,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return fallback;
  }

  static bool _bool(Object? raw, bool fallback) => raw is bool ? raw : fallback;

  static int _int(Object? raw, int fallback) => raw is int ? raw : fallback;

  static double _double(Object? raw, double fallback) =>
      raw is num ? raw.toDouble() : fallback;

  factory AppSettingsModel.fromMaps({
    Map<String, dynamic>? local,
    Map<String, dynamic>? cloud,
  }) {
    final l = local ?? const <String, dynamic>{};
    final c = <String, dynamic>{...?local, ...?cloud};

    return AppSettingsModel(
      themeModePref: _enumByName(
        AppThemePreference.values,
        c['themeModePref'],
        AppThemePreference.autoDaylight,
      ),
      palettePreset: _enumByName(
        AppPalettePreset.values,
        c['palettePreset'],
        AppPalettePreset.crimsonHybrid,
      ),
      localeCode: _enumByName(
        AppLocaleCode.values,
        c['localeCode'],
        AppLocaleCode.en,
      ),
      numeralScript: _enumByName(
        NumeralScript.values,
        c['numeralScript'],
        NumeralScript.western,
      ),
      showGregorianSubtitles: _bool(c['showGregorianSubtitles'], true),
      use24HourFormat: _bool(c['use24HourFormat'], false),
      dateShareFormat: _enumByName(
        DateShareFormat.values,
        c['dateShareFormat'],
        DateShareFormat.fullCard,
      ),
      showIndianFestivalsAndPurnima: _bool(
        c['showIndianFestivalsAndPurnima'],
        true,
      ),
      celebrateIntercalaryDays: _bool(c['celebrateIntercalaryDays'], true),
      customSolLabel: (c['customSolLabel'] as String?) ?? '',
      locationMode: _enumByName(
        SkyLocationMode.values,
        c['locationMode'],
        SkyLocationMode.gps,
      ),
      manualCity: (c['manualCity'] as String?) ?? '',
      temperatureUnit: _enumByName(
        TemperatureUnit.values,
        c['temperatureUnit'],
        TemperatureUnit.celsius,
      ),
      lunarHemisphere: _enumByName(
        LunarHemisphere.values,
        c['lunarHemisphere'],
        LunarHemisphere.auto,
      ),
      groupCycleWeeks: _bool(c['groupCycleWeeks'], true),
      trackerDefaultLeadMinutes: _int(c['trackerDefaultLeadMinutes'], 30),
      preserveStreakOnIntercalary: _bool(
        c['preserveStreakOnIntercalary'],
        true,
      ),
      enableAiFeatures: _bool(c['enableAiFeatures'], true),
      preferOnDeviceAi: _bool(c['preferOnDeviceAi'], true),
      defaultReminderOffset: _enumByName(
        EventReminderOffset.values,
        c['defaultReminderOffset'],
        EventReminderOffset.min30,
      ),
      dailyCotsworthDigest: _bool(c['dailyCotsworthDigest'], false),
      specialDayAlerts: _bool(c['specialDayAlerts'], true),
      // Device-local always read strictly from `local` map
      gridDensity: _enumByName(
        CalendarGridDensity.values,
        l['gridDensity'],
        CalendarGridDensity.compact,
      ),
      reduceMotion: _bool(l['reduceMotion'], false),
      hapticsEnabled: _bool(l['hapticsEnabled'], true),
      swipeSensitivity: _double(l['swipeSensitivity'], 1.0).clamp(0.5, 2.0),
      enableWebHoverPreviews: _bool(l['enableWebHoverPreviews'], true),
      enableSideInspectorPanel: _bool(l['enableSideInspectorPanel'], true),
      useMaterialYou: _bool(l['useMaterialYou'], false),
      widgetThemeStyle: _enumByName(
        WidgetThemeStyle.values,
        l['widgetThemeStyle'],
        WidgetThemeStyle.matchApp,
      ),
      showWidgetGregorianSubtitle: _bool(
        l['showWidgetGregorianSubtitle'],
        true,
      ),
      showBadgeCount: _bool(l['showBadgeCount'], true),
    );
  }
}
