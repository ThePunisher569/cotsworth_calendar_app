import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/tracker_item.dart';

/// Shared UI tokens and localization mappings for [TrackerCategory] and
/// [TrackerStatus], reused by [TrackerScreen], [TrackerDetailInspector],
/// [TrackerEditorSheet], and Phase 05 Analytics.
extension TrackerCategoryUi on TrackerCategory {
  String localizedLabel(AppLocalizations l10n, {String? customLabel}) {
    if (this == TrackerCategory.custom &&
        customLabel != null &&
        customLabel.trim().isNotEmpty) {
      return customLabel.trim();
    }
    return switch (this) {
      TrackerCategory.goal => l10n.trackerCatGoal,
      TrackerCategory.habit => l10n.trackerCatHabit,
      TrackerCategory.timeEstimate => l10n.trackerCatTimeEstimate,
      TrackerCategory.milestone => l10n.trackerCatMilestone,
      TrackerCategory.schedule => l10n.trackerCatSchedule,
      TrackerCategory.event => l10n.trackerCatEvent,
      TrackerCategory.custom => l10n.trackerCatCustom,
      TrackerCategory.cycle => l10n.trackerCatCycle,
    };
  }

  IconData get icon => switch (this) {
    TrackerCategory.goal => Icons.flag_rounded,
    TrackerCategory.habit => Icons.loop_rounded,
    TrackerCategory.timeEstimate => Icons.timer_outlined,
    TrackerCategory.milestone => Icons.emoji_events_outlined,
    TrackerCategory.schedule => Icons.schedule_rounded,
    TrackerCategory.event => Icons.event_available_rounded,
    TrackerCategory.custom => Icons.label_outline_rounded,
    TrackerCategory.cycle => Icons.nights_stay_outlined,
  };

  Color accentColor(ThemeData theme) => switch (this) {
    TrackerCategory.goal => theme.colorScheme.primary,
    TrackerCategory.habit => const Color(0xFF10B981),
    TrackerCategory.timeEstimate => const Color(0xFF38BDF8),
    TrackerCategory.milestone => const Color(0xFFF59E0B),
    TrackerCategory.schedule => const Color(0xFFA78BFA),
    TrackerCategory.event => const Color(0xFFFB7185),
    TrackerCategory.custom => const Color(0xFF2DD4BF),
    TrackerCategory.cycle => const Color(0xFFE879F9),
  };
}

extension TrackerStatusUi on TrackerStatus {
  String localizedLabel(AppLocalizations l10n) => switch (this) {
    TrackerStatus.pending => l10n.trackerStatusPending,
    TrackerStatus.inProgress => l10n.trackerStatusInProgress,
    TrackerStatus.completed => l10n.trackerStatusCompleted,
    TrackerStatus.overdue => l10n.trackerStatusOverdue,
  };

  Color color(ThemeData theme) => switch (this) {
    TrackerStatus.pending => theme.colorScheme.onSurfaceVariant,
    TrackerStatus.inProgress => const Color(0xFF38BDF8),
    TrackerStatus.completed => const Color(0xFF10B981),
    TrackerStatus.overdue => theme.colorScheme.error,
  };

  IconData get icon => switch (this) {
    TrackerStatus.pending => Icons.radio_button_unchecked_rounded,
    TrackerStatus.inProgress => Icons.timelapse_rounded,
    TrackerStatus.completed => Icons.check_circle_rounded,
    TrackerStatus.overdue => Icons.warning_amber_rounded,
  };
}
