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

  /// Formats a clean dual-calendar summary snippet for sharing trackers across
  /// SMS, WhatsApp, email, or system share sheets.
  static String formatTrackerShareCard({
    required String header,
    required String title,
    required String categoryLabel,
    required String statusLabel,
    required DateTime deadlineGregorian,
    required CotsworthDate deadlineCotsworth,
    String? formattedGregorian,
    String? formattedCotsworth,
    String notes = '',
  }) {
    final dualDate = formatCopyBoth(
      gregorian: deadlineGregorian,
      cotsworth: deadlineCotsworth,
      formattedGregorian: formattedGregorian,
      formattedCotsworth: formattedCotsworth,
    );
    final notesLine = notes.trim().isNotEmpty
        ? '\n\nNotes: ${notes.trim()}'
        : '';
    return '$header — $title\n[$categoryLabel · $statusLabel]\n\n$dualDate$notesLine';
  }
}
