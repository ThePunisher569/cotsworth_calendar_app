import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/core/theme/motion_cubit.dart';
import 'package:cotsworth_calendar_app/core/theme/theme_cubit.dart';
import 'package:cotsworth_calendar_app/features/calendar/presentation/bloc/sky_cubit.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/local_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/remote_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';
import 'package:cotsworth_calendar_app/features/settings/presentation/cubit/settings_cubit.dart';

class _RecordingRemoteSettingsDataSource extends RemoteSettingsDataSource {
  _RecordingRemoteSettingsDataSource({this.initialCloud});

  Map<String, dynamic>? initialCloud;
  String? lastSavedUid;
  Map<String, dynamic>? lastSavedCloudMap;

  @override
  Future<Map<String, dynamic>?> fetchPreferences(String uid) async =>
      initialCloud;

  @override
  Future<bool> savePreferences(String uid, model) async {
    lastSavedUid = uid;
    lastSavedCloudMap = model.toCloudMap();
    return true;
  }
}

void main() {
  group('SettingsCubit Split Persistence & Reactive Updates', () {
    test(
      'persists settings locally in Guest Mode and skips Firestore writes',
      () async {
        final storage = InMemoryLocalStorageService(darkMode: true);
        final themes = ThemeCubit(storage);
        final motion = MotionCubit(storage);
        final sky = SkyCubit(storage: storage, themeCubit: themes);
        final remote = _RecordingRemoteSettingsDataSource();
        final repo = SettingsRepositoryImpl(
          local: LocalSettingsDataSource(storage),
          remote: remote,
        );

        final cubit = SettingsCubit(
          repository: repo,
          themeCubit: themes,
          motionCubit: motion,
          skyCubit: sky,
          statusAutoHideDuration: Duration.zero,
        );

        await cubit.setPalettePreset(AppPalettePreset.lunarIndigo);
        await cubit.setLocaleCode(AppLocaleCode.ur);
        await cubit.setNumeralScript(NumeralScript.localeNative);
        await cubit.setReduceMotion(true);

        expect(
          cubit.current.palettePreset,
          equals(AppPalettePreset.lunarIndigo),
        );
        expect(cubit.current.isRtl, isTrue);
        expect(cubit.current.formatDigits('14'), equals('۱۴'));
        expect(motion.state, isTrue);
        expect(remote.lastSavedUid, isNull);

        // Reloading from local storage preserves all guest preferences
        final reloaded = repo.loadLocal();
        expect(reloaded.palettePreset, equals(AppPalettePreset.lunarIndigo));
        expect(reloaded.localeCode, equals(AppLocaleCode.ur));
        expect(reloaded.reduceMotion, isTrue);

        await cubit.close();
      },
    );

    test('syncs cloud-only fields to Firestore for Firebase users while isolating device-local keys', () async {
      final storage = InMemoryLocalStorageService(darkMode: true);
      final themes = ThemeCubit(storage);
      final motion = MotionCubit(storage);
      final sky = SkyCubit(storage: storage, themeCubit: themes);
      final remote = _RecordingRemoteSettingsDataSource(
        initialCloud: {
          'palettePreset': 'forestEmerald',
          'localeCode': 'ar',
          'temperatureUnit': 'fahrenheit',
        },
      );
      final repo = SettingsRepositoryImpl(
        local: LocalSettingsDataSource(storage),
        remote: remote,
      );

      final cubit = SettingsCubit(
        repository: repo,
        themeCubit: themes,
        motionCubit: motion,
        skyCubit: sky,
        statusAutoHideDuration: Duration.zero,
      );

      await cubit.syncAuthUser(uid: 'uid-99', isGuest: false);
      expect(cubit.state.isCloudSynced, isTrue);
      expect(
        cubit.current.palettePreset,
        equals(AppPalettePreset.forestEmerald),
      );
      expect(cubit.current.isRtl, isTrue);
      expect(cubit.current.formatTemperature(0), equals('32°F'));

      await cubit.updateSettings(
        (s) => s.copyWith(
          customSolLabel: 'Midyear Sol',
          gridDensity: CalendarGridDensity.spacious,
          hapticsEnabled: false,
        ),
      );

      expect(remote.lastSavedUid, equals('uid-99'));
      expect(
        remote.lastSavedCloudMap?['customSolLabel'],
        equals('Midyear Sol'),
      );
      // Device-local keys must NOT be synced to Firestore
      expect(remote.lastSavedCloudMap?.containsKey('gridDensity'), isFalse);
      expect(remote.lastSavedCloudMap?.containsKey('hapticsEnabled'), isFalse);

      // Theme mode update drives ThemeCubit
      await cubit.setThemePreference(AppThemePreference.light);
      expect(themes.state, equals(ThemeMode.light));

      await cubit.close();
    });
  });
}
