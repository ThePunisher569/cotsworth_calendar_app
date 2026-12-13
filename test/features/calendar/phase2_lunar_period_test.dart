import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/app.dart';
import 'package:cotsworth_calendar_app/core/astronomy/astronomy_service.dart';
import 'package:cotsworth_calendar_app/core/calendar_engine/cotsworth_converter.dart';
import 'package:cotsworth_calendar_app/core/calendar_engine/cotsworth_date.dart';
import 'package:cotsworth_calendar_app/core/calendar_engine/cotsworth_month.dart';
import 'package:cotsworth_calendar_app/core/l10n/calendar_l10n_extensions.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/features/converter/converter_screen.dart';
import 'package:cotsworth_calendar_app/l10n/app_localizations.dart';

void main() {
  group('Phase 02 Lunar Cycles, Summary Weekday & Time Period Converter', () {
    test(
      'AstronomyService.isNewMoonDay & moonRiseSetForDay compute accurately',
      () {
        final newMoonDays = <DateTime>[];
        for (var d = 1; d <= 30; d++) {
          final day = DateTime.utc(2026, 11, d);
          if (AstronomyService.isNewMoonDay(day)) {
            newMoonDays.add(day);
          }
        }
        expect(newMoonDays.length, equals(1));
        expect(AstronomyService.isFullMoonDay(newMoonDays.first), isFalse);

        final riseSet = AstronomyService.moonRiseSetForDay(
          DateTime.utc(2026, 11, 29),
          latitude: 19.0760,
          longitude: 72.8777,
        );
        expect(
          riseSet.moonriseUtc != null || riseSet.moonsetUtc != null,
          isTrue,
        );

        final nextRise = AstronomyService.nextMoonriseUtc(
          fromUtc: DateTime.utc(2026, 11, 29, 0, 0),
          latitude: 19.0760,
          longitude: 72.8777,
        );
        expect(nextRise, isNotNull);
      },
    );

    testWidgets(
      'Mobile summary bar displays Cotsworth weekday + Gregorian weekday',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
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

        final today = DateTime.now();
        final todayCots = CotsworthConverter.fromGregorian(today);
        final ctx = tester.element(
          find.byKey(const Key('mobile_summary_date_row')),
        );
        final l10n = AppLocalizations.of(ctx);
        final summaryText = (tester.widget<Text>(
          find.byKey(const Key('mobile_summary_date_row')),
        )).data!;

        if (todayCots is RegularCotsworthDate) {
          final cotsShortDay = CotsworthDateL10n.weekdayShortByIndex(
            todayCots.weekdayIndex,
            l10n,
          );
          expect(summaryText, contains('$cotsShortDay,'));
        }
        expect(summaryText, contains(' · '));
      },
    );

    testWidgets(
      'New Moon DayCell shows badge, opens New Moon SpecialDaySheet & updates DayDetailSheet',
      (tester) async {
        tester.view.physicalSize = const Size(1440, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final storage = InMemoryLocalStorageService(
          guestLoggedIn: true,
          reduceMotion: true,
        );
        final novemberDays = CotsworthConverter.getMonthDays(
          2026,
          CotsworthMonth.november,
        );
        final newMoonEntry = novemberDays.firstWhere(
          (d) => AstronomyService.isNewMoonDay(d.gregorian),
        );
        await storage.saveLastViewedMonth(2026, CotsworthMonth.november.number);

        await tester.pumpWidget(
          CotsworthApp(
            key: UniqueKey(),
            storage: storage,
            showSplash: false,
            enableAutoSkyFetch: false,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('new_moon_cell_badge')), findsOneWidget);

        await tester.tap(find.text('${newMoonEntry.cotsworth.day}'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('special_new_moon_sheet')), findsOneWidget);
        await tester.tap(find.byKey(const Key('special_sheet_close_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('new_moon_detail_card')), findsOneWidget);
      },
    );

    testWidgets(
      'ConverterScreen Time Period tab computes Cotsworth & Gregorian breakdown',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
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

        // Navigate to Converter tab cleanly.
        await tester.tap(find.byIcon(Icons.swap_horiz_rounded).first);
        await tester.pumpAndSettle();
        expect(find.byType(ConverterScreen), findsOneWidget);

        await tester.tap(find.text('Time Period'));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('period_duration_panel')), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('period_start_field')),
          '2024-01-01',
        );
        await tester.enterText(
          find.byKey(const Key('period_end_field')),
          '2025-01-01',
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('period_total_days_badge')),
          findsOneWidget,
        );
        expect(find.text('366 Total Days'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('period_result_card')),
            matching: find.text('13'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
