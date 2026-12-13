import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppLocalStorageService Web/Wasm backend', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test(
      'initializes without calling Hive on Web/Wasm and persists caches',
      () async {
        final storage = await AppLocalStorageService.initialize(
          isWebOverride: true,
        );

        expect(storage.cachedEntryCount, 0);
        expect(storage.getLastViewedMonth(), isNull);
        expect(storage.getLastKnownLocation(), isNull);
        expect(storage.getConverterHistory(), isEmpty);

        await storage.saveLastViewedMonth(2026, 7);
        await storage.saveLastKnownLocation(18.5204, 73.8567);
        await storage.saveConverterHistory([
          <String, dynamic>{
            'direction': 'g2c',
            'input': '2026-06-18',
            'output': 'Sol 1, 2026',
          },
        ]);
        await storage.saveCachedWeather('18.5,73.9', <String, dynamic>{
          'temp': 29.5,
          'wmo': 1,
          'isDay': true,
          'condition': 'partlyCloudy',
          'ts': DateTime.utc(2026, 6, 18).toIso8601String(),
        });
        await storage.saveSettingsJson('settings.preferences_v1', '{"k":1}');

        // Reload with fresh service instance over same SharedPreferences mock.
        final reloaded = await AppLocalStorageService.initialize(
          isWebOverride: true,
        );
        expect(reloaded.getLastViewedMonth(), (year: 2026, monthNumber: 7));
        expect(reloaded.getLastKnownLocation(), (lat: 18.5204, lon: 73.8567));
        expect(reloaded.getConverterHistory().length, 1);
        expect(reloaded.getConverterHistory().first['output'], 'Sol 1, 2026');
        expect(reloaded.getCachedWeather('18.5,73.9')?['temp'], 29.5);
        expect(reloaded.getSettingsJson('settings.preferences_v1'), '{"k":1}');
        // 5 cache entries (last_year, last_month, sky_lat, sky_lon, weather) + 1 history = 6
        expect(reloaded.cachedEntryCount, 6);

        await reloaded.clearLocalCaches();
        expect(reloaded.cachedEntryCount, 0);
        expect(reloaded.getLastViewedMonth(), isNull);
        expect(reloaded.getConverterHistory(), isEmpty);
        // Clearing caches preserves user settings stored in SharedPreferences.
        expect(reloaded.getSettingsJson('settings.preferences_v1'), '{"k":1}');
      },
    );
  });
}
