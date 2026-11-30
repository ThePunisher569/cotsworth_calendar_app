import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/app.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/features/settings/data/datasources/local_settings_datasource.dart';
import 'package:cotsworth_calendar_app/features/settings/data/models/app_settings_model.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';

void main() {
  Future<void> pumpRtlLocale(
    WidgetTester tester, {
    required AppLocaleCode locale,
    required Size size,
    bool showIntro = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final storage = InMemoryLocalStorageService(
      guestLoggedIn: true,
      reduceMotion: true,
      hasSeenIntro: !showIntro,
    );
    await LocalSettingsDataSource(storage).save(
      AppSettingsModel.fromEntity(
        AppSettings(localeCode: locale, reduceMotion: true),
      ),
    );

    await tester.pumpWidget(
      CotsworthApp(
        key: UniqueKey(),
        storage: storage,
        showSplash: false,
        showIntro: showIntro,
        enableAutoSkyFetch: false,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('RTL Layout & Mirroring (Urdu & Arabic)', () {
    for (final locale in const [AppLocaleCode.ur, AppLocaleCode.ar]) {
      testWidgets(
        '${locale.code} renders RTL cleanly at 360x800 and 1440x900 without overflow',
        (tester) async {
          for (final size in const [Size(360, 800), Size(1440, 900)]) {
            await pumpRtlLocale(tester, locale: locale, size: size);

            final dir = Directionality.of(
              tester.element(find.byType(Scaffold).first),
            );
            expect(dir, equals(TextDirection.rtl));
            expect(tester.takeException(), isNull);

            // Visit Converter
            await tester.tap(find.byIcon(Icons.swap_horiz_rounded).first);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            // Visit Year Overview
            await tester.tap(find.byIcon(Icons.grid_view_rounded).first);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            // Visit Settings
            await tester.tap(find.byIcon(Icons.settings_rounded).first);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          }
        },
      );

      testWidgets('${locale.code} IntroScreen renders cleanly in RTL', (
        tester,
      ) async {
        await pumpRtlLocale(
          tester,
          locale: locale,
          size: const Size(390, 844),
          showIntro: true,
        );
        expect(tester.takeException(), isNull);
        final dir = Directionality.of(
          tester.element(find.byType(Scaffold).first),
        );
        expect(dir, equals(TextDirection.rtl));
      });
    }
  });
}
