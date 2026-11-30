import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/calendar_engine/cotsworth_converter.dart';
import '../../core/calendar_engine/cotsworth_date.dart';
import '../../core/calendar_engine/cotsworth_extensions.dart';
import '../../core/calendar_engine/cotsworth_month.dart';
import '../../core/l10n/calendar_l10n_extensions.dart';
import '../../core/l10n/numeral_formatter.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_clipboard_formatter.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/navigation/navigation_cubit.dart';
import '../../shared/widgets/smooth_page_transitions.dart';
import '../calendar/presentation/bloc/calendar_bloc.dart';
import '../calendar/presentation/bloc/calendar_event.dart';
import '../settings/domain/entities/app_settings.dart';
import '../settings/presentation/cubit/settings_cubit.dart';
import 'presentation/bloc/converter_cubit.dart';
import 'presentation/bloc/converter_state.dart';

class ConverterScreen extends StatelessWidget {
  const ConverterScreen({super.key});

  String _localizeError(
    String raw,
    AppLocalizations l10n,
    AppSettings settings,
  ) {
    if (raw.contains('YYYY-MM-DD')) return l10n.errEnterGregDate;
    if (raw.contains('Feb 29') || raw.contains('Invalid date values')) {
      return l10n.errInvalidCalendarDate;
    }
    final notLeap = RegExp(r'^(\d+) is not a leap year').firstMatch(raw);
    if (notLeap != null) {
      return l10n.errNotLeapYear(
        NumeralFormatter.format(
          notLeap.group(1)!,
          localeCode: settings.localeCode,
          script: settings.numeralScript,
        ),
      );
    }
    return l10n.errInvalidCotsworthDate;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);

    return BlocBuilder<ConverterCubit, ConverterState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StaggeredEntrance(
                    index: 0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.converterTitle,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.converterSubtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StaggeredEntrance(
                    index: 1,
                    child: Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<ConversionDirection>(
                            segments: [
                              ButtonSegment(
                                value: ConversionDirection.gregorianToCotsworth,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.dirGregToCots, maxLines: 1),
                                ),
                              ),
                              ButtonSegment(
                                value: ConversionDirection.cotsworthToGregorian,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.dirCotsToGreg, maxLines: 1),
                                ),
                              ),
                            ],
                            selected: {state.direction},
                            onSelectionChanged: (s) => context
                                .read<ConverterCubit>()
                                .setDirection(s.first),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          key: const Key('converter_swap_button'),
                          tooltip: l10n.swapDirectionTooltip,
                          style: IconButton.styleFrom(
                            backgroundColor: theme.colorScheme.surfaceContainer,
                            foregroundColor: theme.colorScheme.primary,
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          onPressed: () =>
                              context.read<ConverterCubit>().swapDirection(),
                          icon: const Icon(Icons.swap_horiz_rounded),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  StaggeredEntrance(
                    index: 2,
                    child: RepaintBoundary(
                      child:
                          state.direction ==
                              ConversionDirection.gregorianToCotsworth
                          ? _GregorianInputPanel(
                              initialValue: state.gregorianInput,
                            )
                          : const _CotsworthInputPanel(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (state.error != null)
                    Container(
                      padding: const EdgeInsetsDirectional.all(12),
                      margin: const EdgeInsetsDirectional.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            size: 18,
                            color: theme.colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _localizeError(state.error!, l10n, settings),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  if (state.result != null)
                    RepaintBoundary(child: _ResultCard(result: state.result!)),
                  if (state.history.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Text(
                          l10n.recentConversions.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            letterSpacing: settings.localeCode.isRtl
                                ? 0.0
                                : 0.8,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () =>
                              context.read<ConverterCubit>().clearHistory(),
                          child: Text(l10n.clearHistory),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...state.history.map(
                      (h) => Card(
                        child: ListTile(
                          dense: true,
                          title: Text(
                            h.cotsworth.localizedFullDate(
                              l10n,
                              customSolName: settings.customSolLabel,
                              localeCode: settings.localeCode,
                              script: settings.numeralScript,
                            ),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            CotsworthDateL10n.formatGregorian(
                              h.gregorian,
                              localeCode: settings.localeCode,
                              script: settings.numeralScript,
                              pattern: 'EEEE, MMM d, y',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: l10n.viewOnCalendarButton,
                            icon: Icon(
                              Icons.calendar_month_outlined,
                              color: theme.colorScheme.primary,
                            ),
                            onPressed: () {
                              context.read<CalendarBloc>().add(
                                CalendarJumpToDate(h.cotsworth),
                              );
                              context.read<NavigationCubit>().select(
                                AppDestination.home,
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GregorianInputPanel extends StatefulWidget {
  const _GregorianInputPanel({required this.initialValue});
  final String initialValue;

  @override
  State<_GregorianInputPanel> createState() => _GregorianInputPanelState();
}

class _GregorianInputPanelState extends State<_GregorianInputPanel> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _GregorianInputPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != _ctrl.text &&
        widget.initialValue != oldWidget.initialValue) {
      _ctrl.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _applyDate(String iso) {
    _ctrl.text = iso;
    context.read<ConverterCubit>().setGregorianInput(iso);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final now = context.read<ConverterCubit>().now();

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.dirGregToCots.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(
                letterSpacing: settings.localeCode.isRtl ? 0.0 : 0.8,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('gregorian_input_field'),
              controller: _ctrl,
              style: AppTheme.tabular(theme.textTheme.bodyLarge),
              decoration: InputDecoration(
                labelText: l10n.gregorianDateFieldLabel,
                hintText: '2026-06-18',
                prefixIcon: const Icon(Icons.calendar_today_rounded),
              ),
              onChanged: (v) =>
                  context.read<ConverterCubit>().setGregorianInput(v),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  label: Text(l10n.actionToday),
                  onPressed: () {
                    final s =
                        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
                    _applyDate(s);
                  },
                ),
                ActionChip(
                  label: Text('${l10n.leapDay} (2028-06-17)'),
                  onPressed: () => _applyDate('2028-06-17'),
                ),
                ActionChip(
                  label: Text('${l10n.yearDay} (${now.year}-12-31)'),
                  onPressed: () => _applyDate('${now.year}-12-31'),
                ),
                ActionChip(
                  label: Text(l10n.chooseDateTooltip),
                  avatar: const Icon(Icons.date_range_rounded, size: 18),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(1900),
                      lastDate: DateTime(2200),
                    );
                    if (d != null && mounted) {
                      final s =
                          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                      _applyDate(s);
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CotsworthInputPanel extends StatefulWidget {
  const _CotsworthInputPanel();

  @override
  State<_CotsworthInputPanel> createState() => _CotsworthInputPanelState();
}

class _CotsworthInputPanelState extends State<_CotsworthInputPanel> {
  late final TextEditingController _yearCtrl;
  final FocusNode _yearFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<ConverterCubit>();
    final initialYear = cubit.state.cotsworthYear ?? cubit.now().year;
    _yearCtrl = TextEditingController(text: '$initialYear');
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    _yearFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ConverterCubit>().state;
    final cubit = context.read<ConverterCubit>();
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final year = state.cotsworthYear ?? cubit.now().year;
    final isLeap = CotsworthConverter.isLeapYear(year);
    final theme = Theme.of(context);

    return BlocListener<ConverterCubit, ConverterState>(
      listenWhen: (prev, curr) => prev.cotsworthYear != curr.cotsworthYear,
      listener: (context, nextState) {
        final nextYear = nextState.cotsworthYear;
        if (nextYear == null) return;
        // Never overwrite while user is actively editing the year text field.
        if (!_yearFocus.hasFocus && _yearCtrl.text != '$nextYear') {
          _yearCtrl.text = '$nextYear';
        }
      },
      child: Card(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.cotsworthInputHeading,
                style: theme.textTheme.labelSmall?.copyWith(
                  letterSpacing: settings.localeCode.isRtl ? 0.0 : 0.8,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  IconButton(
                    tooltip: l10n.prevYearTooltip,
                    onPressed: () {
                      final next = (year - 1).clamp(1, 9999);
                      _yearCtrl.text = '$next';
                      cubit.setCotsworthYear(next);
                    },
                    icon: const Icon(Icons.remove_rounded),
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('cotsworth_year_field'),
                      controller: _yearCtrl,
                      focusNode: _yearFocus,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      style: AppTheme.tabular(theme.textTheme.titleMedium),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(4),
                      ],
                      decoration: InputDecoration(labelText: l10n.yearLabel),
                      onChanged: (v) {
                        final y = int.tryParse(v);
                        if (y != null && y >= 1 && y <= 9999) {
                          // Only record history once a realistic 4-digit year is typed.
                          cubit.setCotsworthYear(
                            y,
                            recordHistory: v.length == 4,
                          );
                        }
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.nextYearTooltip,
                    onPressed: () {
                      final next = (year + 1).clamp(1, 9999);
                      _yearCtrl.text = '$next';
                      cubit.setCotsworthYear(next);
                    },
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Tooltip(
                message: l10n.dayTypeLeapDayNote,
                child: SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<CotsworthDayType>(
                    segments: [
                      ButtonSegment(
                        value: CotsworthDayType.regular,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.dayTypeRegular, maxLines: 1),
                        ),
                      ),
                      ButtonSegment(
                        value: CotsworthDayType.leapDay,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.leapDay, maxLines: 1),
                        ),
                        enabled: isLeap,
                      ),
                      ButtonSegment(
                        value: CotsworthDayType.yearDay,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(l10n.yearDay, maxLines: 1),
                        ),
                      ),
                    ],
                    selected: {state.cotsworthDayType},
                    onSelectionChanged: (s) =>
                        cubit.setCotsworthDayType(s.first),
                  ),
                ),
              ),
              if (state.cotsworthDayType == CotsworthDayType.regular) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<CotsworthMonth>(
                  key: ValueKey(
                    'month_${state.cotsworthMonth ?? CotsworthMonth.january}',
                  ),
                  isExpanded: true,
                  initialValue: state.cotsworthMonth ?? CotsworthMonth.january,
                  decoration: InputDecoration(labelText: l10n.monthLabel),
                  items: CotsworthMonth.values
                      .map(
                        (m) => DropdownMenuItem(
                          value: m,
                          child: Text(
                            '${NumeralFormatter.formatInt(m.number, localeCode: settings.localeCode, script: settings.numeralScript)}. '
                            '${m.localizedFullName(l10n, customSolName: settings.customSolLabel)}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: m.isSol
                                  ? AppTheme.solAccent(context)
                                  : null,
                              fontWeight: m.isSol ? FontWeight.w700 : null,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (m) {
                    if (m != null) cubit.setCotsworthMonth(m);
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey('day_${state.cotsworthDay.clamp(1, 28)}'),
                  isExpanded: true,
                  initialValue: state.cotsworthDay.clamp(1, 28),
                  decoration: InputDecoration(labelText: l10n.day1To28Label),
                  items: List.generate(28, (i) {
                    final d = i + 1;
                    final dStr = NumeralFormatter.formatInt(
                      d,
                      localeCode: settings.localeCode,
                      script: settings.numeralScript,
                    );
                    final weekday = CotsworthDateL10n.weekdayFullByIndex(
                      (d - 1) % 7,
                      l10n,
                    );
                    return DropdownMenuItem(
                      value: d,
                      child: Text(
                        '$dStr — $weekday',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }),
                  onChanged: (d) {
                    if (d != null) cubit.setCotsworthDay(d);
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});
  final ({CotsworthDate cotsworth, DateTime gregorian}) result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final isSol =
        result.cotsworth is RegularCotsworthDate &&
        (result.cotsworth as RegularCotsworthDate).month.isSol;

    final accent = isSol
        ? AppTheme.solAccent(context)
        : result.cotsworth.isIntercalary
        ? AppTheme.intercalaryAccent(context)
        : theme.colorScheme.primary;

    final cotsFull = result.cotsworth.localizedFullDate(
      l10n,
      customSolName: settings.customSolLabel,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final weekdayLabel = switch (result.cotsworth) {
      RegularCotsworthDate(:final weekdayIndex) =>
        CotsworthDateL10n.weekdayFullByIndex(weekdayIndex, l10n),
      LeapDay() || YearDay() => l10n.intercalaryNoWeekday,
    };
    final gregFormatted = CotsworthDateL10n.formatGregorian(
      result.gregorian,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: accent.withAlpha(110), width: 1.25),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.convertedResultHeader,
              style: theme.textTheme.labelSmall?.copyWith(
                fontSize: 10,
                letterSpacing: settings.localeCode.isRtl ? 0.0 : 0.9,
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              cotsFull,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSol || result.cotsworth.isIntercalary
                    ? accent
                    : theme.colorScheme.onSurface,
              ),
            ),
            Text(
              weekdayLabel,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 24),
            Text(
              gregFormatted,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              result.cotsworth.localizedCycleLabel(l10n),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  key: const Key('converter_copy_both_button'),
                  onPressed: () {
                    final text = DateClipboardFormatter.formatCopyBoth(
                      gregorian: result.gregorian,
                      cotsworth: result.cotsworth,
                      actualDateLabel: l10n.actualCalendarDateHeader,
                      fixedDateLabel: l10n.fixedCalendarDateHeader,
                      formattedGregorian: gregFormatted,
                      formattedCotsworth: result.cotsworth.localizedWithWeekday(
                        l10n,
                        customSolName: settings.customSolLabel,
                        localeCode: settings.localeCode,
                        script: settings.numeralScript,
                      ),
                    );
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(l10n.copiedToClipboardSnack),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: Text(l10n.copyResultButton),
                ),
                FilledButton.icon(
                  key: const Key('view_on_calendar_button'),
                  onPressed: () {
                    context.read<CalendarBloc>().add(
                      CalendarJumpToDate(result.cotsworth),
                    );
                    context.read<NavigationCubit>().select(AppDestination.home);
                  },
                  icon: const Icon(Icons.calendar_month_rounded, size: 17),
                  label: Text(l10n.viewOnCalendarButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
