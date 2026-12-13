import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import 'package:cotsworth_calendar_app/core/network/weather_service.dart';
import 'package:cotsworth_calendar_app/core/permissions/location_permission_service.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/core/theme/motion_cubit.dart';
import 'package:cotsworth_calendar_app/core/theme/theme_cubit.dart';
import 'package:cotsworth_calendar_app/features/calendar/data/calendar_cache_repository.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/bloc/calendar_bloc.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/bloc/sky_cubit.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/widgets/sky_hero_card.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/local_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/remote_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:cotsworth_calendar_app/l10n/app_localizations.dart';

class _NoOpWeatherService extends WeatherService {
  _NoOpWeatherService(super.storage);

  @override
  Future<WeatherSnapshot?> fetchWeather({
    required double latitude,
    required double longitude,
    bool forceRefresh = false,
  }) async => null;
}

void main() {
  group('LocationPermissionService Cross-Platform State Machine', () {
    test('returns serviceDisabled when GPS service is off', () async {
      final service = LocationPermissionService(
        isWebOverride: false,
        isServiceEnabledOverride: () async => false,
      );
      final res = await service.resolveLocation(requestIfNeeded: true);
      expect(res?.status, equals(LocationAccessStatus.serviceDisabled));
    });

    test('native Android/iOS transitions through denied -> granted', () async {
      var calls = 0;
      final service = LocationPermissionService(
        isWebOverride: false,
        isServiceEnabledOverride: () async => true,
        checkNativePermissionOverride: () async => ph.PermissionStatus.denied,
        requestNativePermissionOverride: () async {
          calls++;
          return ph.PermissionStatus.granted;
        },
        getCurrentCoordinatesOverride: () async =>
            (latitude: 19.0760, longitude: 72.8777),
      );
      final res = await service.resolveLocation(requestIfNeeded: true);
      expect(calls, equals(1));
      expect(res?.status, equals(LocationAccessStatus.granted));
      expect(res?.latitude, closeTo(19.0760, 0.001));
    });

    test(
      'native Android/iOS returns deniedForever and opens OS settings',
      () async {
        var openedApp = false;
        var openedGps = false;
        final service = LocationPermissionService(
          isWebOverride: false,
          isServiceEnabledOverride: () async => true,
          checkNativePermissionOverride: () async =>
              ph.PermissionStatus.permanentlyDenied,
          openAppSettingsOverride: () async {
            openedApp = true;
            return true;
          },
          openLocationSettingsOverride: () async {
            openedGps = true;
            return true;
          },
        );
        final res = await service.resolveLocation(requestIfNeeded: true);
        expect(res?.status, equals(LocationAccessStatus.deniedForever));
        expect(await service.openAppLocationSettings(), isTrue);
        expect(await service.openSystemLocationServices(), isTrue);
        expect(openedApp, isTrue);
        expect(openedGps, isTrue);
      },
    );

    test('Web transitions through deniedForever and returns false on open settings', () async {
      final service = LocationPermissionService(
        isWebOverride: true,
        isServiceEnabledOverride: () async => true,
        checkGeoPermissionOverride: () async =>
            LocationPermission.deniedForever,
      );
      final res = await service.resolveLocation(requestIfNeeded: true);
      expect(res?.status, equals(LocationAccessStatus.deniedForever));
      expect(await service.openAppLocationSettings(), isFalse);
      expect(await service.openSystemLocationServices(), isFalse);
    });
  });

  group('SkyCubit & SkyHeroCard Location Notice UI Flows', () {
    testWidgets(
      'manual mode emits exact Precise Location Toast and Use GPS action switches to live GPS',
      (tester) async {
        final storage = InMemoryLocalStorageService(darkMode: true);
        final themes = ThemeCubit(storage);
        final motion = MotionCubit(storage);
        await motion.setReduceMotion(true);
        final permService = LocationPermissionService(
          isWebOverride: false,
          isServiceEnabledOverride: () async => true,
          checkNativePermissionOverride: () async =>
              ph.PermissionStatus.granted,
          getCurrentCoordinatesOverride: () async =>
              (latitude: 19.0760, longitude: 72.8777),
        );
        final sky = SkyCubit(
          storage: storage,
          themeCubit: themes,
          locationService: permService,
          weatherService: _NoOpWeatherService(storage),
        );
        final repo = SettingsRepositoryImpl(
          local: LocalSettingsDataSource(storage),
          remote: RemoteSettingsDataSource(),
        );
        final settings = SettingsCubit(
          repository: repo,
          themeCubit: themes,
          motionCubit: motion,
          skyCubit: sky,
          statusAutoHideDuration: Duration.zero,
        );
        await settings.updateSettings(
          (s) => s.copyWith(
            locationMode: SkyLocationMode.manualCity,
            manualCity: 'Pune, India',
          ),
        );
        await sky.applyManualLocation(
          latitude: 18.5204,
          longitude: 73.8567,
          label: 'Pune, India',
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themes),
              BlocProvider.value(value: motion),
              BlocProvider.value(value: sky),
              BlocProvider.value(value: settings),
              BlocProvider(
                create: (_) => CalendarBloc(CalendarCacheRepository(storage)),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(body: SkyHeroCard(autoFetchOnMount: false)),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.byKey(const Key('sync_sky_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.text(
            'Your location is Pune, India. Please enable Precise Location to see live astronomical updates in your area.',
          ),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const Key('location_manual_use_gps_action')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(settings.current.locationMode, equals(SkyLocationMode.gps));
        expect(sky.state.isManualMode, isFalse);
        expect(sky.state.astronomy.latitude, closeTo(19.0760, 0.001));

        await settings.close();
        await sky.close();
      },
    );

    testWidgets(
      'Web deniedForever shows browser permission remediation dialog',
      (tester) async {
        final storage = InMemoryLocalStorageService(darkMode: true);
        final themes = ThemeCubit(storage);
        final motion = MotionCubit(storage);
        await motion.setReduceMotion(true);
        final permService = LocationPermissionService(
          isWebOverride: true,
          isServiceEnabledOverride: () async => true,
          checkGeoPermissionOverride: () async =>
              LocationPermission.deniedForever,
        );
        final sky = SkyCubit(
          storage: storage,
          themeCubit: themes,
          locationService: permService,
          weatherService: _NoOpWeatherService(storage),
        );

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider.value(value: themes),
              BlocProvider.value(value: motion),
              BlocProvider.value(value: sky),
              BlocProvider(
                create: (_) => CalendarBloc(CalendarCacheRepository(storage)),
              ),
            ],
            child: const MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: SkyHeroCard(autoFetchOnMount: false, isWebOverride: true),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        await tester.tap(find.byKey(const Key('sync_sky_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(
          find.byKey(const Key('web_location_permission_dialog')),
          findsOneWidget,
        );

        await sky.close();
      },
    );
  });
}
