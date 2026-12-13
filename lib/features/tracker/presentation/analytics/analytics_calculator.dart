import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../domain/tracker_item.dart';

/// Pure-Dart analytics aggregator shared cleanly between the interactive
/// charts dashboard and the printable PDF report exporter.
class TrackerAnalyticsSummary extends Equatable {
  const TrackerAnalyticsSummary({
    required this.totalCount,
    required this.completedCount,
    required this.inProgressCount,
    required this.pendingCount,
    required this.overdueCount,
    required this.completionPercent,
    required this.totalEstimatedMinutes,
    required this.totalLoggedMinutes,
    required this.estimationAccuracyPercent,
    required this.byCategory,
    required this.byWeek,
    required this.topEffortItems,
  });

  final int totalCount;
  final int completedCount;
  final int inProgressCount;
  final int pendingCount;
  final int overdueCount;
  final double completionPercent;
  final int totalEstimatedMinutes;
  final int totalLoggedMinutes;
  final double estimationAccuracyPercent;
  final Map<TrackerCategory, int> byCategory;
  final Map<int, ({int total, int completed})> byWeek;
  final List<TrackerItem> topEffortItems;

  static TrackerAnalyticsSummary compute(
    List<TrackerItem> items, {
    required DateTime nowUtc,
  }) {
    var completed = 0;
    var inProgress = 0;
    var pending = 0;
    var overdue = 0;
    var totalEst = 0;
    var totalLog = 0;
    final categoryCounts = <TrackerCategory, int>{};
    final weekBuckets = <int, ({int total, int completed})>{
      1: (total: 0, completed: 0),
      2: (total: 0, completed: 0),
      3: (total: 0, completed: 0),
      4: (total: 0, completed: 0),
    };
    final effortCandidates = <TrackerItem>[];

    for (final item in items) {
      final eff = item.effectiveStatus(nowUtc);
      switch (eff) {
        case TrackerStatus.completed:
          completed++;
        case TrackerStatus.inProgress:
          inProgress++;
        case TrackerStatus.pending:
          pending++;
        case TrackerStatus.overdue:
          overdue++;
      }

      totalEst += item.estimatedMinutes;
      totalLog += item.loggedMinutes;
      categoryCounts[item.category] = (categoryCounts[item.category] ?? 0) + 1;

      final wk = item.deadlineWeekIndex;
      if (wk >= 1 && wk <= 4) {
        final prev = weekBuckets[wk]!;
        weekBuckets[wk] = (
          total: prev.total + 1,
          completed: prev.completed + (eff == TrackerStatus.completed ? 1 : 0),
        );
      }

      if (item.estimatedMinutes > 0 || item.loggedMinutes > 0) {
        effortCandidates.add(item);
      }
    }

    effortCandidates.sort(
      (a, b) => math
          .max(b.estimatedMinutes, b.loggedMinutes)
          .compareTo(math.max(a.estimatedMinutes, a.loggedMinutes)),
    );

    final total = items.length;
    final completionPct = total == 0 ? 0.0 : (completed / total) * 100.0;

    final double accuracyPct;
    if (totalEst <= 0) {
      accuracyPct = totalLog == 0 ? 100.0 : 0.0;
    } else {
      final variance = (totalLog - totalEst).abs() / totalEst;
      accuracyPct = ((1.0 - variance).clamp(0.0, 1.0)) * 100.0;
    }

    return TrackerAnalyticsSummary(
      totalCount: total,
      completedCount: completed,
      inProgressCount: inProgress,
      pendingCount: pending,
      overdueCount: overdue,
      completionPercent: completionPct,
      totalEstimatedMinutes: totalEst,
      totalLoggedMinutes: totalLog,
      estimationAccuracyPercent: accuracyPct,
      byCategory: Map<TrackerCategory, int>.unmodifiable(categoryCounts),
      byWeek: Map<int, ({int total, int completed})>.unmodifiable(weekBuckets),
      topEffortItems: List<TrackerItem>.unmodifiable(
        effortCandidates.take(6).toList(growable: false),
      ),
    );
  }

  @override
  List<Object?> get props => [
    totalCount,
    completedCount,
    inProgressCount,
    pendingCount,
    overdueCount,
    completionPercent,
    totalEstimatedMinutes,
    totalLoggedMinutes,
    estimationAccuracyPercent,
    byCategory,
    byWeek,
    topEffortItems,
  ];
}
