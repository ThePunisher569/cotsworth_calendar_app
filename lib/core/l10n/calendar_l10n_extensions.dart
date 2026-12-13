import 'package:intl/intl.dart';

import '../../features/settings/domain/entities/app_settings.dart';
import '../../l10n/app_localizations.dart';
import '../calendar_engine/cotsworth_date.dart';
import '../calendar_engine/cotsworth_month.dart';
import 'numeral_formatter.dart';

/// Presentation-layer localization extensions keeping [core/calendar_engine]
/// strictly pure Dart with zero Flutter/l10n imports.
extension CotsworthMonthL10n on CotsworthMonth {
  String localizedFullName(AppLocalizations l10n, {String? customSolName}) {
    if (isSol && customSolName != null && customSolName.trim().isNotEmpty) {
      return customSolName.trim();
    }
    return switch (this) {
      CotsworthMonth.january => l10n.monthJan,
      CotsworthMonth.february => l10n.monthFeb,
      CotsworthMonth.march => l10n.monthMar,
      CotsworthMonth.april => l10n.monthApr,
      CotsworthMonth.may => l10n.monthMay,
      CotsworthMonth.june => l10n.monthJun,
      CotsworthMonth.sol => l10n.monthSol,
      CotsworthMonth.july => l10n.monthJul,
      CotsworthMonth.august => l10n.monthAug,
      CotsworthMonth.september => l10n.monthSep,
      CotsworthMonth.october => l10n.monthOct,
      CotsworthMonth.november => l10n.monthNov,
      CotsworthMonth.december => l10n.monthDec,
    };
  }

  String localizedShortName(AppLocalizations l10n, {String? customSolName}) {
    if (isSol && customSolName != null && customSolName.trim().isNotEmpty) {
      return customSolName.trim();
    }
    return switch (this) {
      CotsworthMonth.january => l10n.monthJanShort,
      CotsworthMonth.february => l10n.monthFebShort,
      CotsworthMonth.march => l10n.monthMarShort,
      CotsworthMonth.april => l10n.monthAprShort,
      CotsworthMonth.may => l10n.monthMayShort,
      CotsworthMonth.june => l10n.monthJunShort,
      CotsworthMonth.sol => l10n.monthSolShort,
      CotsworthMonth.july => l10n.monthJulShort,
      CotsworthMonth.august => l10n.monthAugShort,
      CotsworthMonth.september => l10n.monthSepShort,
      CotsworthMonth.october => l10n.monthOctShort,
      CotsworthMonth.november => l10n.monthNovShort,
      CotsworthMonth.december => l10n.monthDecShort,
    };
  }
}

extension NaturalCyclePhaseL10n on NaturalCyclePhase {
  String localizedTitle(AppLocalizations l10n) => switch (this) {
    NaturalCyclePhase.week1Renewal => l10n.cycleWeek1Title,
    NaturalCyclePhase.week2Rise => l10n.cycleWeek2Title,
    NaturalCyclePhase.week3Peak => l10n.cycleWeek3Title,
    NaturalCyclePhase.week4Rest => l10n.cycleWeek4Title,
  };
}

extension CotsworthDateL10n on CotsworthDate {
  static List<String> weekdayInitials(AppLocalizations l10n) => [
    l10n.weekdaySunInitial,
    l10n.weekdayMonInitial,
    l10n.weekdayTueInitial,
    l10n.weekdayWedInitial,
    l10n.weekdayThuInitial,
    l10n.weekdayFriInitial,
    l10n.weekdaySatInitial,
  ];

  static String weekdayShortByIndex(int weekdayIndex, AppLocalizations l10n) =>
      switch (weekdayIndex) {
        0 => l10n.weekdaySunShort,
        1 => l10n.weekdayMonShort,
        2 => l10n.weekdayTueShort,
        3 => l10n.weekdayWedShort,
        4 => l10n.weekdayThuShort,
        5 => l10n.weekdayFriShort,
        _ => l10n.weekdaySatShort,
      };

  static String weekdayFullByIndex(int weekdayIndex, AppLocalizations l10n) =>
      switch (weekdayIndex) {
        0 => l10n.weekdaySunFull,
        1 => l10n.weekdayMonFull,
        2 => l10n.weekdayTueFull,
        3 => l10n.weekdayWedFull,
        4 => l10n.weekdayThuFull,
        5 => l10n.weekdayFriFull,
        _ => l10n.weekdaySatFull,
      };

  String localizedFullDate(
    AppLocalizations l10n, {
    String? customSolName,
    AppLocaleCode localeCode = AppLocaleCode.en,
    NumeralScript script = NumeralScript.western,
  }) {
    final yearStr = NumeralFormatter.formatInt(
      year,
      localeCode: localeCode,
      script: script,
    );
    return switch (this) {
      RegularCotsworthDate(:final month, :final day) =>
        '${month.localizedFullName(l10n, customSolName: customSolName)} '
            '${NumeralFormatter.formatInt(day, localeCode: localeCode, script: script)}, $yearStr',
      LeapDay() => '${l10n.leapDay}, $yearStr',
      YearDay() => '${l10n.yearDay}, $yearStr',
    };
  }

  String localizedWithWeekday(
    AppLocalizations l10n, {
    String? customSolName,
    AppLocaleCode localeCode = AppLocaleCode.en,
    NumeralScript script = NumeralScript.western,
  }) {
    final base = localizedFullDate(
      l10n,
      customSolName: customSolName,
      localeCode: localeCode,
      script: script,
    );
    return switch (this) {
      RegularCotsworthDate(:final weekdayIndex) =>
        '${weekdayFullByIndex(weekdayIndex, l10n)}, $base',
      LeapDay() || YearDay() => base,
    };
  }

  /// Compact weekday + short month date label (`Wed, Nov 25, 2026`) suited
  /// for the sticky mobile bottom bar alongside Gregorian `EEE, MMM d, y`.
  String localizedShortWithWeekday(
    AppLocalizations l10n, {
    String? customSolName,
    AppLocaleCode localeCode = AppLocaleCode.en,
    NumeralScript script = NumeralScript.western,
  }) {
    final yearStr = NumeralFormatter.formatInt(
      year,
      localeCode: localeCode,
      script: script,
    );
    return switch (this) {
      RegularCotsworthDate(:final month, :final day, :final weekdayIndex) =>
        '${weekdayShortByIndex(weekdayIndex, l10n)}, '
            '${month.localizedShortName(l10n, customSolName: customSolName)} '
            '${NumeralFormatter.formatInt(day, localeCode: localeCode, script: script)}, $yearStr',
      LeapDay() => '${l10n.leapDay}, $yearStr',
      YearDay() => '${l10n.yearDay}, $yearStr',
    };
  }

  String localizedCycleLabel(AppLocalizations l10n) => switch (this) {
    RegularCotsworthDate(:final cyclePhase) => cyclePhase.localizedTitle(l10n),
    LeapDay() || YearDay() => l10n.cycleIntercalaryLabel,
  };

  /// Formats an equivalent Gregorian date cleanly in the active locale + script.
  static String formatGregorian(
    DateTime gregorian, {
    required AppLocaleCode localeCode,
    required NumeralScript script,
    String pattern = 'EEEE, MMMM d, y',
  }) {
    final formatted = DateFormat(pattern, localeCode.code).format(gregorian);
    return NumeralFormatter.format(
      formatted,
      localeCode: localeCode,
      script: script,
    );
  }
}
