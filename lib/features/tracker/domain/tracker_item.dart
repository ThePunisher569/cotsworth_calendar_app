import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

import '../../../core/calendar_engine/cotsworth_converter.dart';
import '../../../core/calendar_engine/cotsworth_date.dart';

/// Supported tracker classifications across the 28-day Cotsworth workflow.
enum TrackerCategory {
  goal,
  habit,
  timeEstimate,
  milestone,
  schedule,
  event,
  custom,
  cycle,
}

/// Lifecycle status of a [TrackerItem].
enum TrackerStatus { pending, inProgress, completed, overdue }

/// Active display layout inside [TrackerScreen].
enum TrackerViewMode { weekView, listView, timelineView }

/// Sort options shared between the Tracker workspace and Analytics dashboard.
enum TrackerSortOrder { deadlineAsc, statusPriority, recentlyUpdated }

/// Cross-platform goal, habit, time-block, milestone, and event record stored
/// locally and synchronized to `users/{uid}/trackers/{trackerId}`.
class TrackerItem extends Equatable {
  const TrackerItem({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.startDateUtc,
    required this.deadlineUtc,
    required this.updatedAtUtc,
    this.notes = '',
    this.estimatedMinutes = 0,
    this.loggedMinutes = 0,
    this.customCategoryLabel,
  });

  final String id;
  final String title;
  final String notes;
  final TrackerCategory category;
  final TrackerStatus status;
  final DateTime startDateUtc;
  final DateTime deadlineUtc;
  final int estimatedMinutes;
  final int loggedMinutes;
  final String? customCategoryLabel;
  final DateTime updatedAtUtc;

  CotsworthDate get startCotsworth => CotsworthConverter.fromGregorian(
    DateTime(startDateUtc.year, startDateUtc.month, startDateUtc.day),
  );

  CotsworthDate get deadlineCotsworth => CotsworthConverter.fromGregorian(
    DateTime(deadlineUtc.year, deadlineUtc.month, deadlineUtc.day),
  );

  /// 1-indexed Cotsworth 7-day week number (`1..4`), or `0` on intercalary days.
  int get deadlineWeekIndex {
    final cots = deadlineCotsworth;
    if (cots is RegularCotsworthDate) {
      return ((cots.day - 1) ~/ 7) + 1;
    }
    return 0;
  }

  /// Dynamically promotes unfinished past-deadline trackers to [TrackerStatus.overdue].
  TrackerStatus effectiveStatus(DateTime nowUtc) {
    if (status == TrackerStatus.completed) return TrackerStatus.completed;
    final endOfDeadline = DateTime.utc(
      deadlineUtc.year,
      deadlineUtc.month,
      deadlineUtc.day,
      23,
      59,
      59,
    );
    if (nowUtc.toUtc().isAfter(endOfDeadline)) {
      return TrackerStatus.overdue;
    }
    return status;
  }

  double get timeProgress {
    if (estimatedMinutes <= 0) {
      return status == TrackerStatus.completed ? 1.0 : 0.0;
    }
    return (loggedMinutes / estimatedMinutes).clamp(0.0, 1.0);
  }

  TrackerItem copyWith({
    String? id,
    String? title,
    String? notes,
    TrackerCategory? category,
    TrackerStatus? status,
    DateTime? startDateUtc,
    DateTime? deadlineUtc,
    int? estimatedMinutes,
    int? loggedMinutes,
    String? customCategoryLabel,
    bool clearCustomCategoryLabel = false,
    DateTime? updatedAtUtc,
  }) {
    return TrackerItem(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      category: category ?? this.category,
      status: status ?? this.status,
      startDateUtc: startDateUtc ?? this.startDateUtc,
      deadlineUtc: deadlineUtc ?? this.deadlineUtc,
      estimatedMinutes: estimatedMinutes ?? this.estimatedMinutes,
      loggedMinutes: loggedMinutes ?? this.loggedMinutes,
      customCategoryLabel: clearCustomCategoryLabel
          ? null
          : (customCategoryLabel ?? this.customCategoryLabel),
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'notes': notes,
    'category': category.name,
    'status': status.name,
    'startDateUtc': startDateUtc.toUtc().toIso8601String(),
    'deadlineUtc': deadlineUtc.toUtc().toIso8601String(),
    'estimatedMinutes': estimatedMinutes,
    'loggedMinutes': loggedMinutes,
    if (customCategoryLabel != null && customCategoryLabel!.trim().isNotEmpty)
      'customCategoryLabel': customCategoryLabel!.trim(),
    'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
  };

  factory TrackerItem.fromMap(Map<String, dynamic> map, {String? idOverride}) {
    DateTime parseDate(dynamic raw, DateTime fallback) {
      if (raw is Timestamp) return raw.toDate().toUtc();
      if (raw is DateTime) return raw.toUtc();
      if (raw is int) {
        return DateTime.fromMillisecondsSinceEpoch(raw, isUtc: true);
      }
      if (raw is String && raw.isNotEmpty) {
        return DateTime.tryParse(raw)?.toUtc() ?? fallback;
      }
      return fallback;
    }

    final fallback = DateTime.now().toUtc();
    return TrackerItem(
      id: idOverride ?? (map['id'] as String? ?? ''),
      title: (map['title'] as String? ?? '').trim(),
      notes: map['notes'] as String? ?? '',
      category: TrackerCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => TrackerCategory.goal,
      ),
      status: TrackerStatus.values.firstWhere(
        (s) => s.name == map['status'],
        orElse: () => TrackerStatus.pending,
      ),
      startDateUtc: parseDate(map['startDateUtc'], fallback),
      deadlineUtc: parseDate(map['deadlineUtc'], fallback),
      estimatedMinutes: (map['estimatedMinutes'] as num?)?.toInt() ?? 0,
      loggedMinutes: (map['loggedMinutes'] as num?)?.toInt() ?? 0,
      customCategoryLabel: map['customCategoryLabel'] as String?,
      updatedAtUtc: parseDate(
        map['updatedAtUtc'] ?? map['updatedAt'],
        fallback,
      ),
    );
  }

  static List<TrackerItem> decodeList(String? rawJson) {
    if (rawJson == null || rawJson.trim().isEmpty) return const [];
    try {
      final list = jsonDecode(rawJson) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(TrackerItem.fromMap)
          .where((item) => item.id.isNotEmpty)
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<TrackerItem> items) =>
      jsonEncode(items.map((e) => e.toMap()).toList(growable: false));

  @override
  List<Object?> get props => [
    id,
    title,
    notes,
    category,
    status,
    startDateUtc,
    deadlineUtc,
    estimatedMinutes,
    loggedMinutes,
    customCategoryLabel,
    updatedAtUtc,
  ];
}
