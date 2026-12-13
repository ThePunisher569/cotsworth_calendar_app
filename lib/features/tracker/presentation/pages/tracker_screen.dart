import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/smooth_page_transitions.dart';
import '../../../calendar/presentation/bloc/calendar_bloc.dart';
import '../../../calendar/presentation/bloc/calendar_event.dart';
import '../../../calendar/presentation/bloc/calendar_state.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/tracker_item.dart';
import '../bloc/tracker_cubit.dart';
import '../bloc/tracker_state.dart';
import '../utils/tracker_l10n.dart';
import '../widgets/tracker_detail_inspector.dart';
import '../widgets/tracker_editor_sheet.dart';

/// Unified Goal, Habit, Time Estimate, Milestone & Custom Event workspace
/// mapped onto the 4 fixed 7-day weeks per Cotsworth month.
class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key, this.onOpenAnalytics});

  final VoidCallback? onOpenAnalytics;

  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final screen = ResponsiveLayout.of(context);
    final isWide = screen == ScreenSizeClass.desktop;
    final settings = SettingsCubit.of(context);

    return BlocBuilder<TrackerCubit, TrackerState>(
      builder: (context, tState) {
        return BlocBuilder<CalendarBloc, CalendarState>(
          builder: (context, cState) {
            final cubit = context.read<TrackerCubit>();
            final nowUtc = cubit.currentNowUtc;
            final filtered = tState.filteredItems(nowUtc);
            final monthName = cState.focusedMonth.localizedFullName(
              l10n,
              customSolName: settings.customSolLabel,
            );
            final yearStr = NumeralFormatter.formatInt(
              cState.focusedYear,
              localeCode: settings.localeCode,
              script: settings.numeralScript,
            );

            final mainBody = SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StaggeredEntrance(
                    index: 0,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 440),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.trackerScreenTitle,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                l10n.trackerScreenSubtitle,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (widget.onOpenAnalytics != null)
                              OutlinedButton.icon(
                                key: const Key('open_tracker_analytics_button'),
                                onPressed: widget.onOpenAnalytics,
                                icon: const Icon(
                                  Icons.analytics_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.trackerAnalyticsButton),
                              ),
                            FilledButton.icon(
                              key: const Key('create_tracker_button'),
                              onPressed: () => TrackerEditorSheet.show(
                                context,
                                initialDate: cState.selectedDate.toGregorian(),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l10n.trackerNewButton),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Month Navigation + View Mode Switcher
                  Card(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      child: Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => context
                                    .read<CalendarBloc>()
                                    .add(const CalendarPreviousMonth()),
                                icon: const Icon(Icons.chevron_left_rounded),
                              ),
                              Text(
                                '$monthName $yearStr',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              IconButton(
                                onPressed: () => context
                                    .read<CalendarBloc>()
                                    .add(const CalendarNextMonth()),
                                icon: const Icon(Icons.chevron_right_rounded),
                              ),
                            ],
                          ),
                          SegmentedButton<TrackerViewMode>(
                            key: const Key('tracker_view_switcher'),
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: TrackerViewMode.weekView,
                                label: Text(l10n.trackerViewWeek),
                              ),
                              ButtonSegment(
                                value: TrackerViewMode.listView,
                                label: Text(l10n.trackerViewList),
                              ),
                              ButtonSegment(
                                value: TrackerViewMode.timelineView,
                                label: Text(l10n.trackerViewTimeline),
                              ),
                            ],
                            selected: {tState.viewMode},
                            onSelectionChanged: (set) =>
                                cubit.setViewMode(set.first),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Search + Category Filters
                  TextField(
                    key: const Key('tracker_search_field'),
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: l10n.trackerSearchHint,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: tState.searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () {
                                _searchCtrl.clear();
                                cubit.setSearchQuery('');
                              },
                            )
                          : null,
                    ),
                    onChanged: cubit.setSearchQuery,
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: Text(l10n.trackerAllFilter),
                          selected:
                              tState.filterCategories.isEmpty &&
                              tState.filterStatuses.isEmpty,
                          onSelected: (_) => cubit.clearFilters(),
                        ),
                        const SizedBox(width: 6),
                        ...TrackerCategory.values.map(
                          (cat) => Padding(
                            padding: const EdgeInsetsDirectional.only(end: 6),
                            child: FilterChip(
                              avatar: Icon(cat.icon, size: 15),
                              label: Text(cat.localizedLabel(l10n)),
                              selected: tState.filterCategories.contains(cat),
                              onSelected: (_) =>
                                  cubit.toggleCategoryFilter(cat),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (tState.viewMode == TrackerViewMode.weekView)
                    _buildWeekSprintGrid(
                      context,
                      tState: tState,
                      cState: cState,
                      nowUtc: nowUtc,
                      isWide: isWide,
                    )
                  else if (filtered.isEmpty)
                    _buildEmptyState(context, l10n, cState.selectedDate)
                  else if (tState.viewMode == TrackerViewMode.listView)
                    _buildListView(
                      context,
                      filtered: filtered,
                      selectedId: tState.selectedTrackerId,
                      nowUtc: nowUtc,
                      isWide: isWide,
                    )
                  else
                    _buildTimelineView(
                      context,
                      filtered: filtered,
                      selectedId: tState.selectedTrackerId,
                      nowUtc: nowUtc,
                      isWide: isWide,
                    ),
                  const SizedBox(height: 16),
                  _buildSelectedDaySection(
                    context,
                    cState: cState,
                    tState: tState,
                    nowUtc: nowUtc,
                    isWide: isWide,
                  ),
                ],
              ),
            );

            if (!isWide) return mainBody;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 3, child: mainBody),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 2,
                  child: SingleChildScrollView(
                    child: tState.selectedTracker != null
                        ? TrackerDetailInspector(item: tState.selectedTracker!)
                        : Card(
                            margin: const EdgeInsetsDirectional.all(12),
                            child: Padding(
                              padding: const EdgeInsetsDirectional.all(24),
                              child: Text(
                                l10n.trackerSelectPrompt,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildWeekSprintGrid(
    BuildContext context, {
    required TrackerState tState,
    required CalendarState cState,
    required DateTime nowUtc,
    required bool isWide,
  }) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = SettingsCubit.of(context);
    final grouped = tState.groupedByWeekForMonth(
      cState.focusedYear,
      cState.focusedMonth,
      nowUtc,
    );

    const weekRanges = ['1–7', '8–14', '15–21', '22–28'];
    return Column(
      key: const Key('tracker_week_sprint_view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(4, (i) {
        final wk = i + 1;
        final items = grouped[wk] ?? const [];
        final wkStr = NumeralFormatter.formatInt(
          wk,
          localeCode: settings.localeCode,
          script: settings.numeralScript,
        );
        return Card(
          key: Key('tracker_week_card_$wk'),
          margin: const EdgeInsetsDirectional.only(bottom: 10),
          child: Padding(
            padding: const EdgeInsetsDirectional.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      l10n.trackerWeekBanner(wkStr, weekRanges[i]),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    Chip(
                      label: Text(
                        NumeralFormatter.formatInt(
                          items.length,
                          localeCode: settings.localeCode,
                          script: settings.numeralScript,
                        ),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                if (items.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...items.map(
                    (item) => _TrackerSummaryTile(
                      item: item,
                      isSelected: tState.selectedTrackerId == item.id,
                      nowUtc: nowUtc,
                      onTap: () => _handleItemTap(context, item, isWide),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildListView(
    BuildContext context, {
    required List<TrackerItem> filtered,
    required String? selectedId,
    required DateTime nowUtc,
    required bool isWide,
  }) {
    return Column(
      key: const Key('tracker_list_view'),
      children: filtered
          .map(
            (item) => Card(
              margin: const EdgeInsetsDirectional.only(bottom: 8),
              child: _TrackerSummaryTile(
                item: item,
                isSelected: selectedId == item.id,
                nowUtc: nowUtc,
                onTap: () => _handleItemTap(context, item, isWide),
              ),
            ),
          )
          .toList(growable: false),
    );
  }

  Widget _buildTimelineView(
    BuildContext context, {
    required List<TrackerItem> filtered,
    required String? selectedId,
    required DateTime nowUtc,
    required bool isWide,
  }) {
    final theme = Theme.of(context);
    return Column(
      key: const Key('tracker_timeline_view'),
      children: List.generate(filtered.length, (i) {
        final item = filtered[i];
        final eff = item.effectiveStatus(nowUtc);
        final color = eff.color(theme);
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 26,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      margin: const EdgeInsetsDirectional.only(top: 18),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: color,
                      ),
                    ),
                    if (i < filtered.length - 1)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Card(
                  margin: const EdgeInsetsDirectional.only(bottom: 10),
                  child: _TrackerSummaryTile(
                    item: item,
                    isSelected: selectedId == item.id,
                    nowUtc: nowUtc,
                    onTap: () => _handleItemTap(context, item, isWide),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildSelectedDaySection(
    BuildContext context, {
    required CalendarState cState,
    required TrackerState tState,
    required DateTime nowUtc,
    required bool isWide,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final dayItems = tState.itemsForDay(cState.selectedDate, nowUtc);
    final dayLabel = cState.selectedDate.localizedWithWeekday(
      l10n,
      customSolName: settings.customSolLabel,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return Card(
      key: const Key('tracker_selected_day_card'),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${l10n.trackerSelectedDayHeader} · $dayLabel',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            if (dayItems.isEmpty)
              Text(
                l10n.trackerNoItemsSubtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              ...dayItems.map(
                (item) => _TrackerSummaryTile(
                  item: item,
                  isSelected: tState.selectedTrackerId == item.id,
                  nowUtc: nowUtc,
                  onTap: () => _handleItemTap(context, item, isWide),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    AppLocalizations l10n,
    CotsworthDate selectedDate,
  ) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(24),
        child: Column(
          children: [
            Icon(
              Icons.track_changes_rounded,
              size: 36,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.trackerNoItemsTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.trackerNoItemsSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleItemTap(BuildContext context, TrackerItem item, bool isWide) {
    context.read<TrackerCubit>().selectTracker(item.id);
    if (!isWide) {
      TrackerDetailInspector.showModal(context, item: item);
    }
  }
}

class _TrackerSummaryTile extends StatelessWidget {
  const _TrackerSummaryTile({
    required this.item,
    required this.isSelected,
    required this.nowUtc,
    required this.onTap,
  });

  final TrackerItem item;
  final bool isSelected;
  final DateTime nowUtc;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final eff = item.effectiveStatus(nowUtc);
    final statusColor = eff.color(theme);
    final catColor = item.category.accentColor(theme);
    final cotsStr = item.deadlineCotsworth.localizedShortWithWeekday(
      l10n,
      customSolName: settings.customSolLabel,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return ListTile(
      key: Key('tracker_tile_${item.id}'),
      selected: isSelected,
      selectedTileColor: catColor.withAlpha(18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: IconButton(
        onPressed: () => context.read<TrackerCubit>().toggleCompleted(item.id),
        icon: Icon(eff.icon, color: statusColor),
      ),
      title: Text(
        item.title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          decoration: eff == TrackerStatus.completed
              ? TextDecoration.lineThrough
              : null,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${item.category.localizedLabel(l10n, customLabel: item.customCategoryLabel)} · $cotsStr',
        style: AppTheme.tabular(
          theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 8,
          vertical: 3,
        ),
        decoration: BoxDecoration(
          color: statusColor.withAlpha(22),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          eff.localizedLabel(l10n),
          style: theme.textTheme.labelSmall?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      onTap: onTap,
    );
  }
}
