import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/date_clipboard_formatter.dart';
import '../../../../core/utils/share_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/tracker_item.dart';
import '../bloc/tracker_cubit.dart';
import '../utils/tracker_l10n.dart';
import 'tracker_editor_sheet.dart';

/// Responsive inspector panel displaying full tracker metadata, dual-calendar
/// dates, time-log increments, completion toggle, Edit/Delete CRUD, and
/// Quick Share. Embedded on Desktop/Tablet right column or modal on Mobile.
class TrackerDetailInspector extends StatelessWidget {
  const TrackerDetailInspector({
    super.key,
    required this.item,
    this.onAfterDelete,
  });

  final TrackerItem item;
  final VoidCallback? onAfterDelete;

  static Future<void> showModal(
    BuildContext context, {
    required TrackerItem item,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetCtx) => BlocProvider.value(
        value: context.read<TrackerCubit>(),
        child: SafeArea(
          child: SingleChildScrollView(
            child: BlocBuilder<TrackerCubit, dynamic>(
              builder: (ctx, _) {
                final live = ctx
                    .read<TrackerCubit>()
                    .state
                    .items
                    .where((e) => e.id == item.id)
                    .firstOrNull;
                if (live == null) {
                  return const SizedBox.shrink();
                }
                return TrackerDetailInspector(
                  item: live,
                  onAfterDelete: () => Navigator.of(sheetCtx).pop(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final cubit = context.read<TrackerCubit>();
    final nowUtc = cubit.currentNowUtc;
    final effectiveStatus = item.effectiveStatus(nowUtc);
    final catColor = item.category.accentColor(theme);
    final statusColor = effectiveStatus.color(theme);

    String fmtInt(int n) => NumeralFormatter.formatInt(
      n,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    final deadlineCots = item.deadlineCotsworth;
    final deadlineGreg = deadlineCots.toGregorian();
    final cotsStr = deadlineCots.localizedWithWeekday(
      l10n,
      customSolName: settings.customSolLabel,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final gregStr = CotsworthDateL10n.formatGregorian(
      deadlineGreg,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final weekStr = item.deadlineWeekIndex > 0
        ? l10n.trackerWeekBanner(
            fmtInt(item.deadlineWeekIndex),
            '${(item.deadlineWeekIndex - 1) * 7 + 1}–${item.deadlineWeekIndex * 7}',
          )
        : l10n.intercalaryNoWeekday;

    return Card(
      key: Key('tracker_inspector_${item.id}'),
      margin: const EdgeInsetsDirectional.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: catColor.withAlpha(110), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Chip(
                  avatar: Icon(item.category.icon, size: 16, color: catColor),
                  label: Text(
                    item.category.localizedLabel(
                      l10n,
                      customLabel: item.customCategoryLabel,
                    ),
                    style: TextStyle(
                      color: catColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withAlpha(24),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: statusColor.withAlpha(110)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(effectiveStatus.icon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        effectiveStatus.localizedLabel(l10n),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              item.title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (item.notes.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.notes.trim(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const Divider(height: 24),
            Text(
              l10n.trackerDeadlineLabel.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              cotsStr,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: catColor,
              ),
            ),
            Text(
              '$gregStr · $weekStr',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (item.estimatedMinutes > 0 || item.loggedMinutes > 0) ...[
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.trackerLoggedProgress(
                      fmtInt(item.loggedMinutes),
                      fmtInt(item.estimatedMinutes),
                    ),
                    style: AppTheme.tabular(theme.textTheme.labelMedium),
                  ),
                  Text(
                    '${fmtInt((item.timeProgress * 100).round())}%',
                    style: AppTheme.tabular(
                      theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: item.timeProgress,
                  minHeight: 7,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ActionChip(
                  key: const Key('tracker_log_15m'),
                  label: Text(l10n.trackerLog15m),
                  onPressed: () => cubit.logMinutes(item.id, 15),
                ),
                ActionChip(
                  key: const Key('tracker_log_30m'),
                  label: Text(l10n.trackerLog30m),
                  onPressed: () => cubit.logMinutes(item.id, 30),
                ),
                ActionChip(
                  key: const Key('tracker_log_1h'),
                  label: Text(l10n.trackerLog1h),
                  onPressed: () => cubit.logMinutes(item.id, 60),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('tracker_toggle_complete_button'),
                  onPressed: () => cubit.toggleCompleted(item.id),
                  icon: Icon(
                    item.status == TrackerStatus.completed
                        ? Icons.replay_rounded
                        : Icons.check_circle_outline_rounded,
                    size: 17,
                  ),
                  label: Text(
                    item.status == TrackerStatus.completed
                        ? l10n.trackerReopenAction
                        : l10n.trackerMarkComplete,
                  ),
                ),
                OutlinedButton.icon(
                  key: const Key('tracker_edit_button'),
                  onPressed: () =>
                      TrackerEditorSheet.show(context, existing: item),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: Text(l10n.trackerEditTitle),
                ),
                OutlinedButton.icon(
                  key: const Key('tracker_share_button'),
                  onPressed: () {
                    final shareText =
                        DateClipboardFormatter.formatTrackerShareCard(
                          header: l10n.trackerShareHeader,
                          title: item.title,
                          categoryLabel: item.category.localizedLabel(
                            l10n,
                            customLabel: item.customCategoryLabel,
                          ),
                          statusLabel: effectiveStatus.localizedLabel(l10n),
                          deadlineGregorian: deadlineGreg,
                          deadlineCotsworth: deadlineCots,
                          formattedGregorian: gregStr,
                          formattedCotsworth: cotsStr,
                          notes: item.notes,
                        );
                    ShareService.shareText(shareText, subject: item.title);
                  },
                  icon: const Icon(Icons.share_rounded, size: 17),
                  label: Text(l10n.actionShare),
                ),
                OutlinedButton.icon(
                  key: const Key('tracker_delete_button'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: theme.colorScheme.error,
                  ),
                  onPressed: () async {
                    await cubit.deleteTracker(item.id);
                    onAfterDelete?.call();
                  },
                  icon: const Icon(Icons.delete_outline_rounded, size: 17),
                  label: Text(
                    l10n.actionCancel == 'Cancel'
                        ? 'Delete'
                        : l10n.trackerDeleteConfirm.replaceAll('?', ''),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
