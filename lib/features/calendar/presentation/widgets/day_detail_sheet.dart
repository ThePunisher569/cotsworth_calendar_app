import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/astronomy/astronomy_service.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/calendar_engine/cotsworth_extensions.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/utils/date_clipboard_formatter.dart';
import '../../../../core/utils/share_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/navigation/navigation_cubit.dart';
import '../../../converter/presentation/bloc/converter_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/sky_cubit.dart';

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
    double lat = 20.5937;
    double lon = 78.9629;
    try {
      final astro = context.read<SkyCubit>().state.astronomy;
      lat = astro.latitude;
      lon = astro.longitude;
    } catch (_) {}

    final isFullMoon =
        settings.showIndianFestivalsAndPurnima &&
        AstronomyService.isFullMoonDay(greg);
    final isNewMoon =
        settings.showIndianFestivalsAndPurnima &&
        !isFullMoon &&
        AstronomyService.isNewMoonDay(greg);
    final dayLunar = AstronomyService.snapshot(
      instantUtc: DateTime.utc(greg.year, greg.month, greg.day, 12),
      latitude: lat,
      longitude: lon,
    ).lunar;
    final lunarIllum = dayLunar.illuminationPercent;
    final riseSet = AstronomyService.moonRiseSetForDay(
      greg,
      latitude: lat,
      longitude: lon,
    );
    final timePattern = settings.use24HourFormat ? 'HH:mm' : 'h:mm a';
    String formatClock(DateTime? utc) => utc == null
        ? '—'
        : NumeralFormatter.format(
            DateFormat(
              timePattern,
              settings.localeCode.code,
            ).format(utc.toLocal()),
            localeCode: settings.localeCode,
            script: settings.numeralScript,
          );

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
                IconButton(
                  key: const Key('day_detail_share_button'),
                  tooltip: l10n.actionShare,
                  icon: const Icon(Icons.share_rounded, size: 19),
                  onPressed: () {
                    final shareText = DateClipboardFormatter.formatCopyBoth(
                      gregorian: greg,
                      cotsworth: date,
                      actualDateLabel: l10n.actualCalendarDateHeader,
                      fixedDateLabel: l10n.fixedCalendarDateHeader,
                      formattedGregorian: gregFormatted,
                      formattedCotsworth: cotsFormatted,
                    );
                    ShareService.shareText(shareText);
                  },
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
            const SizedBox(height: 12),
            _InfoRow(
              label: l10n.lunarRiseSetLabel,
              value:
                  '${l10n.moonriseAt(formatClock(riseSet.moonriseUtc))} · '
                  '${l10n.moonsetAt(formatClock(riseSet.moonsetUtc))} · '
                  '${l10n.illuminationPct(NumeralFormatter.format(lunarIllum.toStringAsFixed(0), localeCode: settings.localeCode, script: settings.numeralScript))}',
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
                      child: _LunarPhaseDetailBanner(
                        cardKey: const Key('full_moon_detail_card'),
                        title: l10n.fullMoonBadge,
                        subtitle: l10n.fullMoonHighlightSubtitle(
                          NumeralFormatter.format(
                            lunarIllum.toStringAsFixed(1),
                            localeCode: settings.localeCode,
                            script: settings.numeralScript,
                          ),
                        ),
                        accent: const Color(0xFFFBBF24),
                        icon: Icons.brightness_3_rounded,
                        reduceMotion: reduceMotion,
                      ),
                    )
                  : isNewMoon
                  ? Padding(
                      key: const ValueKey('new_moon_detail_banner'),
                      padding: const EdgeInsetsDirectional.only(top: 14),
                      child: _LunarPhaseDetailBanner(
                        cardKey: const Key('new_moon_detail_card'),
                        title: l10n.newMoonBadge,
                        subtitle: l10n.newMoonHighlightSubtitle(
                          NumeralFormatter.format(
                            lunarIllum.toStringAsFixed(1),
                            localeCode: settings.localeCode,
                            script: settings.numeralScript,
                          ),
                        ),
                        accent: const Color(0xFF818CF8),
                        icon: Icons.dark_mode_rounded,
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
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.copyBothButton,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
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
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.openInConverter,
                      maxLines: 1,
                      softWrap: false,
                    ),
                  ),
                );

                if (constraints.maxWidth < 360) {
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

class _LunarPhaseDetailBanner extends StatefulWidget {
  const _LunarPhaseDetailBanner({
    required this.cardKey,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.icon,
    required this.reduceMotion,
  });

  final Key cardKey;
  final String title;
  final String subtitle;
  final Color accent;
  final IconData icon;
  final bool reduceMotion;

  @override
  State<_LunarPhaseDetailBanner> createState() =>
      _LunarPhaseDetailBannerState();
}

class _LunarPhaseDetailBannerState extends State<_LunarPhaseDetailBanner>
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
  void didUpdateWidget(covariant _LunarPhaseDetailBanner oldWidget) {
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
    final accent = widget.accent;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final alpha = (24 + 28 * _pulse.value).round();
          return Container(
            key: widget.cardKey,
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
                  accent.withAlpha(alpha),
                  const Color(0xFF94A3B8).withAlpha(18),
                ],
              ),
              border: Border.all(color: accent.withAlpha(110)),
            ),
            child: Row(
              children: [
                Transform.scale(
                  scale: widget.reduceMotion
                      ? 1.0
                      : (0.94 + 0.12 * _pulse.value),
                  child: Icon(widget.icon, size: 20, color: accent),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: accent,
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
