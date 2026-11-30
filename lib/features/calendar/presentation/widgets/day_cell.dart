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
  });

  final RegularCotsworthDate cotsworth;
  final DateTime gregorian;
  final bool isToday;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback? onFullMoonTapped;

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
        '${isFullMoon ? ' ${l10n.fullMoonBadge}.' : ''}';

    final todayColor = AppTheme.todayAccent(context);
    const purnimaColor = Color(0xFFFBBF24);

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
                      : null,
                ),
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    if (isFullMoon)
                      Positioned.fill(
                        child: _FullMoonCellGlow(reduceMotion: reduceMotion),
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
                                  size: 5,
                                  color: widget.isToday
                                      ? Colors.white
                                      : purnimaColor,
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

class _FullMoonCellGlow extends StatefulWidget {
  const _FullMoonCellGlow({required this.reduceMotion});

  final bool reduceMotion;

  @override
  State<_FullMoonCellGlow> createState() => _FullMoonCellGlowState();
}

class _FullMoonCellGlowState extends State<_FullMoonCellGlow>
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
  void didUpdateWidget(covariant _FullMoonCellGlow oldWidget) {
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
                colors: [
                  const Color(0xFFFDE68A).withAlpha(alpha),
                  Colors.transparent,
                ],
                radius: 0.85,
              ),
            ),
          );
        },
      ),
    );
  }
}
