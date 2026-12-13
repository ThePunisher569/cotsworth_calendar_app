import 'cotsworth_date.dart';
import 'cotsworth_month.dart';

/// Immutable duration breakdown between two dates expressed in both
/// Gregorian calendar units and Cotsworth 28-day cycle units.
class DatePeriodBreakdown {
  const DatePeriodBreakdown({
    required this.startGregorian,
    required this.endGregorian,
    required this.isReversed,
    required this.totalDays,
    required this.gregorianYears,
    required this.gregorianMonths,
    required this.gregorianDays,
    required this.cotsworthMonths,
    required this.cotsworthWeeks,
    required this.cotsworthRemainingDays,
    required this.leapDayCount,
    required this.yearDayCount,
  });

  final DateTime startGregorian;
  final DateTime endGregorian;
  final bool isReversed;
  final int totalDays;
  final int gregorianYears;
  final int gregorianMonths;
  final int gregorianDays;
  final int cotsworthMonths;
  final int cotsworthWeeks;
  final int cotsworthRemainingDays;
  final int leapDayCount;
  final int yearDayCount;

  int get intercalaryDayCount => leapDayCount + yearDayCount;
}

/// Pure Dart conversion engine between Gregorian dates and the 13-month
/// International Fixed Calendar (Cotsworth Calendar).
///
/// All internal date arithmetic uses UTC midnight to eliminate Daylight Saving
/// Time drift across all platforms.
abstract final class CotsworthConverter {
  /// Calculates exact duration between [start] and [end] across both
  /// Gregorian (Years/Months/Days/Total Days) and Cotsworth 13×28
  /// (Months/Weeks/Days/Intercalary Days) calendars using UTC math.
  static DatePeriodBreakdown calculatePeriodDuration(
    DateTime start,
    DateTime end,
  ) {
    final a = DateTime.utc(start.year, start.month, start.day);
    final b = DateTime.utc(end.year, end.month, end.day);
    final isReversed = b.isBefore(a);
    final s = isReversed ? b : a;
    final e = isReversed ? a : b;
    final totalDays = e.difference(s).inDays;

    var monthsTotal = (e.year - s.year) * 12 + (e.month - s.month);
    var anchor = _addGregorianMonthsClamped(s, monthsTotal);
    if (anchor.isAfter(e)) {
      monthsTotal--;
      anchor = _addGregorianMonthsClamped(s, monthsTotal);
    }
    final gregYears = monthsTotal ~/ 12;
    final gregMonths = monthsTotal % 12;
    final gregDays = e.difference(anchor).inDays;

    var leapCount = 0;
    var yearDayCount = 0;
    for (var y = s.year; y <= e.year; y++) {
      if (isLeapYear(y)) {
        final ld = gregorianFromDoy(y, 169);
        final ldUtc = DateTime.utc(ld.year, ld.month, ld.day);
        if (!ldUtc.isBefore(s) && ldUtc.isBefore(e)) {
          leapCount++;
        }
      }
      final yd = gregorianFromDoy(y, daysInYear(y));
      final ydUtc = DateTime.utc(yd.year, yd.month, yd.day);
      if (!ydUtc.isBefore(s) && ydUtc.isBefore(e)) {
        yearDayCount++;
      }
    }

    final regularDays = (totalDays - leapCount - yearDayCount).clamp(
      0,
      totalDays,
    );
    final cotsMonths = regularDays ~/ 28;
    final rem = regularDays % 28;
    final cotsWeeks = rem ~/ 7;
    final cotsDays = rem % 7;

    return DatePeriodBreakdown(
      startGregorian: s,
      endGregorian: e,
      isReversed: isReversed,
      totalDays: totalDays,
      gregorianYears: gregYears,
      gregorianMonths: gregMonths,
      gregorianDays: gregDays,
      cotsworthMonths: cotsMonths,
      cotsworthWeeks: cotsWeeks,
      cotsworthRemainingDays: cotsDays,
      leapDayCount: leapCount,
      yearDayCount: yearDayCount,
    );
  }

  static DateTime _addGregorianMonthsClamped(DateTime d, int monthsToAdd) {
    final totalM = (d.year * 12 + (d.month - 1)) + monthsToAdd;
    final targetYear = totalM ~/ 12;
    final targetMonth = (totalM % 12) + 1;
    final maxDay = DateTime.utc(targetYear, targetMonth + 1, 0).day;
    final clampedDay = d.day > maxDay ? maxDay : d.day;
    return DateTime.utc(targetYear, targetMonth, clampedDay);
  }

  /// Returns `true` if [year] is a leap year under Gregorian/Cotsworth rules.
  static bool isLeapYear(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Total days in [year] (`365` in common years, `366` in leap years).
  static int daysInYear(int year) => isLeapYear(year) ? 366 : 365;

  /// Computes the 1-indexed day of year (`1..365` or `1..366`) using UTC math.
  static int dayOfYearUtc(DateTime gregorian) {
    final startOfYear = DateTime.utc(gregorian.year, 1, 1);
    final normalized = DateTime.utc(
      gregorian.year,
      gregorian.month,
      gregorian.day,
    );
    return normalized.difference(startOfYear).inDays + 1;
  }

  /// Converts a `(year, doy)` pair into a clean date-only [DateTime].
  static DateTime gregorianFromDoy(int year, int doy) {
    final maxDoy = daysInYear(year);
    if (doy < 1 || doy > maxDoy) {
      throw RangeError.range(doy, 1, maxDoy, 'doy');
    }
    final utc = DateTime.utc(year, 1, 1).add(Duration(days: doy - 1));
    return DateTime(utc.year, utc.month, utc.day);
  }

  /// Converts a Gregorian [DateTime] into its exact [CotsworthDate].
  static CotsworthDate fromGregorian(DateTime date) {
    final year = date.year;
    final doy = dayOfYearUtc(date);
    final leap = isLeapYear(year);

    if (!leap) {
      // Common year
      if (doy == 365) return YearDay(year: year);
      final m = ((doy - 1) ~/ 28) + 1;
      final d = ((doy - 1) % 28) + 1;
      return RegularCotsworthDate(
        year: year,
        month: CotsworthMonth.fromNumber(m),
        day: d,
      );
    }

    // Leap year
    if (doy == 366) return YearDay(year: year);
    if (doy == 169) return LeapDay(year: year);
    if (doy <= 168) {
      final m = ((doy - 1) ~/ 28) + 1;
      final d = ((doy - 1) % 28) + 1;
      return RegularCotsworthDate(
        year: year,
        month: CotsworthMonth.fromNumber(m),
        day: d,
      );
    }

    // Days after Leap Day (DOY 170..365): shift back by 1.
    final adj = doy - 1;
    final m = ((adj - 1) ~/ 28) + 1;
    final d = ((adj - 1) % 28) + 1;
    return RegularCotsworthDate(
      year: year,
      month: CotsworthMonth.fromNumber(m),
      day: d,
    );
  }

  /// Converts a [CotsworthDate] into its exact Gregorian [DateTime].
  static DateTime toGregorian(CotsworthDate date) {
    return switch (date) {
      YearDay(:final year) => gregorianFromDoy(
        year,
        isLeapYear(year) ? 366 : 365,
      ),
      LeapDay(:final year) => () {
        if (!isLeapYear(year)) {
          throw ArgumentError(
            'Year $year is not a leap year and has no Leap Day.',
          );
        }
        return gregorianFromDoy(year, 169);
      }(),
      RegularCotsworthDate(:final year, :final month, :final day) => () {
        final leapOffset = isLeapYear(year) && month.number >= 7 ? 1 : 0;
        final doy = (month.number - 1) * 28 + day + leapOffset;
        return gregorianFromDoy(year, doy);
      }(),
    };
  }

  /// Adds [days] (positive, zero, or negative) to [date] crossing all
  /// boundaries accurately via UTC Gregorian math.
  static CotsworthDate addDays(CotsworthDate date, int days) {
    final g = toGregorian(date);
    final shiftedUtc = DateTime.utc(
      g.year,
      g.month,
      g.day,
    ).add(Duration(days: days));
    return fromGregorian(shiftedUtc);
  }

  /// Returns all 28 paired Cotsworth + Gregorian entries for [month] in [year].
  static List<({RegularCotsworthDate cotsworth, DateTime gregorian})>
  getMonthDays(int year, CotsworthMonth month) {
    return List.generate(28, (index) {
      final cotsworth = RegularCotsworthDate(
        year: year,
        month: month,
        day: index + 1,
      );
      return (cotsworth: cotsworth, gregorian: toGregorian(cotsworth));
    });
  }

  /// Returns the Gregorian start and end dates covered by [month] in [year].
  static ({DateTime start, DateTime end}) getMonthGregorianSpan(
    int year,
    CotsworthMonth month,
  ) {
    final start = toGregorian(
      RegularCotsworthDate(year: year, month: month, day: 1),
    );
    final end = toGregorian(
      RegularCotsworthDate(year: year, month: month, day: 28),
    );
    return (start: start, end: end);
  }
}
