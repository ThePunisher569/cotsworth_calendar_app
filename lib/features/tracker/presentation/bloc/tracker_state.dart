import 'package:equatable/equatable.dart';

import '../../../../core/calendar_engine/cotsworth_converter.dart';
import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../../core/calendar_engine/cotsworth_month.dart';
import '../../domain/tracker_item.dart';

class TrackerState extends Equatable {
  const TrackerState({
    required this.selectedDayUtc,
    this.items = const [],
    this.selectedTrackerId,
    this.viewMode = TrackerViewMode.weekView,
    this.searchQuery = '',
    this.filterCategories = const {},
    this.filterStatuses = const {},
    this.sortOrder = TrackerSortOrder.deadlineAsc,
    this.isLoading = false,
    this.isSaving = false,
    this.errorMessage,
  });

  final List<TrackerItem> items;
  final String? selectedTrackerId;
  final DateTime selectedDayUtc;
  final TrackerViewMode viewMode;
  final String searchQuery;
  final Set<TrackerCategory> filterCategories;
  final Set<TrackerStatus> filterStatuses;
  final TrackerSortOrder sortOrder;
  final bool isLoading;
  final bool isSaving;
  final String? errorMessage;

  TrackerItem? get selectedTracker {
    if (selectedTrackerId == null) return null;
    for (final item in items) {
      if (item.id == selectedTrackerId) return item;
    }
    return null;
  }

  /// Applies active search, category, status filters and sort order consistently
  /// across List, Week, Timeline, and Analytics views.
  List<TrackerItem> filteredItems(DateTime nowUtc) {
    final query = searchQuery.trim().toLowerCase();
    final filtered = items.where((item) {
      if (query.isNotEmpty) {
        final inTitle = item.title.toLowerCase().contains(query);
        final inNotes = item.notes.toLowerCase().contains(query);
        final inCustom = (item.customCategoryLabel ?? '')
            .toLowerCase()
            .contains(query);
        if (!inTitle && !inNotes && !inCustom) return false;
      }
      if (filterCategories.isNotEmpty &&
          !filterCategories.contains(item.category)) {
        return false;
      }
      final effective = item.effectiveStatus(nowUtc);
      if (filterStatuses.isNotEmpty && !filterStatuses.contains(effective)) {
        return false;
      }
      return true;
    }).toList();

    int statusRank(TrackerStatus s) => switch (s) {
      TrackerStatus.overdue => 0,
      TrackerStatus.inProgress => 1,
      TrackerStatus.pending => 2,
      TrackerStatus.completed => 3,
    };

    filtered.sort((a, b) {
      switch (sortOrder) {
        case TrackerSortOrder.deadlineAsc:
          return a.deadlineUtc.compareTo(b.deadlineUtc);
        case TrackerSortOrder.statusPriority:
          final cmp = statusRank(a.effectiveStatus(nowUtc))
              .compareTo(statusRank(b.effectiveStatus(nowUtc)));
          if (cmp != 0) return cmp;
          return a.deadlineUtc.compareTo(b.deadlineUtc);
        case TrackerSortOrder.recentlyUpdated:
          return b.updatedAtUtc.compareTo(a.updatedAtUtc);
      }
    });

    return List<TrackerItem>.unmodifiable(filtered);
  }

  /// Groups filtered items matching Cotsworth `(year, month)` into the 4 fixed
  /// 7-day weeks (`1..4`). Trackers on Intercalary days appear in `0`.
  Map<int, List<TrackerItem>> groupedByWeekForMonth(
    int year,
    CotsworthMonth month,
    DateTime nowUtc,
  ) {
    final grouped = <int, List<TrackerItem>>{
      1: <TrackerItem>[],
      2: <TrackerItem>[],
      3: <TrackerItem>[],
      4: <TrackerItem>[],
    };
    for (final item in filteredItems(nowUtc)) {
      final deadline = item.deadlineCotsworth;
      if (deadline is RegularCotsworthDate &&
          deadline.year == year &&
          deadline.month == month) {
        final wk = item.deadlineWeekIndex.clamp(1, 4);
        grouped[wk]!.add(item);
      }
    }
    return grouped;
  }

  /// Returns items whose target deadline or span intersects [date].
  List<TrackerItem> itemsForDay(CotsworthDate date, DateTime nowUtc) {
    final g = date.toGregorian();
    final targetUtc = DateTime.utc(g.year, g.month, g.day);
    return filteredItems(nowUtc)
        .where((item) {
          final start = DateTime.utc(
            item.startDateUtc.year,
            item.startDateUtc.month,
            item.startDateUtc.day,
          );
          final end = DateTime.utc(
            item.deadlineUtc.year,
            item.deadlineUtc.month,
            item.deadlineUtc.day,
          );
          return !targetUtc.isBefore(start) && !targetUtc.isAfter(end);
        })
        .toList(growable: false);
  }

  /// Fast count of trackers matching a Gregorian date for calendar grid dots.
  int countForDate(DateTime gregorian) {
    final dayUtc = DateTime.utc(gregorian.year, gregorian.month, gregorian.day);
    var count = 0;
    for (final item in items) {
      final deadline = DateTime.utc(
        item.deadlineUtc.year,
        item.deadlineUtc.month,
        item.deadlineUtc.day,
      );
      if (deadline == dayUtc) count++;
    }
    return count;
  }

  CotsworthDate get selectedCotsworth => CotsworthConverter.fromGregorian(
    DateTime(selectedDayUtc.year, selectedDayUtc.month, selectedDayUtc.day),
  );

  TrackerState copyWith({
    List<TrackerItem>? items,
    String? selectedTrackerId,
    bool clearSelectedTracker = false,
    DateTime? selectedDayUtc,
    TrackerViewMode? viewMode,
    String? searchQuery,
    Set<TrackerCategory>? filterCategories,
    Set<TrackerStatus>? filterStatuses,
    TrackerSortOrder? sortOrder,
    bool? isLoading,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
  }) {
    return TrackerState(
      items: items ?? this.items,
      selectedTrackerId: clearSelectedTracker
          ? null
          : (selectedTrackerId ?? this.selectedTrackerId),
      selectedDayUtc: selectedDayUtc ?? this.selectedDayUtc,
      viewMode: viewMode ?? this.viewMode,
      searchQuery: searchQuery ?? this.searchQuery,
      filterCategories: filterCategories ?? this.filterCategories,
      filterStatuses: filterStatuses ?? this.filterStatuses,
      sortOrder: sortOrder ?? this.sortOrder,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    items,
    selectedTrackerId,
    selectedDayUtc,
    viewMode,
    searchQuery,
    filterCategories,
    filterStatuses,
    sortOrder,
    isLoading,
    isSaving,
    errorMessage,
  ];
}
