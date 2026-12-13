import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../domain/tracker_item.dart';
import '../bloc/tracker_cubit.dart';
import '../bloc/tracker_state.dart';
import '../utils/tracker_l10n.dart';
import 'analytics_calculator.dart';
import 'analytics_pdf_exporter.dart';

/// Cross-platform interactive Analytics & Productivity dashboard featuring
/// KPI cards, Search/Sort/Filter controls, 3 `fl_chart` visualizations, and
/// printable/shareable PDF report export.
class TrackerAnalyticsPage extends StatefulWidget {
  const TrackerAnalyticsPage({super.key});

  @override
  State<TrackerAnalyticsPage> createState() => _TrackerAnalyticsPageState();
}

class _TrackerAnalyticsPageState extends State<TrackerAnalyticsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    try {
      _searchCtrl.text = context.read<TrackerCubit>().state.searchQuery;
    } catch (_) {}
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportPdf(
    BuildContext context, {
    required List<TrackerItem> items,
    required TrackerAnalyticsSummary summary,
    required DateTime nowUtc,
  }) async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final readyMsg = l10n.analyticsPdfReady;
    await AnalyticsPdfExporter.exportAndShare(
      items: items,
      summary: summary,
      generatedAtUtc: nowUtc,
      title: l10n.analyticsTitle,
    );
    if (!mounted) return;
    setState(() => _exporting = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(readyMsg)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final chartAnimDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 280);

    String fmtInt(int value) => NumeralFormatter.formatInt(
      value,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    String fmtPct(double pct) =>
        '${NumeralFormatter.format(pct.toStringAsFixed(0), localeCode: settings.localeCode, script: settings.numeralScript)}%';

    return BlocBuilder<TrackerCubit, TrackerState>(
      builder: (context, state) {
        final cubit = context.read<TrackerCubit>();
        final nowUtc = cubit.currentNowUtc;
        final filtered = state.filteredItems(nowUtc);
        final summary = TrackerAnalyticsSummary.compute(
          filtered,
          nowUtc: nowUtc,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.analyticsTitle),
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FilledButton.tonalIcon(
                  key: const Key('analytics_export_pdf_button'),
                  onPressed: _exporting
                      ? null
                      : () => _exportPdf(
                          context,
                          items: filtered,
                          summary: summary,
                          nowUtc: nowUtc,
                        ),
                  icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                  label: Text(l10n.analyticsExportPdf),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.analyticsSubtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // Search & Sort Row
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 340),
                            child: TextField(
                              key: const Key('analytics_search_field'),
                              controller: _searchCtrl,
                              decoration: InputDecoration(
                                hintText: l10n.trackerSearchHint,
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: state.searchQuery.isNotEmpty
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
                          ),
                          SegmentedButton<TrackerSortOrder>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: TrackerSortOrder.deadlineAsc,
                                label: Text(l10n.analyticsSortDeadline),
                              ),
                              ButtonSegment(
                                value: TrackerSortOrder.statusPriority,
                                label: Text(l10n.analyticsSortPriority),
                              ),
                              ButtonSegment(
                                value: TrackerSortOrder.recentlyUpdated,
                                label: Text(l10n.analyticsSortUpdated),
                              ),
                            ],
                            selected: {state.sortOrder},
                            onSelectionChanged: (s) =>
                                cubit.setSortOrder(s.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Multi-filter Chips (Status + Category)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            FilterChip(
                              label: Text(l10n.trackerAllFilter),
                              selected:
                                  state.filterCategories.isEmpty &&
                                  state.filterStatuses.isEmpty,
                              onSelected: (_) => cubit.clearFilters(),
                            ),
                            const SizedBox(width: 6),
                            ...TrackerStatus.values.map(
                              (st) => Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  end: 6,
                                ),
                                child: FilterChip(
                                  key: Key('analytics_status_${st.name}'),
                                  label: Text(st.localizedLabel(l10n)),
                                  selected: state.filterStatuses.contains(st),
                                  onSelected: (_) =>
                                      cubit.toggleStatusFilter(st),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // KPI Grid
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _KpiTile(
                            key: const Key('analytics_kpi_total'),
                            label: l10n.analyticsKpiTotal,
                            value: fmtInt(summary.totalCount),
                            icon: Icons.layers_outlined,
                            accent: theme.colorScheme.primary,
                          ),
                          _KpiTile(
                            key: const Key('analytics_kpi_completion'),
                            label: l10n.analyticsKpiCompletion,
                            value: fmtPct(summary.completionPercent),
                            icon: Icons.verified_outlined,
                            accent: const Color(0xFF10B981),
                          ),
                          _KpiTile(
                            key: const Key('analytics_kpi_overdue'),
                            label: l10n.analyticsKpiOverdue,
                            value: fmtInt(summary.overdueCount),
                            icon: Icons.warning_amber_rounded,
                            accent: theme.colorScheme.error,
                          ),
                          _KpiTile(
                            key: const Key('analytics_kpi_accuracy'),
                            label: l10n.analyticsKpiAccuracy,
                            value: fmtPct(summary.estimationAccuracyPercent),
                            icon: Icons.timer_outlined,
                            accent: const Color(0xFF38BDF8),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (filtered.isEmpty)
                        Card(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(24),
                            child: Text(
                              l10n.analyticsNoChartData,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else ...[
                        _buildCategoryChartCard(
                          context,
                          summary: summary,
                          duration: chartAnimDuration,
                          fmtInt: fmtInt,
                        ),
                        const SizedBox(height: 14),
                        _buildWeeklyCadenceCard(
                          context,
                          summary: summary,
                          duration: chartAnimDuration,
                          fmtInt: fmtInt,
                        ),
                        if (summary.topEffortItems.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          _buildEffortComparisonCard(
                            context,
                            summary: summary,
                            duration: chartAnimDuration,
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCategoryChartCard(
    BuildContext context, {
    required TrackerAnalyticsSummary summary,
    required Duration duration,
    required String Function(int) fmtInt,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final entries = summary.byCategory.entries.toList(growable: false);

    return RepaintBoundary(
      child: Card(
        key: const Key('analytics_category_chart_card'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.analyticsCategoryChart,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 20,
                runSpacing: 16,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 190,
                    height: 190,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 38,
                        sections: entries
                            .map((e) {
                              final color = e.key.accentColor(theme);
                              return PieChartSectionData(
                                color: color,
                                value: e.value.toDouble(),
                                title: fmtInt(e.value),
                                radius: 46,
                                titleStyle: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              );
                            })
                            .toList(growable: false),
                      ),
                      duration: duration,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: entries
                        .map(
                          (e) => Padding(
                            padding: const EdgeInsetsDirectional.only(
                              bottom: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: e.key.accentColor(theme),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${e.key.localizedLabel(l10n)}: ${fmtInt(e.value)}',
                                  style: theme.textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyCadenceCard(
    BuildContext context, {
    required TrackerAnalyticsSummary summary,
    required Duration duration,
    required String Function(int) fmtInt,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final maxY = [
      for (var wk = 1; wk <= 4; wk++)
        (summary.byWeek[wk]?.total ?? 0).toDouble(),
      2.0,
    ].reduce(math.max);

    return RepaintBoundary(
      child: Card(
        key: const Key('analytics_weekly_chart_card'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.analyticsWeeklyChart,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 200,
                child: BarChart(
                  BarChartData(
                    maxY: maxY + 1,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(drawVerticalLine: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) {
                            final wk = val.toInt().clamp(1, 4);
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                l10n.analyticsWeekShort(fmtInt(wk)),
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(4, (i) {
                      final wk = i + 1;
                      final bucket =
                          summary.byWeek[wk] ?? (total: 0, completed: 0);
                      return BarChartGroupData(
                        x: wk,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: bucket.total.toDouble(),
                            width: 14,
                            color: theme.colorScheme.primary.withAlpha(180),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          BarChartRodData(
                            toY: bucket.completed.toDouble(),
                            width: 14,
                            color: const Color(0xFF10B981),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }),
                  ),
                  duration: duration,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEffortComparisonCard(
    BuildContext context, {
    required TrackerAnalyticsSummary summary,
    required Duration duration,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final items = summary.topEffortItems;
    final maxMinutes = items
        .map((e) => math.max(e.estimatedMinutes, e.loggedMinutes).toDouble())
        .fold<double>(30, math.max);

    return RepaintBoundary(
      child: Card(
        key: const Key('analytics_effort_chart_card'),
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.analyticsEffortChart,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 210,
                child: BarChart(
                  BarChartData(
                    maxY: maxMinutes + 15,
                    borderData: FlBorderData(show: false),
                    gridData: const FlGridData(drawVerticalLine: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (val, _) {
                            final idx = val.toInt();
                            if (idx < 0 || idx >= items.length) {
                              return const SizedBox.shrink();
                            }
                            final raw = items[idx].title;
                            final label = raw.length > 8
                                ? '${raw.substring(0, 7)}…'
                                : raw;
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                label,
                                style: theme.textTheme.labelSmall,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barGroups: List.generate(items.length, (i) {
                      final item = items[i];
                      return BarChartGroupData(
                        x: i,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: item.estimatedMinutes.toDouble(),
                            width: 12,
                            color: const Color(0xFF38BDF8),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          BarChartRodData(
                            toY: item.loggedMinutes.toDouble(),
                            width: 12,
                            color: const Color(0xFFF59E0B),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      );
                    }),
                  ),
                  duration: duration,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 155),
      padding: const EdgeInsetsDirectional.all(14),
      decoration: BoxDecoration(
        color: accent.withAlpha(20),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accent.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.all(8),
            decoration: BoxDecoration(
              color: accent.withAlpha(32),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: accent),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: AppTheme.tabular(
                  theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
