import 'package:flutter_test/flutter_test.dart';

import 'package:cotsworth_calendar_app/core/notifications/notification_service.dart';
import 'package:cotsworth_calendar_app/features/tracker/domain/tracker_item.dart';

void main() {
  group('NotificationService Phase 04 Alerts & Topics', () {
    test('buildSchedulePlan schedules Moonrise and incomplete future trackers minus lead minutes', () {
      final nowUtc = DateTime.utc(2026, 11, 29, 6, 0);
      final plans = NotificationService.buildSchedulePlan(
        trackers: [
          TrackerItem(
            id: 'future_trk',
            title: 'Submit Cotsworth Brief',
            category: TrackerCategory.milestone,
            status: TrackerStatus.pending,
            startDateUtc: DateTime.utc(2026, 11, 29),
            deadlineUtc: DateTime.utc(2026, 11, 30, 12, 0),
            updatedAtUtc: nowUtc,
          ),
          TrackerItem(
            id: 'done_trk',
            title: 'Completed Task',
            category: TrackerCategory.habit,
            status: TrackerStatus.completed,
            startDateUtc: DateTime.utc(2026, 11, 29),
            deadlineUtc: DateTime.utc(2026, 12, 2, 12, 0),
            updatedAtUtc: nowUtc,
          ),
          TrackerItem(
            id: 'past_trk',
            title: 'Old Task',
            category: TrackerCategory.goal,
            status: TrackerStatus.pending,
            startDateUtc: DateTime.utc(2026, 11, 1),
            deadlineUtc: DateTime.utc(2026, 11, 10, 12, 0),
            updatedAtUtc: nowUtc,
          ),
        ],
        latitude: 19.0760,
        longitude: 72.8777,
        enableMoonrise: true,
        leadMinutes: 30,
        nowUtc: nowUtc,
      );

      final moonrisePlan = plans
          .where((p) => p.kind == AlertKind.moonrise)
          .toList();
      expect(moonrisePlan.length, equals(1));
      expect(moonrisePlan.single.triggerUtc.isBefore(nowUtc), isFalse);

      final trkPlans = plans
          .where((p) => p.kind == AlertKind.trackerDeadline)
          .toList();
      expect(trkPlans.length, equals(1));
      expect(trkPlans.single.title, contains('Submit Cotsworth Brief'));
      expect(
        trkPlans.single.triggerUtc,
        equals(DateTime.utc(2026, 11, 30, 11, 30)),
      );
    });

    test('syncScheduledAlerts cancels stale tracker and moonrise IDs and syncs year_day_events topic', () async {
      final scheduled = <ScheduledAlertPlan>[];
      final cancelled = <int>[];
      final topicCalls = <(String, bool)>[];
      final nowUtc = DateTime.utc(2026, 11, 29, 6, 0);

      final service = NotificationService(
        isWebOverride: false,
        clock: () => nowUtc,
        scheduleOverride: (plan) async => scheduled.add(plan),
        cancelOverride: (id) async => cancelled.add(id),
        topicSyncOverride: (topic, sub) async => topicCalls.add((topic, sub)),
      );

      final item = TrackerItem(
        id: 'trk_sync_1',
        title: 'Sprint Review',
        category: TrackerCategory.event,
        status: TrackerStatus.pending,
        startDateUtc: DateTime.utc(2026, 11, 29),
        deadlineUtc: DateTime.utc(2026, 12, 1, 15, 0),
        updatedAtUtc: nowUtc,
      );

      await service.syncSpecialDayTopic(true);
      await service.syncScheduledAlerts(
        trackers: [item],
        latitude: 19.0760,
        longitude: 72.8777,
        enableMoonrise: true,
        leadMinutes: 30,
      );

      expect(topicCalls.last, equals(('year_day_events', true)));
      expect(scheduled.any((p) => p.kind == AlertKind.trackerDeadline), isTrue);

      // Removing the tracker & disabling moonrise cancels both cleanly.
      await service.syncScheduledAlerts(
        trackers: const [],
        latitude: 19.0760,
        longitude: 72.8777,
        enableMoonrise: false,
        leadMinutes: 30,
      );
      expect(cancelled, contains(1001));
      expect(cancelled.length, greaterThanOrEqualTo(2));

      // Foreground banner stream emits messages smoothly.
      final banners = <NotificationBannerMessage>[];
      final sub = service.foregroundBanners.listen(banners.add);
      await service.showForegroundBanner(
        title: 'Year Day Tomorrow',
        body: 'Prepare for the 365th intercalary pause.',
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(banners.single.title, equals('Year Day Tomorrow'));

      await sub.cancel();
      await service.dispose();
    });
  });
}
