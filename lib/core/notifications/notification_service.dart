import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../features/tracker/domain/tracker_item.dart';
import '../astronomy/astronomy_service.dart';
import '../config/app_env.dart';

enum AlertKind { moonrise, trackerDeadline, trackerOverdue, specialDay }

class ScheduledAlertPlan extends Equatable {
  const ScheduledAlertPlan({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.triggerUtc,
  });

  final int id;
  final AlertKind kind;
  final String title;
  final String body;
  final DateTime triggerUtc;

  @override
  List<Object?> get props => [id, kind, title, body, triggerUtc];
}

class NotificationBannerMessage extends Equatable {
  const NotificationBannerMessage({
    required this.title,
    required this.body,
    required this.kind,
  });

  final String title;
  final String body;
  final AlertKind kind;

  @override
  List<Object?> get props => [title, body, kind];
}

/// Cross-platform notifications orchestrator managing local Moonrise alerts,
/// Tracker deadline schedules, foreground in-app FCM banners, Web Push VAPID
/// registration, and `year_day_events` FCM topic subscriptions.
class NotificationService {
  NotificationService({
    FlutterLocalNotificationsPlugin? localPlugin,
    DateTime Function()? clock,
    this.isWebOverride,
    this.requestPermissionOverride,
    this.scheduleOverride,
    this.cancelOverride,
    this.topicSyncOverride,
  }) : _plugin = localPlugin ?? FlutterLocalNotificationsPlugin(),
       _clock = clock ?? DateTime.now;

  static const int _moonriseId = 1001;
  static const String specialDaysFcmTopic = 'year_day_events';

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _clock;
  final bool? isWebOverride;
  final Future<bool> Function()? requestPermissionOverride;
  final Future<void> Function(ScheduledAlertPlan plan)? scheduleOverride;
  final Future<void> Function(int id)? cancelOverride;
  final Future<void> Function(String topic, bool subscribe)? topicSyncOverride;

  final StreamController<NotificationBannerMessage> _bannerController =
      StreamController<NotificationBannerMessage>.broadcast();
  final Set<int> _scheduledTrackerIds = <int>{};

  bool _initialized = false;
  bool _tzInitialized = false;
  StreamSubscription<RemoteMessage>? _fcmForegroundSub;

  bool get _isWeb => isWebOverride ?? kIsWeb;
  Stream<NotificationBannerMessage> get foregroundBanners =>
      _bannerController.stream;

  void _ensureTimezones() {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    _tzInitialized = true;
  }

  /// Computes deterministic upcoming alert schedule timestamps in pure Dart.
  static List<ScheduledAlertPlan> buildSchedulePlan({
    required List<TrackerItem> trackers,
    required double latitude,
    required double longitude,
    required bool enableMoonrise,
    required int leadMinutes,
    required DateTime nowUtc,
  }) {
    final plans = <ScheduledAlertPlan>[];
    final safeLead = leadMinutes.clamp(0, 1440);

    if (enableMoonrise) {
      final riseUtc = AstronomyService.nextMoonriseUtc(
        fromUtc: nowUtc,
        latitude: latitude,
        longitude: longitude,
      );
      if (riseUtc != null) {
        final trigger = riseUtc.subtract(
          Duration(minutes: safeLead.clamp(0, 60)),
        );
        if (!trigger.isBefore(nowUtc)) {
          final localRise = riseUtc.toLocal();
          final hh = localRise.hour.toString().padLeft(2, '0');
          final mm = localRise.minute.toString().padLeft(2, '0');
          plans.add(
            ScheduledAlertPlan(
              id: _moonriseId,
              kind: AlertKind.moonrise,
              title: 'Upcoming Moonrise',
              body: 'Moonrise around $hh:$mm at your location.',
              triggerUtc: trigger,
            ),
          );
        }
      }
    }

    for (final item in trackers) {
      if (item.status == TrackerStatus.completed) continue;
      final d = item.deadlineUtc;
      final anchorUtc = (d.hour == 0 && d.minute == 0 && d.second == 0)
          ? DateTime(d.year, d.month, d.day, 9, 0).toUtc()
          : d.toUtc();
      final trigger = anchorUtc.subtract(Duration(minutes: safeLead));
      if (!trigger.isBefore(nowUtc)) {
        final detId = 2000 + (item.id.hashCode.abs() % 899);
        plans.add(
          ScheduledAlertPlan(
            id: detId,
            kind: AlertKind.trackerDeadline,
            title: 'Tracker Reminder: ${item.title}',
            body: 'Due on ${item.deadlineCotsworth.formatFull()}.',
            triggerUtc: trigger,
          ),
        );
      }
    }

    return plans;
  }

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _ensureTimezones();

    if (!_isWeb) {
      try {
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('@mipmap/ic_launcher'),
            iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            macOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false,
            ),
            linux: LinuxInitializationSettings(
              defaultActionName: 'Open Cotsworth Calendar',
            ),
            windows: WindowsInitializationSettings(
              appName: '13-Months Calendar',
              appUserModelId: 'com.aatif.cotsworthCalendarApp',
              guid: 'f2a4a714-988e-4821-b41c-911e7d538e42',
            ),
          ),
        );
      } catch (_) {
        // Safely ignore when running in headless widget tests without channels.
      }
    }

    if (Firebase.apps.isNotEmpty) {
      try {
        _fcmForegroundSub ??= FirebaseMessaging.onMessage.listen((msg) {
          final title = msg.notification?.title ?? '13-Months Calendar';
          final body = msg.notification?.body ?? '';
          if (!_bannerController.isClosed) {
            _bannerController.add(
              NotificationBannerMessage(
                title: title,
                body: body,
                kind: AlertKind.specialDay,
              ),
            );
          }
        });
      } catch (_) {}
    }
  }

  Future<bool> requestPermission() async {
    final override = requestPermissionOverride;
    if (override != null) {
      return override();
    }
    await initialize();
    var granted = true;

    if (Firebase.apps.isNotEmpty) {
      try {
        final settings = await FirebaseMessaging.instance.requestPermission();
        granted =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
            settings.authorizationStatus == AuthorizationStatus.provisional;
        if (granted && _isWeb && AppEnv.firebaseVapidKey.isNotEmpty) {
          final swQuery = Uri(
            path: '/firebase-messaging-sw.js',
            queryParameters: {
              if (AppEnv.firebaseWebApiKey.isNotEmpty)
                'apiKey': AppEnv.firebaseWebApiKey,
              if (AppEnv.firebaseProjectId.isNotEmpty)
                'projectId': AppEnv.firebaseProjectId,
              if (AppEnv.firebaseMessagingSenderId.isNotEmpty)
                'messagingSenderId': AppEnv.firebaseMessagingSenderId,
              if (AppEnv.firebaseWebAppId.isNotEmpty)
                'appId': AppEnv.firebaseWebAppId,
            },
          ).toString();
          await FirebaseMessaging.instance.register(
            vapidKey: AppEnv.firebaseVapidKey,
            serviceWorkerScriptPath: swQuery,
          );
        }
      } catch (_) {}
    }

    if (!_isWeb) {
      try {
        final android = _plugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final androidOk = await android?.requestNotificationsPermission();
        if (androidOk != null) granted = granted && androidOk;

        final ios = _plugin
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        final iosOk = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        if (iosOk != null) granted = granted && iosOk;
      } catch (_) {}
    }

    return granted;
  }

  Future<void> syncSpecialDayTopic(bool enabled) async {
    final override = topicSyncOverride;
    if (override != null) {
      await override(specialDaysFcmTopic, enabled);
      return;
    }
    if (_isWeb || Firebase.apps.isEmpty) return;
    try {
      if (enabled) {
        await FirebaseMessaging.instance.subscribeToTopic(specialDaysFcmTopic);
      } else {
        await FirebaseMessaging.instance.unsubscribeFromTopic(
          specialDaysFcmTopic,
        );
      }
    } catch (_) {}
  }

  Future<void> syncScheduledAlerts({
    required List<TrackerItem> trackers,
    required double latitude,
    required double longitude,
    required bool enableMoonrise,
    required int leadMinutes,
  }) async {
    await initialize();
    final plans = buildSchedulePlan(
      trackers: trackers,
      latitude: latitude,
      longitude: longitude,
      enableMoonrise: enableMoonrise,
      leadMinutes: leadMinutes,
      nowUtc: _clock().toUtc(),
    );

    if (!enableMoonrise) {
      await _cancelNotification(_moonriseId);
    }

    final nextTrackerIds = plans
        .where((p) => p.kind == AlertKind.trackerDeadline)
        .map((p) => p.id)
        .toSet();
    for (final staleId in _scheduledTrackerIds.difference(nextTrackerIds)) {
      await _cancelNotification(staleId);
    }
    _scheduledTrackerIds
      ..clear()
      ..addAll(nextTrackerIds);

    for (final plan in plans) {
      await _schedulePlan(plan);
    }
  }

  Future<void> _schedulePlan(ScheduledAlertPlan plan) async {
    final override = scheduleOverride;
    if (override != null) {
      await override(plan);
      return;
    }
    if (_isWeb) return;
    try {
      final tzDate = tz.TZDateTime.from(plan.triggerUtc, tz.UTC);
      final channelId = switch (plan.kind) {
        AlertKind.moonrise => 'cotsworth_lunar',
        AlertKind.specialDay => 'cotsworth_special_days',
        _ => 'cotsworth_tracker',
      };
      final channelName = switch (plan.kind) {
        AlertKind.moonrise => 'Moonrise Alerts',
        AlertKind.specialDay => 'Special Days & Year Day',
        _ => 'Tracker Deadlines',
      };
      await _plugin.zonedSchedule(
        id: plan.id,
        title: plan.title,
        body: plan.body,
        scheduledDate: tzDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
          iOS: const DarwinNotificationDetails(),
          macOS: const DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Headless tests & unsupported desktop backends ignore native alarm scheduling.
    }
  }

  Future<void> _cancelNotification(int id) async {
    final override = cancelOverride;
    if (override != null) {
      await override(id);
      return;
    }
    if (_isWeb) return;
    try {
      await _plugin.cancel(id: id);
    } catch (_) {}
  }

  Future<void> showForegroundBanner({
    required String title,
    required String body,
    AlertKind kind = AlertKind.specialDay,
  }) async {
    if (!_bannerController.isClosed) {
      _bannerController.add(
        NotificationBannerMessage(title: title, body: body, kind: kind),
      );
    }
  }

  Future<void> dispose() async {
    await _fcmForegroundSub?.cancel();
    await _bannerController.close();
  }
}
