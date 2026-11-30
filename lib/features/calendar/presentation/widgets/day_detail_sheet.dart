import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/astronomy/astronomy_service.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/calendar_engine/cotsworth_extensions.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/utils/date_clipboard_formatter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/navigation/navigation_cubit.dart';
import '../../../converter/presentation/bloc/converter_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/calendar_bloc.dart';

/// Detail panel showing full Cotsworth & 28-day cycle metadata for the selected day.
///
/// Embedded directly on desktop, or opened inside a modal bottom sheet on
/// mobile/tablet with [onAfterNavigate] closing the sheet automatically.
class DayDetailSheet extends StatelessWidget {
  const DayDetailSheet({super.key, this.onAfterNavigate});

  final VoidCallback? onAfterNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final date = context.select<CalendarBloc, CotsworthDate>(
      (bloc) => bloc.state.selectedDate,
    );
    final greg = date.toGregorian();
    final isFullMoon =
        settings.showIndianFestivalsAndPurnima &&
        AstronomyService.isFullMoonDay(greg);
    final fullMoonIllum = isFullMoon
        ? AstronomyService.snapshot(
            instantUtc: DateTime.utc(greg.year, greg.month, greg.day, 12),
            latitude: 0,
            longitude: 0,
          ).lunar.illuminationPercent
        : 0.0;

    final cotsFormatted = date.isIntercalary
        ? '${date.localizedFullDate(l10n, customSolName: settings.customSolLabel, localeCode: settings.localeCode, script: settings.numeralScript)} · ${l10n.blankDay}'
        : date.localizedWithWeekday(
            l10n,
            customSolName: settings.customSolLabel,
            localeCode: settings.localeCode,
            script: settings.numeralScript,
          );
    final gregFormatted = CotsworthDateL10n.formatGregorian(
      greg,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    final dayNumStr = NumeralFormatter.formatInt(
      date.dayOfYear,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final totalDaysStr = NumeralFormatter.formatInt(
      date.totalDaysInYear,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final yearPctStr = NumeralFormatter.format(
      (date.yearProgress * 100).toStringAsFixed(1),
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return Card(
      margin: const EdgeInsetsDirectional.all(12),
      child: Padding(
        padding: const EdgeInsetsDirectional.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsetsDirectional.all(7),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(28),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.nightlight_round,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.dayDetailsTitle,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _InfoRow(
              label: l10n.cotsworthDateLabel,
              value: cotsFormatted,
              accent: date is RegularCotsworthDate && date.month.isSol
                  ? AppTheme.solAccent(context)
                  : date.isIntercalary
                  ? AppTheme.intercalaryAccent(context)
                  : null,
            ),
            const SizedBox(height: 12),
            _InfoRow(
              label: l10n.gregorianEquivalentLabel,
              value: gregFormatted,
            ),
            AnimatedSwitcher(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 280),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  alignment: AlignmentDirectional.topStart,
                  child: child,
                ),
              ),
              child: isFullMoon
                  ? Padding(
                      key: const ValueKey('full_moon_detail_banner'),
                      padding: const EdgeInsetsDirectional.only(top: 14),
                      child: _FullMoonDetailBanner(
                        title: l10n.fullMoonBadge,
                        subtitle: l10n.fullMoonHighlightSubtitle(
                          NumeralFormatter.format(
                            fullMoonIllum.toStringAsFixed(1),
                            localeCode: settings.localeCode,
                            script: settings.numeralScript,
                          ),
                        ),
                        reduceMotion: reduceMotion,
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('no_full_moon')),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.yearProgressLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    letterSpacing: settings.localeCode.isRtl ? 0.0 : 0.8,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '$yearPctStr%',
                  style: AppTheme.tabular(
                    theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: date.yearProgress,
                minHeight: 8,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const Divider(height: 26),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _chip(l10n.dayOfYearLabel(dayNumStr, totalDaysStr)),
                if (date.isLeapYear) _chip(l10n.leapYearBadge),
                _chip(date.localizedCycleLabel(l10n)),
              ],
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final copyBtn = OutlinedButton.icon(
                  key: const Key('copy_both_button'),
                  onPressed: () {
                    final text = DateClipboardFormatter.formatCopyBoth(
                      gregorian: greg,
                      cotsworth: date,
                      actualDateLabel: l10n.actualCalendarDateHeader,
                      fixedDateLabel: l10n.fixedCalendarDateHeader,
                      formattedGregorian: gregFormatted,
                      formattedCotsworth: date.localizedWithWeekday(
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
                          content: Text(l10n.copiedBothDatesSnack),
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 3),
                        ),
                      );
                  },
                  icon: const Icon(Icons.copy_rounded, size: 17),
                  label: Text(l10n.copyBothButton),
                );
                final convertBtn = FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary.withAlpha(32),
                    foregroundColor: theme.colorScheme.primary,
                  ),
                  onPressed: () {
                    context.read<ConverterCubit>().openFromCalendar(date);
                    context.read<NavigationCubit>().select(
                      AppDestination.convert,
                    );
                    onAfterNavigate?.call();
                  },
                  icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                  label: Text(l10n.openInConverter),
                );

                if (constraints.maxWidth < 330) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [copyBtn, const SizedBox(height: 8), convertBtn],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: copyBtn),
                    const SizedBox(width: 8),
                    Expanded(child: convertBtn),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      visualDensity: VisualDensity.compact,
    );
  }
}

class _FullMoonDetailBanner extends StatefulWidget {
  const _FullMoonDetailBanner({
    required this.title,
    required this.subtitle,
    required this.reduceMotion,
  });

  final String title;
  final String subtitle;
  final bool reduceMotion;

  @override
  State<_FullMoonDetailBanner> createState() => _FullMoonDetailBannerState();
}

class _FullMoonDetailBannerState extends State<_FullMoonDetailBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
    if (!widget.reduceMotion) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(covariant _FullMoonDetailBanner oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0.5;
    } else if (!widget.reduceMotion && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const gold = Color(0xFFFBBF24);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final alpha = (24 + 28 * _pulse.value).round();
          return Container(
            key: const Key('full_moon_detail_card'),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  gold.withAlpha(alpha),
                  const Color(0xFF94A3B8).withAlpha(18),
                ],
              ),
              border: Border.all(color: gold.withAlpha(110)),
            ),
            child: Row(
              children: [
                Transform.scale(
                  scale: widget.reduceMotion
                      ? 1.0
                      : (0.94 + 0.12 * _pulse.value),
                  child: const Icon(
                    Icons.brightness_3_rounded,
                    size: 20,
                    color: gold,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: gold,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        widget.subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.accent});
  final String label;
  final String value;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 0.8,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: accent,
          ),
        ),
      ],
    );
  }
}
