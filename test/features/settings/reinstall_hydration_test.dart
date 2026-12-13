import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/core/theme/motion_cubit.dart';
import 'package:cotsworth_calendar_app/core/theme/theme_cubit.dart';
import 'package:cotsworth_calendar_app/features/auth/domain/auth_user.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/bloc/sky_cubit.dart';
import 'package:cotsworth_calendar_app/features/profile/data/profile_location_repository.dart';
import 'package:cotsworth_calendar_app/features/profile/domain/user_location.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/local_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/remote_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/cubit/settings_cubit.dart';

class _InMemoryRemoteSettingsDataSource extends RemoteSettingsDataSource {
  _InMemoryRemoteSettingsDataSource(this.cloudByUid);

  final Map<String, Map<String, dynamic>> cloudByUid;

  @override
  Future<Map<String, dynamic>?> fetchPreferences(String uid) async =>
      cloudByUid[uid];

  @override
  Future<bool> savePreferences(String uid, model) async {
    cloudByUid[uid] = model.toCloudMap();
    return true;
  }
}

class _InMemoryProfileLocationRepository extends ProfileLocationRepository {
  _InMemoryProfileLocationRepository(super.storage)
    : super(isFirebaseInitialized: () => false);

  final Map<String, UserLocation> cloudLocations = {};

  @override
  Future<UserLocation?> fetchLocation({
    String? uid,
    required bool isGuest,
  }) async {
    if (!isGuest && uid != null && cloudLocations.containsKey(uid)) {
      final remote = cloudLocations[uid]!;
      await saveLocation(remote, uid: uid, isGuest: true);
      return remote;
    }
    return readLocal();
  }

  @override
  Future<void> saveLocation(
    UserLocation location, {
    String? uid,
    required bool isGuest,
  }) async {
    await super.saveLocation(location, uid: uid, isGuest: true);
    if (!isGuest && uid != null && uid.isNotEmpty) {
      cloudLocations[uid] = location;
    }
  }

  @override
  Future<void> clearLocation({String? uid, required bool isGuest}) async {
    await super.clearLocation(uid: uid, isGuest: true);
    if (!isGuest && uid != null && uid.isNotEmpty) {
      cloudLocations.remove(uid);
    }
  }
}

void main() {
  group('Reinstall & Sign-In Hydration (Settings + profile/location)', () {
    test('hydrates cloud settings, ThemeCubit, MotionCubit, and users/{uid}/profile/location on sign-in', () async {
      // Fresh app install: blank local storage.
      final freshStorage = InMemoryLocalStorageService(darkMode: false);
      final themes = ThemeCubit(freshStorage);
      final motion = MotionCubit(freshStorage);
      final locationRepo = _InMemoryProfileLocationRepository(freshStorage);
      locationRepo.cloudLocations['uid_aatif'] = UserLocation(
        label: 'Pune, India',
        latitude: 18.5204,
        longitude: 73.8567,
        source: LocationSource.manual,
        updatedAtUtc: DateTime.utc(2026, 11, 29, 10, 0),
      );

      final sky = SkyCubit(
        storage: freshStorage,
        themeCubit: themes,
        locationRepository: locationRepo,
      );

      final remote = _InMemoryRemoteSettingsDataSource({
        'uid_aatif': {
          'themeModePref': 'dark',
          'palettePreset': 'forestEmerald',
          'localeCode': 'fr',
          'numeralScript': 'western',
          'temperatureUnit': 'fahrenheit',
          'customSolLabel': 'Midyear',
          'locationMode': 'manualCity',
          'manualCity': 'Pune, India',
          'autoSolarTheme': false,
        },
      });
      final repo = SettingsRepositoryImpl(
        local: LocalSettingsDataSource(freshStorage),
        remote: remote,
      );

      final authStream = StreamController<AuthUser?>();
      final cubit = SettingsCubit(
        repository: repo,
        themeCubit: themes,
        motionCubit: motion,
        skyCubit: sky,
        authChanges: authStream.stream,
        statusAutoHideDuration: Duration.zero,
      );

      expect(cubit.current.localeCode, equals(AppLocaleCode.en));
      expect(themes.isDarkMode, isFalse);
      expect(motion.state, isFalse);

      // Simulate user signing into their Firebase account after reinstall.
      authStream.add(
        const AuthUser(
          uid: 'uid_aatif',
          username: 'Aatif',
          email: 'aatif@example.com',
          emailVerified: true,
          isGuest: false,
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(cubit.state.isCloudSynced, isTrue);
      expect(
        cubit.current.palettePreset,
        equals(AppPalettePreset.forestEmerald),
      );
      expect(cubit.current.localeCode, equals(AppLocaleCode.fr));
      expect(cubit.current.themeModePref, equals(AppThemePreference.dark));
      expect(cubit.current.locationMode, equals(SkyLocationMode.manualCity));
      expect(cubit.current.manualCity, equals('Pune, India'));
      expect(themes.isDarkMode, isTrue);
      expect(cubit.current.temperatureUnit, equals(TemperatureUnit.fahrenheit));
      expect(cubit.current.customSolLabel, equals('Midyear'));
      expect(motion.state, isFalse);

      // SkyCubit must also hydrate users/{uid}/profile/location coordinates.
      expect(sky.state.profileLocation?.label, equals('Pune, India'));
      expect(sky.state.astronomy.latitude, closeTo(18.5204, 0.0001));
      expect(sky.state.astronomy.longitude, closeTo(73.8567, 0.0001));
      expect(sky.state.isManualMode, isTrue);

      // Clearing saved location removes it both locally and remotely.
      await sky.clearSavedLocation();
      expect(locationRepo.cloudLocations.containsKey('uid_aatif'), isFalse);
      expect(sky.state.profileLocation, isNull);
      expect(sky.state.locationNotice, equals(SkyLocationNotice.cleared));

      await authStream.close();
      await cubit.close();
      await sky.close();
    });

    test('hydrates immediately when SettingsCubit starts with non-guest initialAuthUser', () async {
      final freshStorage = InMemoryLocalStorageService(darkMode: true);
      final themes = ThemeCubit(freshStorage);
      final motion = MotionCubit(freshStorage);
      final locationRepo = _InMemoryProfileLocationRepository(freshStorage);
      locationRepo.cloudLocations['uid_init'] = UserLocation(
        label: 'Tokyo, Japan',
        latitude: 35.6762,
        longitude: 139.6503,
        source: LocationSource.gps,
        updatedAtUtc: DateTime.utc(2026, 12, 1),
      );

      final sky = SkyCubit(
        storage: freshStorage,
        themeCubit: themes,
        locationRepository: locationRepo,
      );
      final remote = _InMemoryRemoteSettingsDataSource({
        'uid_init': {'palettePreset': 'solarAmber', 'localeCode': 'mr'},
      });
      final repo = SettingsRepositoryImpl(
        local: LocalSettingsDataSource(freshStorage),
        remote: remote,
      );

      final cubit = SettingsCubit(
        repository: repo,
        themeCubit: themes,
        motionCubit: motion,
        skyCubit: sky,
        initialAuthUser: const AuthUser(
          uid: 'uid_init',
          username: 'Tester',
          email: 'tester@example.com',
          emailVerified: true,
          isGuest: false,
        ),
        statusAutoHideDuration: Duration.zero,
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(cubit.current.palettePreset, equals(AppPalettePreset.solarAmber));
      expect(cubit.current.localeCode, equals(AppLocaleCode.mr));
      expect(sky.state.profileLocation?.label, equals('Tokyo, Japan'));

      await cubit.close();
      await sky.close();
    });
  });
}
