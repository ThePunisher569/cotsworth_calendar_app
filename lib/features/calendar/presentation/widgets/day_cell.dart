import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/astronomy/astronomy_service.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../../../tracker/presentation/bloc/tracker_cubit.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/calendar_event.dart';

/// Single day tile inside the 7×4 perpetual Cotsworth grid.
///
/// Uses cached formatters and isolates continuous Full Moon highlights inside
/// a dedicated [RepaintBoundary] so all 28 cells stay within a 60/120 Hz budget.
class DayCell extends StatefulWidget {
  const DayCell({
    super.key,
    required this.cotsworth,
    required this.gregorian,
    required this.isToday,
    required this.isSelected,
    this.onTap,
    this.onFullMoonTapped,
    this.onNewMoonTapped,
  });

  final RegularCotsworthDate cotsworth;
  final DateTime gregorian;
  final bool isToday;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onFullMoonTapped;
  final VoidCallback? onNewMoonTapped;

  @override
  State<DayCell> createState() => _DayCellState();
}

class _DayCellState extends State<DayCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final settings = SettingsCubit.of(context);
    final isSol = widget.cotsworth.month.isSol;
    final isWeekend =
        widget.cotsworth.weekdayIndex == 0 ||
        widget.cotsworth.weekdayIndex == 6;
    final gregLabel = CotsworthDateL10n.formatGregorian(
      widget.gregorian,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
      pattern: 'MMM d',
    );
    final fullGregLabel = CotsworthDateL10n.formatGregorian(
      widget.gregorian,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
      pattern: 'MMMM d, y',
    );
    final dayLabel = NumeralFormatter.formatInt(
      widget.cotsworth.day,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final allowHover = settings.enableWebHoverPreviews;
    final isSpacious = settings.gridDensity == CalendarGridDensity.spacious;
    final isFullMoon =
        settings.showIndianFestivalsAndPurnima &&
        AstronomyService.isFullMoonDay(widget.gregorian);
    final isNewMoon =
        settings.showIndianFestivalsAndPurnima &&
        !isFullMoon &&
        AstronomyService.isNewMoonDay(widget.gregorian);
    int trackerCount = 0;
    try {
      trackerCount = context.select<TrackerCubit, int>(
        (c) => c.state.countForDate(widget.gregorian),
      );
    } catch (_) {}

    // Gregorian month transition occurs on the 1st of a Gregorian month.
    final isMonthBoundary =
        widget.cotsworth.day > 1 && widget.gregorian.day == 1;

    final cotsFull = widget.cotsworth.localizedWithWeekday(
      l10n,
      customSolName: settings.customSolLabel,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );
    final semanticLabel =
        '$cotsFull. ${l10n.gregorianEquivalentLabel}: $fullGregLabel.'
        '${isFullMoon ? ' ${l10n.fullMoonBadge}.' : ''}'
        '${isNewMoon ? ' ${l10n.newMoonBadge}.' : ''}';

    final todayColor = AppTheme.todayAccent(context);
    const purnimaColor = Color(0xFFFBBF24);
    const newMoonColor = Color(0xFF818CF8);

    final Color tileBg;
    final Color numberColor;
    final Color gregColor;

    if (widget.isSelected && !widget.isToday) {
      tileBg = todayColor.withAlpha(30);
      numberColor = todayColor;
      gregColor = todayColor.withAlpha(200);
    } else if (_isHovered && !widget.isToday) {
      tileBg = theme.colorScheme.surfaceContainerHigh;
      numberColor = isSol
          ? AppTheme.solAccent(context)
          : theme.colorScheme.onSurface;
      gregColor = theme.colorScheme.onSurfaceVariant;
    } else if (isFullMoon && !widget.isToday) {
      tileBg = purnimaColor.withAlpha(22);
      numberColor = isSol
          ? AppTheme.solAccent(context)
          : theme.colorScheme.onSurface;
      gregColor = theme.colorScheme.onSurfaceVariant.withAlpha(210);
    } else if (isNewMoon && !widget.isToday) {
      tileBg = newMoonColor.withAlpha(20);
      numberColor = isSol
          ? AppTheme.solAccent(context)
          : theme.colorScheme.onSurface;
      gregColor = theme.colorScheme.onSurfaceVariant.withAlpha(210);
    } else {
      tileBg = Colors.transparent;
      numberColor = widget.isToday
          ? Colors.white
          : isSol
          ? AppTheme.solAccent(context)
          : isWeekend
          ? theme.colorScheme.onSurfaceVariant
          : theme.colorScheme.onSurface;
      gregColor = widget.isToday
          ? todayColor
          : theme.colorScheme.onSurfaceVariant.withAlpha(190);
    }

    final animDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 150);

    return Semantics(
      button: true,
      selected: widget.isSelected,
      label: semanticLabel,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedScale(
          scale:
              (!reduceMotion && allowHover && _isHovered && !widget.isSelected)
              ? 1.05
              : 1.0,
          duration: animDuration,
          curve: Curves.easeOutCubic,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                context.read<CalendarBloc>().add(
                  CalendarDateSelected(widget.cotsworth),
                );
                if (isFullMoon && widget.onFullMoonTapped != null) {
                  widget.onFullMoonTapped!();
                } else if (isNewMoon && widget.onNewMoonTapped != null) {
                  widget.onNewMoonTapped!();
                } else {
                  widget.onTap?.call();
                }
              },
              child: AnimatedContainer(
                duration: animDuration,
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: tileBg,
                  border: widget.isSelected && !widget.isToday
                      ? Border.all(color: todayColor.withAlpha(140), width: 1.5)
                      : isFullMoon && !widget.isToday
                      ? Border.all(
                          color: purnimaColor.withAlpha(115),
                          width: 1.1,
                        )
                      : isNewMoon && !widget.isToday
                      ? Border.all(
                          color: newMoonColor.withAlpha(115),
                          width: 1.1,
                        )
                      : null,
                ),
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    if (isFullMoon || isNewMoon)
                      Positioned.fill(
                        child: _LunarCellGlow(
                          reduceMotion: reduceMotion,
                          color: isFullMoon
                              ? const Color(0xFFFDE68A)
                              : newMoonColor,
                        ),
                      ),
                    Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        vertical: isSpacious ? 6 : 3,
                        horizontal: 2,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isFullMoon)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 1,
                                ),
                                child: Icon(
                                  Icons.circle,
                                  key: const Key('full_moon_cell_badge'),
                                  size: 6,
                                  color: widget.isToday
                                      ? Colors.white
                                      : purnimaColor,
                                ),
                              )
                            else if (isNewMoon)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(
                                  bottom: 1,
                                ),
                                child: Icon(
                                  Icons.dark_mode_rounded,
                                  key: const Key('new_moon_cell_badge'),
                                  size: 8,
                                  color: widget.isToday
                                      ? Colors.white
                                      : newMoonColor,
                                ),
                              )
                            else if (trackerCount > 0)
                              Container(
                                key: const Key('tracker_cell_dot'),
                                width: 5,
                                height: 5,
                                margin: const EdgeInsetsDirectional.only(
                                  bottom: 2,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.isToday
                                      ? Colors.white
                                      : theme.colorScheme.primary,
                                ),
                              )
                            else if (isMonthBoundary)
                              Container(
                                width: 4,
                                height: 4,
                                margin: const EdgeInsetsDirectional.only(
                                  bottom: 2,
                                ),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: widget.isToday
                                      ? todayColor
                                      : theme.colorScheme.tertiary,
                                ),
                              )
                            else
                              const SizedBox(height: 6),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: widget.isToday
                                    ? todayColor
                                    : Colors.transparent,
                              ),
                              child: SizedBox(
                                width: 30,
                                height: 30,
                                child: Center(
                                  child: Text(
                                    dayLabel,
                                    style: AppTheme.tabular(
                                      theme.textTheme.titleMedium?.copyWith(
                                        fontWeight:
                                            widget.isToday || widget.isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: numberColor,
                                        height: 1.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (settings.showGregorianSubtitles) ...[
                              const SizedBox(height: 2),
                              Text(
                                gregLabel,
                                style: AppTheme.tabular(
                                  theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 9.5,
                                    fontWeight: widget.isToday
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    letterSpacing: 0.1,
                                    color: gregColor,
                                  ),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LunarCellGlow extends StatefulWidget {
  const _LunarCellGlow({required this.reduceMotion, required this.color});

  final bool reduceMotion;
  final Color color;

  @override
  State<_LunarCellGlow> createState() => _LunarCellGlowState();
}

class _LunarCellGlowState extends State<_LunarCellGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (!widget.reduceMotion) {
      _controller.repeat(reverse: true);
    } else {
      _controller.value = 0.5;
    }
  }

  @override
  void didUpdateWidget(covariant _LunarCellGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.5;
    } else if (!widget.reduceMotion && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final alpha = (18 + (26 * _controller.value)).round();
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: RadialGradient(
                colors: [widget.color.withAlpha(alpha), Colors.transparent],
                radius: 0.85,
              ),
            ),
          );
        },
      ),
    );
  }
}
