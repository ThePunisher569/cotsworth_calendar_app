import 'package:intl/intl.dart';

import '../calendar_engine/cotsworth_date.dart';

/// Shared clipboard formatter producing consistent dual-calendar snippets.
abstract final class DateClipboardFormatter {
  static final DateFormat _gregFmt = DateFormat('EEEE, MMMM d, y');

  /// Formats a dual-date snippet matching:
  /// `Actual Calendar Date -> <Gregorian_Date>\n\n13-Months Calendar Date -> <Cotsworth_Date>`
  static String formatCopyBoth({
    required DateTime gregorian,
    required CotsworthDate cotsworth,
    String? actualDateLabel,
    String? fixedDateLabel,
    String? formattedGregorian,
    String? formattedCotsworth,
  }) {
    final gregLabel = formattedGregorian ?? _gregFmt.format(gregorian);
    final cotsLabel =
        formattedCotsworth ??
        switch (cotsworth) {
          RegularCotsworthDate() =>
            '${cotsworth.weekdayName}, ${cotsworth.formatFull()}',
          LeapDay() || YearDay() => cotsworth.formatFull(),
        };
    final actualHeader = actualDateLabel ?? 'Actual Calendar Date';
    final fixedHeader = fixedDateLabel ?? '13-Months Calendar Date';
    return '$actualHeader -> $gregLabel\n\n$fixedHeader -> $cotsLabel';
  }
}
