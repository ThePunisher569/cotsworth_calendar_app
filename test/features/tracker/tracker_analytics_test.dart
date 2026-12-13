import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cotsworth_calendar_app/app.dart';
import 'package:cotsworth_calendar_app/core/storage/local_storage_service.dart';
import 'package:cotsworth_calendar_app/features/tracker/data/tracker_repository.dart';
import 'package:cotsworth_calendar_app/features/tracker/domain/tracker_item.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/analytics/analytics_calculator.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/analytics/analytics_pdf_exporter.dart';
import 'package:cotsworth_calendar_app/features/tracker/presentation/analytics/tracker_analytics_page.dart';

void main() {
  group('TrackerAnalyticsSummary & PDF Export', () {
    final nowUtc = DateTime.utc(2026, 2, 14, 12);
    final sampleItems = [
      TrackerItem(
        id: 'a1',
        title: 'Sprint Goal 1',
        category: TrackerCategory.goal,
        status: TrackerStatus.completed,
        startDateUtc: DateTime.utc(2026, 1, 29),
        deadlineUtc: DateTime.utc(2026, 2, 3), // Cotsworth Feb 6 (Wk 1)
        estimatedMinutes: 60,
        loggedMinutes: 60,
        updatedAtUtc: nowUtc,
      ),
      TrackerItem(
        id: 'a2',
        title: 'Habit Streak',
        category: TrackerCategory.habit,
        status: TrackerStatus.inProgress,
        startDateUtc: DateTime.utc(2026, 2, 1),
        deadlineUtc: DateTime.utc(2026, 2, 18), // Cotsworth Feb 21 (Wk 3)
        estimatedMinutes: 40,
        loggedMinutes: 20,
        updatedAtUtc: nowUtc,
      ),
      TrackerItem(
        id: 'a3',
        title: 'Overdue Milestone',
        category: TrackerCategory.milestone,
        status: TrackerStatus.pending,
        startDateUtc: DateTime.utc(2026, 1, 1),
        deadlineUtc: DateTime.utc(2026, 2, 1),
        estimatedMinutes: 100,
        loggedMinutes: 20,
        updatedAtUtc: nowUtc,
      ),
    ];

    test('computes accurate KPIs, completion %, accuracy & 4-week buckets', () {
      final summary = TrackerAnalyticsSummary.compute(
        sampleItems,
        nowUtc: nowUtc,
      );
      expect(summary.totalCount, equals(3));
      expect(summary.completedCount, equals(1));
      expect(summary.overdueCount, equals(1));
      expect(summary.completionPercent, closeTo(33.33, 0.1));
      expect(summary.totalEstimatedMinutes, equals(200));
      expect(summary.totalLoggedMinutes, equals(100));
      expect(summary.estimationAccuracyPercent, closeTo(50.0, 0.1));
      expect(summary.byWeek[1]?.completed, equals(1));
      expect(summary.byWeek[3]?.total, equals(1));
    });

    test(
      'buildReportPdf emits valid PDF bytes and share hook receives filename',
      () async {
        final summary = TrackerAnalyticsSummary.compute(
          sampleItems,
          nowUtc: nowUtc,
        );
        final bytes = await AnalyticsPdfExporter.buildReportPdf(
          items: sampleItems,
          summary: summary,
          generatedAtUtc: nowUtc,
        );
        expect(bytes.length, greaterThan(500));
        // PDF magic header "%PDF-"
        expect(String.fromCharCodes(bytes.take(5)), equals('%PDF-'));

        Uint8List? sharedBytes;
        String? sharedFilename;
        AnalyticsPdfExporter.testShareOverride = (b, name) async {
          sharedBytes = b;
          sharedFilename = name;
          return true;
        };
        addTearDown(() => AnalyticsPdfExporter.testShareOverride = null);

        final ok = await AnalyticsPdfExporter.exportAndShare(
          items: sampleItems,
          summary: summary,
          generatedAtUtc: nowUtc,
        );
        expect(ok, isTrue);
        expect(sharedFilename, equals('cotsworth_analytics_report.pdf'));
        expect(sharedBytes, isNotEmpty);
      },
    );
  });

  group('TrackerAnalyticsPage Responsive Charts & Export UI', () {
    testWidgets(
      'navigates from Trackers -> Analytics, renders 3 fl_chart cards with zero overflow & exports PDF',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final storage = InMemoryLocalStorageService(
          guestLoggedIn: true,
          reduceMotion: true,
        );
        final seedRepo = TrackerRepository(
          storage,
          isFirebaseInitialized: () => false,
        );
        final nowUtc = DateTime.now().toUtc();
        await seedRepo.upsertTracker(
          TrackerItem(
            id: 'ui_1',
            title: 'Lunar Meditation',
            category: TrackerCategory.habit,
            status: TrackerStatus.completed,
            startDateUtc: nowUtc,
            deadlineUtc: nowUtc,
            estimatedMinutes: 30,
            loggedMinutes: 30,
            updatedAtUtc: nowUtc,
          ),
          isGuest: true,
        );
        seedRepo.dispose();

        var exportedPdf = false;
        AnalyticsPdfExporter.testShareOverride = (_, _) async {
          exportedPdf = true;
          return true;
        };
        addTearDown(() => AnalyticsPdfExporter.testShareOverride = null);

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

        await tester.tap(
          find.byKey(const Key('open_tracker_analytics_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(TrackerAnalyticsPage), findsOneWidget);
        expect(find.byKey(const Key('analytics_kpi_total')), findsOneWidget);
        expect(
          find.byKey(const Key('analytics_category_chart_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('analytics_weekly_chart_card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const Key('analytics_effort_chart_card')),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('analytics_export_pdf_button')));
        await tester.pumpAndSettle();
        expect(exportedPdf, isTrue);
      },
    );
  });
}
