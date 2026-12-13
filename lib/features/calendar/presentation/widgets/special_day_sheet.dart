import 'dart:math' as math;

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
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/navigation/navigation_cubit.dart';
import '../../../converter/presentation/bloc/converter_cubit.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/sky_cubit.dart';

/// Dedicated celebratory modal sheet opened when tapping a Full Moon (Purnima)
/// calendar cell or an Intercalary Day (`Leap Day` / `Year Day`) card.
class SpecialDaySheet extends StatefulWidget {
  const SpecialDaySheet({
    super.key,
    required this.date,
    required this.isFullMoon,
    this.isNewMoon = false,
  });

  final CotsworthDate date;
  final bool isFullMoon;
  final bool isNewMoon;

  static Future<void> show(
    BuildContext context, {
    required CotsworthDate date,
    required bool isFullMoon,
    bool isNewMoon = false,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 600) {
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) => SafeArea(
          child: SingleChildScrollView(
            child: SpecialDaySheet(
              date: date,
              isFullMoon: isFullMoon,
              isNewMoon: isNewMoon,
            ),
          ),
        ),
      );
    }

    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: AppLocalizations.of(context).actionClose,
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(20),
            child: Material(
              color: Colors.transparent,
              child: SpecialDaySheet(
                date: date,
                isFullMoon: isFullMoon,
                isNewMoon: isNewMoon,
              ),
            ),
          ),
        ),
      ),
      transitionBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<SpecialDaySheet> createState() => _SpecialDaySheetState();
}

class _SpecialDaySheetState extends State<SpecialDaySheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MotionCubit.shouldReduceMotion(context, listen: true);
    if (reduce) {
      _glowController.stop();
      _glowController.value = 0.5;
    } else if (!_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = SettingsCubit.of(context);
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final date = widget.date;
    final greg = date.toGregorian();
    final isIntercalary = date.isIntercalary;
    final isNewMoonEffective =
        !isIntercalary && !widget.isFullMoon && widget.isNewMoon;
    final isLunarHero = widget.isFullMoon || isNewMoonEffective;

    double lat = 20.5937;
    double lon = 78.9629;
    try {
      final astro = context.read<SkyCubit>().state.astronomy;
      lat = astro.latitude;
      lon = astro.longitude;
    } catch (_) {}

    final lunar = AstronomyService.snapshot(
      instantUtc: DateTime.utc(greg.year, greg.month, greg.day, 12),
      latitude: lat,
      longitude: lon,
    ).lunar;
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
    final illumPct = NumeralFormatter.format(
      lunar.illuminationPercent.toStringAsFixed(1),
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    final cotsFormatted = date.localizedWithWeekday(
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

    const goldAccent = Color(0xFFFBBF24);
    const newMoonAccent = Color(0xFF94A3B8);
    final intercalaryAccent = AppTheme.intercalaryAccent(context);
    final accent = widget.isFullMoon
        ? goldAccent
        : isNewMoonEffective
        ? newMoonAccent
        : intercalaryAccent;

    final heroGradient = widget.isFullMoon
        ? const [Color(0xFF0E1324), Color(0xFF1F223B)]
        : isNewMoonEffective
        ? const [Color(0xFF0A0D1A), Color(0xFF161B33)]
        : [
            intercalaryAccent.withAlpha(36),
            AppTheme.solAccent(context).withAlpha(24),
          ];

    final eyebrow = isIntercalary
        ? l10n.specialIntercalaryEyebrow
        : isNewMoonEffective
        ? l10n.specialNewMoonEyebrow
        : l10n.specialFullMoonEyebrow;
    final headline = date is LeapDay
        ? l10n.leapDay
        : date is YearDay
        ? l10n.yearDay
        : isNewMoonEffective
        ? l10n.specialNewMoonHeadline
        : l10n.specialFullMoonHeadline;
    final description = date is LeapDay
        ? l10n.specialLeapDayDescription
        : date is YearDay
        ? l10n.specialYearDayDescription
        : isNewMoonEffective
        ? l10n.specialNewMoonDescription(illumPct)
        : l10n.specialFullMoonDescription(illumPct);

    return Card(
      key: Key(
        isIntercalary
            ? 'special_intercalary_sheet'
            : isNewMoonEffective
            ? 'special_new_moon_sheet'
            : 'special_full_moon_sheet',
      ),
      margin: const EdgeInsetsDirectional.all(12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: accent.withAlpha(120), width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Celestial / Intercalary Hero Header with subtle twinkling stardust
          Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: heroGradient,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    key: Key(
                      isIntercalary
                          ? 'special_intercalary_celebration_painter'
                          : 'special_lunar_stardust_painter',
                    ),
                    painter: _CelestialStardustPainter(
                      animation: _glowController,
                      accentColor: accent,
                      isCelebratory: isIntercalary,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 20, 12, 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RepaintBoundary(
                      child: SizedBox(
                        width: 82,
                        height: 82,
                        child: isLunarHero
                            ? CustomPaint(
                                painter: _SpecialLunarDiscPainter(
                                  glowAnimation: _glowController,
                                  isNewMoon: isNewMoonEffective,
                                ),
                              )
                            : AnimatedBuilder(
                                animation: _glowController,
                                builder: (context, _) {
                                  final scale = reduceMotion
                                      ? 1.0
                                      : 0.94 + 0.08 * _glowController.value;
                                  return Transform.scale(
                                    scale: scale,
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: intercalaryAccent.withAlpha(36),
                                        border: Border.all(
                                          color: intercalaryAccent.withAlpha(
                                            140,
                                          ),
                                          width: 2,
                                        ),
                                      ),
                                      child: Icon(
                                        date is LeapDay
                                            ? Icons.add_circle_outline_rounded
                                            : Icons.celebration_outlined,
                                        size: 38,
                                        color: intercalaryAccent,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent,
                              fontSize: 10,
                              letterSpacing: settings.localeCode.isRtl
                                  ? 0.0
                                  : 0.85,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            headline,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: isLunarHero
                                  ? Colors.white
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withAlpha(28),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: accent.withAlpha(90)),
                            ),
                            child: Text(
                              isIntercalary
                                  ? l10n.specialOutOfWeekLabel
                                  : l10n.illuminationPct(illumPct),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: accent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('special_sheet_close_button'),
                      tooltip: l10n.actionClose,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: isLunarHero
                            ? Colors.white70
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          // Details Body
          Padding(
            padding: const EdgeInsetsDirectional.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  description,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.cotsworthDateLabel.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  cotsFormatted,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.gregorianEquivalentLabel.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  gregFormatted,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isLunarHero) ...[
                  const SizedBox(height: 10),
                  Text(
                    l10n.lunarRiseSetLabel.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 10,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${l10n.moonriseAt(formatClock(riseSet.moonriseUtc))} · '
                    '${l10n.moonsetAt(formatClock(riseSet.moonsetUtc))}',
                    style: AppTheme.tabular(
                      theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.yearProgressLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontSize: 10,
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
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(
                      label: Text(l10n.dayOfYearLabel(dayNumStr, totalDaysStr)),
                      visualDensity: VisualDensity.compact,
                    ),
                    if (date.isLeapYear)
                      Chip(
                        label: Text(l10n.leapYearBadge),
                        visualDensity: VisualDensity.compact,
                      ),
                    Chip(
                      label: Text(
                        widget.isFullMoon
                            ? l10n.fullMoonBadge
                            : isNewMoonEffective
                            ? l10n.newMoonBadge
                            : date.localizedCycleLabel(l10n),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('special_copy_both_button'),
                      onPressed: () {
                        final text = DateClipboardFormatter.formatCopyBoth(
                          gregorian: greg,
                          cotsworth: date,
                          actualDateLabel: l10n.actualCalendarDateHeader,
                          fixedDateLabel: l10n.fixedCalendarDateHeader,
                          formattedGregorian: gregFormatted,
                          formattedCotsworth: cotsFormatted,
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
                      label: Text(
                        l10n.copyBothButton,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    FilledButton.tonalIcon(
                      key: const Key('special_open_converter_button'),
                      onPressed: () {
                        context.read<ConverterCubit>().openFromCalendar(date);
                        context.read<NavigationCubit>().select(
                          AppDestination.convert,
                        );
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.swap_horiz_rounded, size: 17),
                      label: Text(
                        l10n.openInConverter,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialLunarDiscPainter extends CustomPainter {
  _SpecialLunarDiscPainter({
    required this.glowAnimation,
    required this.isNewMoon,
  }) : super(repaint: glowAnimation);

  final Animation<double> glowAnimation;
  final bool isNewMoon;
  final Paint _haloPaint = Paint();
  final Paint _discPaint = Paint()..color = const Color(0xFFFEF3C7);
  final Paint _craterPaint = Paint()..color = const Color(0xFFFDE68A);
  final Paint _darkDiscPaint = Paint()..color = const Color(0xFF14192E);
  final Paint _rimPaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.0
    ..color = const Color(0xFF94A3B8);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.shortestSide / 2;
    final moonR = maxR * 0.62;
    final pulse = 0.8 + 0.2 * glowAnimation.value;

    if (isNewMoon) {
      _haloPaint.shader = RadialGradient(
        colors: [
          Color.fromRGBO(148, 163, 184, 0.40 * pulse),
          Color.fromRGBO(129, 140, 248, 0.16 * pulse),
          Colors.transparent,
        ],
        stops: const [0.46, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: maxR));
      canvas.drawCircle(center, maxR, _haloPaint);
      canvas.drawCircle(center, moonR, _darkDiscPaint);
      canvas.drawCircle(center, moonR, _rimPaint);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: moonR - 1),
        -math.pi * 0.35,
        math.pi * 0.75,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFE2E8F0).withAlpha(180),
      );
      return;
    }

    _haloPaint.shader = RadialGradient(
      colors: [
        Color.fromRGBO(251, 191, 36, 0.55 * pulse),
        Color.fromRGBO(253, 230, 138, 0.20 * pulse),
        Colors.transparent,
      ],
      stops: const [0.42, 0.78, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, _haloPaint);
    canvas.drawCircle(center, moonR, _discPaint);
    canvas.drawCircle(
      center + Offset(-moonR * 0.28, -moonR * 0.2),
      moonR * 0.14,
      _craterPaint,
    );
    canvas.drawCircle(
      center + Offset(moonR * 0.22, moonR * 0.26),
      moonR * 0.18,
      _craterPaint,
    );
    canvas.drawCircle(
      center + Offset(moonR * 0.15, -moonR * 0.3),
      moonR * 0.09,
      _craterPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SpecialLunarDiscPainter oldDelegate) =>
      oldDelegate.isNewMoon != isNewMoon;
}

class _CelestialStardustPainter extends CustomPainter {
  _CelestialStardustPainter({
    required this.animation,
    required this.accentColor,
    required this.isCelebratory,
  }) : super(repaint: animation);

  final Animation<double> animation;
  final Color accentColor;
  final bool isCelebratory;
  final Paint _dotPaint = Paint();

  static const _points = [
    Offset(0.10, 0.22),
    Offset(0.26, 0.76),
    Offset(0.42, 0.18),
    Offset(0.58, 0.82),
    Offset(0.73, 0.28),
    Offset(0.86, 0.66),
    Offset(0.92, 0.20),
    Offset(0.18, 0.46),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final phase = animation.value;
    for (var i = 0; i < _points.length; i++) {
      final p = _points[i];
      final twinkle =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin(phase * math.pi * 2 + i));
      final dx = p.dx * size.width;
      final dy =
          (p.dy * size.height) +
          (isCelebratory ? math.sin(phase * math.pi * 2 + i) * 3 : 0);
      final r = isCelebratory && i.isEven ? 2.4 : 1.6;
      _dotPaint.color = (i % 3 == 0 ? accentColor : Colors.white).withAlpha(
        (twinkle * (isCelebratory ? 160 : 120)).round(),
      );
      canvas.drawCircle(Offset(dx, dy), r, _dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelestialStardustPainter oldDelegate) =>
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isCelebratory != isCelebratory;
}
