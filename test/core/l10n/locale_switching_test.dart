import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/app.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/features/settings/domain/entities/app_settings.dart';

void main() {
  group('Live Locale Switching', () {
    testWidgets(
      'changing language in Settings switches active locale & directionality live across all 7 languages',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final storage = InMemoryLocalStorageService(
          guestLoggedIn: true,
          reduceMotion: true,
        );
        await tester.pumpWidget(
          CotsworthApp(
            key: UniqueKey(),
            storage: storage,
            showSplash: false,
            enableAutoSkyFetch: false,
          ),
        );
        await tester.pumpAndSettle();

        // Open Settings tab
        await tester.tap(find.byIcon(Icons.settings_rounded).first);
        await tester.pumpAndSettle();

        final expectations =
            <AppLocaleCode, ({String navCal, TextDirection dir})>{
              AppLocaleCode.fr: (navCal: 'Calendrier', dir: TextDirection.ltr),
              AppLocaleCode.pt: (navCal: 'Calendário', dir: TextDirection.ltr),
              AppLocaleCode.zh: (navCal: '日历', dir: TextDirection.ltr),
              AppLocaleCode.mr: (navCal: 'दिनदर्शिका', dir: TextDirection.ltr),
              AppLocaleCode.ur: (navCal: 'کیلنڈر', dir: TextDirection.rtl),
              AppLocaleCode.ar: (navCal: 'التقويم', dir: TextDirection.rtl),
              AppLocaleCode.en: (navCal: 'Calendar', dir: TextDirection.ltr),
            };

        for (final entry in expectations.entries) {
          final dropdownFinder = find.byKey(
            const Key('settings_language_dropdown'),
          );
          await tester.ensureVisible(dropdownFinder);
          await tester.tap(dropdownFinder);
          await tester.pumpAndSettle();

          await tester.tap(find.text(entry.key.displayName).last);
          await tester.pumpAndSettle();

          expect(find.text(entry.value.navCal), findsOneWidget);
          final dir = Directionality.of(
            tester.element(find.byType(Scaffold).first),
          );
          expect(dir, equals(entry.value.dir));
        }
      },
    );
  });
}
