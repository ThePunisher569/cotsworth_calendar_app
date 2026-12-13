import 'dart:math' as math;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/astronomy/astronomy_service.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/l10n/calendar_l10n_extensions.dart';
import '../../../../core/l10n/numeral_formatter.dart';
import '../../../../core/network/weather_service.dart';
import '../../../../core/permissions/location_notice_handler.dart';
import '../../../../core/permissions/location_permission_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/utils/responsive_layout.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/presentation/cubit/settings_cubit.dart';
import '../bloc/calendar_bloc.dart';
import '../bloc/sky_cubit.dart';

/// Dynamic location-aware celestial & live weather hero displayed above the
/// calendar grid.
///
/// - At night: renders a large animated Moon illustration aligned with the
///   observer's exact local visible phase & parallactic sky tilt angle, over
///   twinkling Lottie starlight.
/// - During daylight: switches smoothly to glowing Sun, Clouds, Rain, or Autumn
///   Lottie animations driven by live Open-Meteo weather.
/// - All continuous animation ticks are isolated inside [RepaintBoundary] layers.
class SkyHeroCard extends StatefulWidget {
  const SkyHeroCard({
    super.key,
    this.autoFetchOnMount = true,
    this.isWebOverride,
  });

  final bool autoFetchOnMount;
  final bool? isWebOverride;

  @override
  State<SkyHeroCard> createState() => _SkyHeroCardState();
}

class _SkyHeroCardState extends State<SkyHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _moonGlowController;

  @override
  void initState() {
    super.initState();
    _moonGlowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    if (widget.autoFetchOnMount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<SkyCubit>().loadOnAppLaunch();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MotionCubit.shouldReduceMotion(context, listen: true);
    if (reduce) {
      _moonGlowController.stop();
      _moonGlowController.value = 0.5;
    } else if (!_moonGlowController.isAnimating) {
      _moonGlowController.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _moonGlowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final screen = ResponsiveLayout.of(context);
    final isMobile = screen == ScreenSizeClass.mobile;
    final horizontalInset = switch (screen) {
      ScreenSizeClass.mobile => 12.0,
      ScreenSizeClass.tablet => 20.0,
      ScreenSizeClass.desktop => 16.0,
    };
    final reduceMotion = MotionCubit.shouldReduceMotion(context);
    final settings = SettingsCubit.of(context);
    final timePattern = settings.use24HourFormat ? 'HH:mm' : 'h:mm a';
    final selectedDate = context.select<CalendarBloc, CotsworthDate>(
      (bloc) => bloc.state.selectedDate,
    );
    final todayDate = context.select<CalendarBloc, CotsworthDate>(
      (bloc) => bloc.state.today,
    );
    final isViewingToday = selectedDate == todayDate;

    String fmtDigits(String raw) => NumeralFormatter.format(
      raw,
      localeCode: settings.localeCode,
      script: settings.numeralScript,
    );

    return LocationNoticeHandler.wrapWithListener(
      context,
      isWebOverride: widget.isWebOverride,
      child: BlocBuilder<SkyCubit, SkyState>(
        builder: (context, sky) {
          final isDay = sky.isDaylight;
          final showMoonHero = !isDay || !isViewingToday;
          final selectedGregorian = selectedDate.toGregorian();
          final localRef = sky.astronomy.instantUtc.toLocal();
          final selectedInstantUtc = isViewingToday
              ? sky.astronomy.instantUtc
              : DateTime(
                  selectedGregorian.year,
                  selectedGregorian.month,
                  selectedGregorian.day,
                  21,
                  localRef.minute,
                ).toUtc();
          final displayedAstronomy = isViewingToday
              ? sky.astronomy
              : AstronomyService.snapshot(
                  instantUtc: selectedInstantUtc,
                  latitude: sky.astronomy.latitude,
                  longitude: sky.astronomy.longitude,
                );
          final lunar = displayedAstronomy.lunar;
          final solar = displayedAstronomy.solarSnapshot;
          final weather = sky.weather;
          final condition = sky.effectiveCondition;

          final bool useSouthern = switch (settings.lunarHemisphere) {
            LunarHemisphere.southern => true,
            LunarHemisphere.northern => false,
            LunarHemisphere.auto => sky.astronomy.latitude < 0,
          };
          final double adjustedSkyTiltRad =
              useSouthern != (sky.astronomy.latitude < 0)
              ? lunar.localSkyTiltRad + math.pi
              : lunar.localSkyTiltRad;

          final isDarkTheme = theme.brightness == Brightness.dark;
          final List<Color> gradientColors = !showMoonHero
              ? (isDarkTheme
                    ? switch (condition) {
                        SkyWeatherCondition.rain || SkyWeatherCondition.storm =>
                          [const Color(0xFF0F1B33), const Color(0xFF192B48)],
                        SkyWeatherCondition.autumn => [
                          const Color(0xFF231A16),
                          const Color(0xFF332318),
                        ],
                        SkyWeatherCondition.cloudy || SkyWeatherCondition.fog =>
                          [const Color(0xFF1A2130), const Color(0xFF252E40)],
                        _ => [const Color(0xFF151E34), const Color(0xFF202B46)],
                      }
                    : switch (condition) {
                        SkyWeatherCondition.rain || SkyWeatherCondition.storm =>
                          [const Color(0xFFDBEAFE), const Color(0xFFBFDBFE)],
                        SkyWeatherCondition.autumn => [
                          const Color(0xFFFEF3C7),
                          const Color(0xFFFDE68A),
                        ],
                        SkyWeatherCondition.cloudy || SkyWeatherCondition.fog =>
                          [const Color(0xFFE2E8F0), const Color(0xFFCBD5E1)],
                        _ => [const Color(0xFFFFF7ED), const Color(0xFFFEF3C7)],
                      })
              : const [Color(0xFF0E1324), Color(0xFF1C1C2E)];

          final bool lightSurfaceHero = !showMoonHero && !isDarkTheme;
          final Color heroTextColor = lightSurfaceHero
              ? const Color(0xFF1E293B)
              : Colors.white;
          final Color heroSubtleColor = lightSurfaceHero
              ? const Color(0xFF475569)
              : const Color(0xFFCBD5E1);

          final needsPermissionHint =
              sky.permissionStatus == LocationAccessStatus.denied ||
              sky.permissionStatus == LocationAccessStatus.deniedForever ||
              sky.permissionStatus == LocationAccessStatus.serviceDisabled;

          final String locationCaption = sky.usingLiveLocation
              ? fmtDigits(sky.displayLocationLabel)
              : l10n.defaultSkyHint;

          final String solarTimingLabel;
          if (!showMoonHero && solar.sunsetUtc != null) {
            final formattedTime = fmtDigits(
              DateFormat(
                timePattern,
                settings.localeCode.code,
              ).format(solar.sunsetUtc!.toLocal()),
            );
            solarTimingLabel = l10n.sunsetAt(formattedTime);
          } else if (showMoonHero &&
              isViewingToday &&
              solar.sunriseUtc != null) {
            final formattedTime = fmtDigits(
              DateFormat(
                timePattern,
                settings.localeCode.code,
              ).format(solar.sunriseUtc!.toLocal()),
            );
            solarTimingLabel = l10n.sunriseAt(formattedTime);
          } else if (!isViewingToday) {
            solarTimingLabel = selectedDate.localizedFullDate(
              l10n,
              customSolName: settings.customSolLabel,
              localeCode: settings.localeCode,
              script: settings.numeralScript,
            );
          } else {
            solarTimingLabel = l10n.moonAltDeg(
              fmtDigits(lunar.altitudeDeg.toStringAsFixed(0)),
            );
          }

          final headerEyebrow = !isViewingToday
              ? l10n.selectedDayLunarTitle
              : showMoonHero
              ? l10n.liveLocalSkyNight
              : condition.label.toUpperCase();

          final illumRounded = fmtDigits(
            lunar.illuminationPercent.toStringAsFixed(0),
          );
          final illumPrecise = fmtDigits(
            lunar.illuminationPercent.toStringAsFixed(1),
          );

          return RepaintBoundary(
            child: AnimatedContainer(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              margin: EdgeInsetsDirectional.fromSTEB(
                horizontalInset,
                4,
                horizontalInset,
                8,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: gradientColors,
                ),
                border: Border.all(
                  color: lightSurfaceHero
                      ? const Color(0xFFD1D5DB).withAlpha(140)
                      : const Color(0xFF2C2C3E),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.all(isMobile ? 16 : 20),
                child: Row(
                  children: [
                    RepaintBoundary(
                      child: SizedBox(
                        width: isMobile ? 92 : 108,
                        height: isMobile ? 92 : 108,
                        child: AnimatedSwitcher(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 300),
                          child: !showMoonHero
                              ? _DayWeatherIllustration(
                                  key: ValueKey('day_${condition.name}'),
                                  condition: condition,
                                  reduceMotion: reduceMotion,
                                )
                              : _NightMoonIllustration(
                                  key: const ValueKey('moon_hero'),
                                  lunar: lunar,
                                  skyTiltRad: adjustedSkyTiltRad,
                                  glowAnimation: _moonGlowController,
                                  reduceMotion: reduceMotion,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  headerEyebrow,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontSize: 10,
                                    letterSpacing: settings.localeCode.isRtl
                                        ? 0.0
                                        : 0.9,
                                    fontWeight: FontWeight.w700,
                                    color: !showMoonHero
                                        ? const Color(0xFFFBBF24)
                                        : AppTheme.todayRed,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (weather != null)
                                Container(
                                  padding:
                                      const EdgeInsetsDirectional.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                  decoration: BoxDecoration(
                                    color: heroTextColor.withAlpha(18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    fmtDigits(
                                      settings.formatTemperature(
                                        weather.temperatureC,
                                      ),
                                    ),
                                    style: AppTheme.tabular(
                                      theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: heroTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            !showMoonHero
                                ? '${lunar.phaseName} · ${l10n.pctLit(illumRounded)}'
                                : lunar.phaseName,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: isMobile ? 18 : 21,
                              fontWeight: FontWeight.w700,
                              color: heroTextColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            !showMoonHero
                                ? '$solarTimingLabel · $locationCaption'
                                : '${l10n.illuminationPct(illumPrecise)} · $solarTimingLabel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: heroSubtleColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _ActionPill(
                                key: const Key('sync_sky_button'),
                                icon: sky.isRefreshing
                                    ? Icons.sync_rounded
                                    : needsPermissionHint
                                    ? Icons.location_off_outlined
                                    : Icons.my_location_rounded,
                                label: sky.isRefreshing
                                    ? l10n.syncingLabel
                                    : needsPermissionHint
                                    ? l10n.enableLocationLabel
                                    : l10n.refreshSkyLabel,
                                textColor: heroTextColor,
                                onTap: sky.isRefreshing
                                    ? null
                                    : () {
                                        context.read<SkyCubit>().loadLiveSky(
                                          requestPermission: true,
                                          forceWeatherRefresh: true,
                                        );
                                      },
                              ),
                              _ActionPill(
                                icon: sky.autoSolarTheme
                                    ? Icons.wb_twilight_rounded
                                    : Icons.brightness_medium_outlined,
                                label: sky.autoSolarTheme
                                    ? l10n.autoSolarOn
                                    : l10n.autoSolarOff,
                                textColor: heroTextColor,
                                onTap: () => context
                                    .read<SkyCubit>()
                                    .setAutoSolarTheme(!sky.autoSolarTheme),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({
    super.key,
    required this.icon,
    required this.label,
    required this.textColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color textColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: textColor.withAlpha(18),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 10,
            vertical: 5,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: textColor),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayWeatherIllustration extends StatelessWidget {
  const _DayWeatherIllustration({
    super.key,
    required this.condition,
    required this.reduceMotion,
  });

  final SkyWeatherCondition condition;
  final bool reduceMotion;

  String get _assetPath => switch (condition) {
    SkyWeatherCondition.clear => 'assets/animations/sun_glow.json',
    SkyWeatherCondition.partlyCloudy ||
    SkyWeatherCondition.cloudy ||
    SkyWeatherCondition.fog ||
    SkyWeatherCondition.snow => 'assets/animations/clouds.json',
    SkyWeatherCondition.rain ||
    SkyWeatherCondition.storm => 'assets/animations/rain.json',
    SkyWeatherCondition.autumn => 'assets/animations/autumn_breeze.json',
  };

  IconData get _fallbackIcon => switch (condition) {
    SkyWeatherCondition.clear => Icons.wb_sunny_rounded,
    SkyWeatherCondition.partlyCloudy => Icons.wb_cloudy_rounded,
    SkyWeatherCondition.cloudy ||
    SkyWeatherCondition.fog => Icons.cloud_rounded,
    SkyWeatherCondition.rain ||
    SkyWeatherCondition.storm => Icons.grain_rounded,
    SkyWeatherCondition.snow => Icons.ac_unit_rounded,
    SkyWeatherCondition.autumn => Icons.eco_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      _assetPath,
      fit: BoxFit.contain,
      animate: !reduceMotion,
      repeat: !reduceMotion,
      errorBuilder: (_, _, _) =>
          Icon(_fallbackIcon, size: 64, color: AppTheme.solAccent(context)),
    );
  }
}

class _NightMoonIllustration extends StatelessWidget {
  const _NightMoonIllustration({
    super.key,
    required this.lunar,
    required this.skyTiltRad,
    required this.glowAnimation,
    required this.reduceMotion,
  });

  final LunarSnapshot lunar;
  final double skyTiltRad;
  final Animation<double> glowAnimation;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const Key('sky_moon_illustration'),
      label:
          '${lunar.phaseName}, ${lunar.illuminationPercent.toStringAsFixed(1)}%',
      child: Stack(
        alignment: AlignmentDirectional.center,
        children: [
          Positioned.fill(
            child: Lottie.asset(
              'assets/animations/night_stars.json',
              fit: BoxFit.cover,
              animate: !reduceMotion,
              repeat: !reduceMotion,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          TweenAnimationBuilder<double>(
            key: const Key('moon_phase_tween'),
            tween: Tween<double>(end: lunar.phaseFraction),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            builder: (context, animatedPhase, _) {
              return CustomPaint(
                key: ValueKey(
                  'moon_phase_painter_${lunar.phaseFraction.toStringAsFixed(4)}',
                ),
                size: const Size.square(96),
                painter: _LiveMoonPhasePainter(
                  glowAnimation: glowAnimation,
                  phaseFraction: animatedPhase,
                  localSkyTiltRad: skyTiltRad,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LiveMoonPhasePainter extends CustomPainter {
  _LiveMoonPhasePainter({
    required this.glowAnimation,
    required this.phaseFraction,
    required this.localSkyTiltRad,
  }) : super(repaint: glowAnimation);

  final Animation<double> glowAnimation;
  final double phaseFraction;
  final double localSkyTiltRad;

  final Paint _haloPaint = Paint();
  final Paint _darkSidePaint = Paint()..color = const Color(0xFF1A2035);
  final Paint _rimPaint = Paint()
    ..color = const Color(0x8894A3B8)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.25;
  final Paint _litSidePaint = Paint();
  final Paint _craterPaint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.shortestSide / 2;
    final moonR = maxR * 0.68;
    final pulse = 0.85 + 0.15 * glowAnimation.value;
    final fullProximity = (1.0 - (phaseFraction - 0.5).abs() * 6.0).clamp(
      0.0,
      1.0,
    );

    // Pre-composed radial moonlight halo (warmer gold tint near Full Moon)
    final haloInner = Color.lerp(
      const Color(0xFFE2E8F0),
      const Color(0xFFFBBF24),
      fullProximity * 0.75,
    )!;
    final haloMid = Color.lerp(
      const Color(0xFF94A3B8),
      const Color(0xFFFDE68A),
      fullProximity * 0.65,
    )!;
    _haloPaint.shader = RadialGradient(
      colors: [
        haloInner.withAlpha(
          ((0.34 + 0.18 * fullProximity) * pulse * 255).round(),
        ),
        haloMid.withAlpha(
          ((0.12 + 0.10 * fullProximity) * pulse * 255).round(),
        ),
        Colors.transparent,
      ],
      stops: const [0.45, 0.78, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: maxR));
    canvas.drawCircle(center, maxR, _haloPaint);

    // Earthshine dark lunar hemisphere + crisp lunar limb rim for New Moon
    canvas.drawCircle(center, moonR, _darkSidePaint);
    canvas.drawCircle(center, moonR, _rimPaint);

    _litSidePaint.color = Color.lerp(
      const Color(0xFFF8FAFC),
      const Color(0xFFFEF3C7),
      fullProximity * 0.85,
    )!;
    _craterPaint.color = Color.lerp(
      const Color(0xFFCBD5E1),
      const Color(0xFFFDE68A),
      fullProximity * 0.75,
    )!;

    // Align bright limb with local observer horizon tilt
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(localSkyTiltRad);

    final path = _buildMoonPhasePath(moonR, phaseFraction);
    canvas.drawPath(path, _litSidePaint);

    // Subtle clipped craters inside lit area
    canvas.clipPath(path);
    canvas.drawCircle(
      Offset(-moonR * 0.25, -moonR * 0.2),
      moonR * 0.12,
      _craterPaint,
    );
    canvas.drawCircle(
      Offset(moonR * 0.2, moonR * 0.28),
      moonR * 0.16,
      _craterPaint,
    );
    canvas.drawCircle(
      Offset(moonR * 0.12, -moonR * 0.32),
      moonR * 0.08,
      _craterPaint,
    );
    canvas.restore();
  }

  Path _buildMoonPhasePath(double r, double phase) {
    final path = Path();
    if (phase <= 0.015 || phase >= 0.985) {
      return path; // New Moon: Earthshine disc only
    }
    if ((phase - 0.5).abs() <= 0.015) {
      return path..addOval(Rect.fromCircle(center: Offset.zero, radius: r));
    }

    final waxing = phase < 0.5;
    final cosAngle = math.cos(2 * math.pi * phase);
    final terminatorRx = r * cosAngle.abs();
    const steps = 24;
    final bool isGibbous = phase > 0.25 && phase < 0.75;

    path.addArc(
      Rect.fromCircle(center: Offset.zero, radius: r),
      -math.pi / 2,
      waxing ? math.pi : -math.pi,
    );

    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final theta = math.pi / 2 - t * math.pi;
      final y = r * math.sin(theta);
      final ellipseX = terminatorRx * math.cos(theta);
      final double dx;
      if (waxing) {
        dx = isGibbous ? -ellipseX : ellipseX;
      } else {
        dx = isGibbous ? ellipseX : -ellipseX;
      }
      path.lineTo(dx, y);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(covariant _LiveMoonPhasePainter oldDelegate) {
    return oldDelegate.phaseFraction != phaseFraction ||
        oldDelegate.localSkyTiltRad != localSkyTiltRad;
  }
}
