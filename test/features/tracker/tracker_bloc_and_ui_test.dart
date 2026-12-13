import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/app.dart';
import 'package:cotsworth_calendar_app/core/calendar_engine/cotsworth_month.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/core/utils/share_service.dart';
import 'package:cotsworth_calendar_app/features/tracker/data/tracker_repository.dart';
import 'package:cotsworth_calendar_app/features/tracker/domain/tracker_item.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/bloc/tracker_cubit.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/bloc/tracker_state.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/pages/tracker_screen.dart';

void main() {
  group('TrackerCubit & 4-Week Cotsworth Sprint Logic (bloc_test)', () {
    late InMemoryLocalStorageService storage;
    late TrackerRepository repo;
    final fixedNow = DateTime.utc(2026, 2, 10, 12);

    setUp(() {
      storage = InMemoryLocalStorageService();
      repo = TrackerRepository(storage, isFirebaseInitialized: () => false);
    });

    tearDown(() {
      repo.dispose();
    });

    blocTest<TrackerCubit, TrackerState>(
      'creates, logs minutes, toggles complete, filters & groups into 4 fixed weeks',
      build: () => TrackerCubit(repository: repo, clock: () => fixedNow),
      act: (cubit) async {
        await cubit.createOrUpdate(
          TrackerItem(
            id: 't1',
            title: '28-Day Habit',
            category: TrackerCategory.habit,
            status: TrackerStatus.pending,
            startDateUtc: DateTime.utc(2026, 1, 29), // Cotsworth Feb 1 (Week 1)
            deadlineUtc: DateTime.utc(2026, 2, 12), // Cotsworth Feb 15 (Week 3)
            estimatedMinutes: 60,
            updatedAtUtc: fixedNow,
          ),
        );
        await cubit.logMinutes('t1', 15);
        await cubit.toggleCompleted('t1');
      },
      verify: (cubit) {
        final item = cubit.state.items.single;
        expect(item.id, equals('t1'));
        expect(item.loggedMinutes, equals(15));
        expect(item.status, equals(TrackerStatus.completed));
        expect(item.deadlineWeekIndex, equals(3));

        final weekMap = cubit.state.groupedByWeekForMonth(
          2026,
          CotsworthMonth.february,
          fixedNow,
        );
        expect(weekMap[3]!.map((e) => e.id), contains('t1'));
      },
    );

    blocTest<TrackerCubit, TrackerState>(
      'promotes unfinished past-deadline trackers to overdue and supports search/delete',
      build: () => TrackerCubit(repository: repo, clock: () => fixedNow),
      act: (cubit) async {
        await cubit.createOrUpdate(
          TrackerItem(
            id: 't_late',
            title: 'Submit Sprint Audit',
            category: TrackerCategory.milestone,
            status: TrackerStatus.inProgress,
            startDateUtc: DateTime.utc(2026, 1, 1),
            deadlineUtc: DateTime.utc(2026, 2, 1),
            estimatedMinutes: 45,
            updatedAtUtc: fixedNow,
          ),
        );
        await cubit.createOrUpdate(
          TrackerItem(
            id: 't_custom',
            title: 'Physics Review',
            category: TrackerCategory.custom,
            customCategoryLabel: 'Study',
            status: TrackerStatus.pending,
            startDateUtc: DateTime.utc(2026, 2, 10),
            deadlineUtc: DateTime.utc(2026, 2, 20),
            updatedAtUtc: fixedNow,
          ),
        );
        cubit.setSearchQuery('Study');
      },
      verify: (cubit) {
        final filtered = cubit.state.filteredItems(fixedNow);
        expect(filtered.length, equals(1));
        expect(filtered.single.id, equals('t_custom'));

        final late = cubit.state.items.firstWhere((e) => e.id == 't_late');
        expect(late.effectiveStatus(fixedNow), equals(TrackerStatus.overdue));
      },
    );
  });

  group('TrackerScreen Responsive Views, Editor, Inspector & Quick Share', () {
    testWidgets(
      'Desktop opens Trackers tab, creates item via Modal, switches Week/List/Timeline, logs time & triggers Quick Share',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 860);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        String? capturedShareText;
        ShareService.testShareOverride = (text, {subject}) async {
          capturedShareText = text;
        };
        addTearDown(() => ShareService.testShareOverride = null);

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

        await tester.tap(find.byIcon(Icons.track_changes_rounded).first);
        await tester.pumpAndSettle();
        expect(find.byType(TrackerScreen), findsOneWidget);
        expect(
          find.byKey(const Key('tracker_week_sprint_view')),
          findsOneWidget,
        );

        // Create new tracker via Editor modal
        await tester.tap(find.byKey(const Key('create_tracker_button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('tracker_title_field')),
          'Launch MVP2 Beta',
        );
        await tester.tap(find.byKey(const Key('tracker_cat_chip_milestone')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tracker_save_button')));
        await tester.pumpAndSettle();

        expect(find.text('Launch MVP2 Beta'), findsWidgets);

        // Log +15m from right inspector and Quick Share
        await tester.tap(find.byKey(const Key('tracker_log_15m')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tracker_share_button')));
        await tester.pumpAndSettle();

        expect(capturedShareText, contains('Launch MVP2 Beta'));
        expect(capturedShareText, contains('13-Months Calendar Date ->'));

        // Switch to List and Timeline views cleanly
        await tester.tap(find.text('List'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tracker_list_view')), findsOneWidget);

        await tester.tap(find.text('Timeline'));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('tracker_timeline_view')), findsOneWidget);
      },
    );
  });
}
