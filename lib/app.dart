import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/app_l10n_config.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/motion_cubit.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/auth/presentation/cubit/auth_state.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/calendar/data/calendar_cache_repository.dart';
import 'features/calendar/presentation/bloc/calendar_bloc.dart';
import 'features/calendar/presentation/bloc/sky_cubit.dart';
import 'features/converter/data/converter_history_repository.dart';
import 'features/converter/presentation/bloc/converter_cubit.dart';
import 'features/intro/intro_screen.dart';
import 'features/profile/data/profile_location_repository.dart';
import 'features/settings/data/datasources/local_settings_datasource.dart';
import 'features/settings/data/datasources/remote_settings_datasource.dart';
import 'features/settings/data/repositories/settings_repository_impl.dart';
import 'features/settings/domain/entities/app_settings.dart';
import 'features/settings/domain/repositories/settings_repository.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/settings_state.dart';
import 'features/splash/splash_screen.dart';
import 'features/tracker/data/tracker_repository.dart';
import 'features/tracker/domain/tracker_item.dart';
import 'features/tracker/presentation/bloc/tracker_cubit.dart';
import 'l10n/app_localizations.dart';
import 'shared/navigation/navigation_cubit.dart';
import 'shared/widgets/adaptive_scaffold.dart';
import 'shared/widgets/smooth_page_transitions.dart';

class CotsworthApp extends StatefulWidget {
  const CotsworthApp({
    super.key,
    required this.storage,
    this.showSplash = true,
    this.showIntro,
    this.enableAutoSkyFetch = true,
  });

  final LocalStorageService storage;
  final bool showSplash;
  final bool? showIntro;
  final bool enableAutoSkyFetch;

  @override
  State<CotsworthApp> createState() => _CotsworthAppState();
}

class _CotsworthAppState extends State<CotsworthApp> {
  late bool _splashComplete;
  late bool _introComplete;
  late final AuthRepository _authRepo;
  late final CalendarCacheRepository _calendarCache;
  late final ConverterHistoryRepository _converterHistory;
  late final SettingsRepository _settingsRepository;
  late final ProfileLocationRepository _profileLocationRepo;
  late final TrackerRepository _trackerRepo;
  late final NotificationService _notificationService;

  @override
  void initState() {
    super.initState();
    _splashComplete = !widget.showSplash;
    _introComplete = !(widget.showIntro ?? !widget.storage.hasSeenIntro);
    _authRepo = AuthRepository(widget.storage);
    _calendarCache = CalendarCacheRepository(widget.storage);
    _converterHistory = ConverterHistoryRepository(widget.storage);
    _profileLocationRepo = ProfileLocationRepository(widget.storage);
    _trackerRepo = TrackerRepository(widget.storage);
    _notificationService = NotificationService();
    _settingsRepository = SettingsRepositoryImpl(
      local: LocalSettingsDataSource(widget.storage),
      remote: RemoteSettingsDataSource(),
    );
  }

  @override
  void dispose() {
    _trackerRepo.dispose();
    _notificationService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LocalStorageService>.value(value: widget.storage),
        RepositoryProvider<AuthRepository>.value(value: _authRepo),
        RepositoryProvider<CalendarCacheRepository>.value(
          value: _calendarCache,
        ),
        RepositoryProvider<ConverterHistoryRepository>.value(
          value: _converterHistory,
        ),
        RepositoryProvider<ProfileLocationRepository>.value(
          value: _profileLocationRepo,
        ),
        RepositoryProvider<SettingsRepository>.value(
          value: _settingsRepository,
        ),
        RepositoryProvider<TrackerRepository>.value(value: _trackerRepo),
        RepositoryProvider<NotificationService>.value(
          value: _notificationService,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ThemeCubit(widget.storage)),
          BlocProvider(create: (_) => MotionCubit(widget.storage)),
          BlocProvider(
            create: (ctx) => SkyCubit(
              storage: widget.storage,
              themeCubit: ctx.read<ThemeCubit>(),
              locationRepository: _profileLocationRepo,
            ),
          ),
          BlocProvider(
            create: (ctx) => SettingsCubit(
              repository: _settingsRepository,
              themeCubit: ctx.read<ThemeCubit>(),
              motionCubit: ctx.read<MotionCubit>(),
              skyCubit: ctx.read<SkyCubit>(),
              initialAuthUser: _authRepo.getCurrentUser(),
              authChanges: _authRepo.authStateChanges(),
              onSpecialDayAlertsChanged: (enabled) async {
                await _notificationService.syncSpecialDayTopic(enabled);
                if (!ctx.mounted) return;
                final sky = ctx.read<SkyCubit>().state;
                await _notificationService.syncScheduledAlerts(
                  trackers: _trackerRepo.loadLocal(),
                  latitude: sky.astronomy.latitude,
                  longitude: sky.astronomy.longitude,
                  enableMoonrise: enabled,
                  leadMinutes: _settingsRepository
                      .loadLocal()
                      .trackerDefaultLeadMinutes,
                );
              },
            ),
          ),
          BlocProvider(create: (_) => AuthCubit(_authRepo)),
          BlocProvider(create: (_) => NavigationCubit()),
          BlocProvider(create: (_) => CalendarBloc(_calendarCache)),
          BlocProvider(create: (_) => ConverterCubit(_converterHistory)),
          BlocProvider(
            create: (ctx) => TrackerCubit(
              repository: _trackerRepo,
              initialAuthUser: _authRepo.getCurrentUser(),
              authChanges: _authRepo.authStateChanges(),
              onTrackersSynced: (List<TrackerItem> items) async {
                if (!ctx.mounted) return;
                final sky = ctx.read<SkyCubit>().state;
                final s = _settingsRepository.loadLocal();
                await _notificationService.syncScheduledAlerts(
                  trackers: items,
                  latitude: sky.astronomy.latitude,
                  longitude: sky.astronomy.longitude,
                  enableMoonrise: s.specialDayAlerts,
                  leadMinutes: s.trackerDefaultLeadMinutes,
                );
              },
            ),
          ),
        ],
        child: _VerificationLifecycleWatcher(
          child: BlocListener<AuthCubit, AuthState>(
            listener: (context, authState) {
              if (authState is AuthAuthenticated) {
                context.read<SettingsCubit>().syncAuthUser(
                  uid: authState.user.uid,
                  isGuest: authState.user.isGuest,
                );
                context.read<TrackerCubit>().setAuthContext(
                  uid: authState.user.uid,
                  isGuest: authState.user.isGuest,
                );
              } else {
                context.read<SettingsCubit>().syncAuthUser(
                  uid: null,
                  isGuest: true,
                );
                context.read<TrackerCubit>().setAuthContext(
                  uid: null,
                  isGuest: true,
                );
              }
            },
            child: BlocSelector<ThemeCubit, ThemeMode, ThemeMode>(
              selector: (mode) => mode,
              builder: (context, themeMode) {
                return BlocSelector<
                  SettingsCubit,
                  SettingsState,
                  ({
                    AppPalettePreset preset,
                    AppThemePreference pref,
                    AppLocaleCode locale,
                  })
                >(
                  selector: (s) => (
                    preset: s.settings.palettePreset,
                    pref: s.settings.themeModePref,
                    locale: s.settings.localeCode,
                  ),
                  builder: (context, settingsSlice) {
                    final effectiveThemeMode =
                        settingsSlice.pref == AppThemePreference.system
                        ? ThemeMode.system
                        : themeMode;

                    return MaterialApp(
                      scrollBehavior: const _AppScrollBehavior(),
                      onGenerateTitle: (context) =>
                          AppLocalizations.of(context).appTitle,
                      debugShowCheckedModeBanner: false,
                      locale: settingsSlice.locale.toLocale,
                      supportedLocales: AppL10nConfig.supportedLocales,
                      localizationsDelegates:
                          AppL10nConfig.localizationsDelegates,
                      theme: AppTheme.light(
                        preset: settingsSlice.preset,
                        localeCode: settingsSlice.locale,
                      ),
                      darkTheme: AppTheme.dark(
                        preset: settingsSlice.preset,
                        localeCode: settingsSlice.locale,
                      ),
                      themeMode: effectiveThemeMode,
                      builder: (context, child) => Directionality(
                        textDirection: settingsSlice.locale.isRtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        child: child ?? const SizedBox.shrink(),
                      ),
                      home: !_splashComplete
                          ? SplashScreen(
                              onCompleted: () {
                                if (mounted) {
                                  setState(() => _splashComplete = true);
                                }
                              },
                            )
                          : !_introComplete
                          ? IntroScreen(
                              onFinished: () {
                                widget.storage.setHasSeenIntro(true);
                                if (mounted) {
                                  setState(() => _introComplete = true);
                                }
                              },
                            )
                          : BlocBuilder<AuthCubit, AuthState>(
                              builder: (context, authState) {
                                return SmoothViewSwitcher(
                                  child: authState is AuthAuthenticated
                                      ? AdaptiveScaffold(
                                          key: const ValueKey('shell'),
                                          enableAutoSkyFetch:
                                              widget.enableAutoSkyFetch,
                                        )
                                      : const LoginScreen(
                                          key: ValueKey('login'),
                                        ),
                                );
                              },
                            ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Immediately re-checks Firebase email verification when the user returns to
/// the app after clicking a verification link in an email client or browser.
class _VerificationLifecycleWatcher extends StatefulWidget {
  const _VerificationLifecycleWatcher({required this.child});

  final Widget child;

  @override
  State<_VerificationLifecycleWatcher> createState() =>
      _VerificationLifecycleWatcherState();
}

class _VerificationLifecycleWatcherState
    extends State<_VerificationLifecycleWatcher> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onResume: () {
        if (!mounted) return;
        final cubit = context.read<AuthCubit>();
        final state = cubit.state;
        if (state is AuthAuthenticated && state.isVerifyingEmail) {
          cubit.checkEmailVerificationNow();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Enables horizontal swipe and drag gestures across touch, mouse, trackpad,
/// and stylus input devices (fixing Flutter Web desktop/responsive swipe tests).
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}
