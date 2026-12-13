import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/calendar_engine/cotsworth_date.dart';
import '../../../auth/domain/auth_user.dart';
import '../../data/tracker_repository.dart';
import '../../domain/tracker_item.dart';
import 'tracker_state.dart';

/// Reactive controller managing custom goals, habits, time estimates,
/// milestones, schedules, and events with 28-day sprint grouping and live
/// Firestore + offline local sync.
class TrackerCubit extends Cubit<TrackerState> {
  TrackerCubit({
    required TrackerRepository repository,
    AuthUser? initialAuthUser,
    Stream<AuthUser?>? authChanges,
    DateTime Function()? clock,
    this._onTrackersSynced,
  }) : _repo = repository,
       _clock = clock ?? DateTime.now,
       super(
         TrackerState(
           selectedDayUtc: _todayUtc(clock ?? DateTime.now),
           items: repository.loadLocal(),
         ),
       ) {
    final initUser = initialAuthUser;
    if (initUser != null) {
      setAuthContext(uid: initUser.uid, isGuest: initUser.isGuest);
    } else {
      setAuthContext(uid: null, isGuest: true);
    }
    if (authChanges != null) {
      _authSub = authChanges.listen((user) {
        if (user == null) {
          setAuthContext(uid: null, isGuest: true);
        } else {
          setAuthContext(uid: user.uid, isGuest: user.isGuest);
        }
      });
    }
  }

  static DateTime _todayUtc(DateTime Function() clock) {
    final now = clock().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  final TrackerRepository _repo;
  final DateTime Function() _clock;
  final Future<void> Function(List<TrackerItem> items)? _onTrackersSynced;

  StreamSubscription<AuthUser?>? _authSub;
  StreamSubscription<List<TrackerItem>>? _itemsSub;
  String? _activeUid;
  bool _isGuest = true;

  DateTime get currentNowUtc => _clock().toUtc();

  void setAuthContext({String? uid, required bool isGuest}) {
    _activeUid = uid;
    _isGuest = isGuest;
    _itemsSub?.cancel();
    _itemsSub = _repo
        .watchTrackers(
          uid: uid,
          isGuest: isGuest,
          emitInitialLocal: false,
          includeLocalMutationEchoes: false,
        )
        .listen((items) {
          if (isClosed) return;
          final selectedStillExists =
              state.selectedTrackerId != null &&
              items.any((e) => e.id == state.selectedTrackerId);
          emit(
            state.copyWith(
              items: items,
              isLoading: false,
              selectedTrackerId: selectedStillExists
                  ? state.selectedTrackerId
                  : (items.isNotEmpty ? items.first.id : null),
              clearSelectedTracker: !selectedStillExists && items.isEmpty,
            ),
          );
          if (_onTrackersSynced != null) {
            unawaited(_onTrackersSynced(items));
          }
        });
  }

  void selectDay(CotsworthDate date) {
    final g = date.toGregorian();
    emit(state.copyWith(selectedDayUtc: DateTime.utc(g.year, g.month, g.day)));
  }

  void selectTracker(String? id) {
    if (id == null) {
      emit(state.copyWith(clearSelectedTracker: true));
    } else {
      emit(state.copyWith(selectedTrackerId: id));
    }
  }

  void setViewMode(TrackerViewMode mode) =>
      emit(state.copyWith(viewMode: mode));

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void toggleCategoryFilter(TrackerCategory category) {
    final next = Set<TrackerCategory>.from(state.filterCategories);
    if (!next.add(category)) {
      next.remove(category);
    }
    emit(state.copyWith(filterCategories: next));
  }

  void toggleStatusFilter(TrackerStatus status) {
    final next = Set<TrackerStatus>.from(state.filterStatuses);
    if (!next.add(status)) {
      next.remove(status);
    }
    emit(state.copyWith(filterStatuses: next));
  }

  void clearFilters() => emit(
    state.copyWith(
      searchQuery: '',
      filterCategories: const {},
      filterStatuses: const {},
    ),
  );

  void setSortOrder(TrackerSortOrder order) =>
      emit(state.copyWith(sortOrder: order));

  Future<void> createOrUpdate(TrackerItem item) async {
    final updated = item.copyWith(updatedAtUtc: _clock().toUtc());
    final nextItems = List<TrackerItem>.from(state.items);
    final idx = nextItems.indexWhere((e) => e.id == updated.id);
    if (idx >= 0) {
      nextItems[idx] = updated;
    } else {
      nextItems.add(updated);
    }
    nextItems.sort((a, b) => a.deadlineUtc.compareTo(b.deadlineUtc));
    emit(
      state.copyWith(
        items: List<TrackerItem>.unmodifiable(nextItems),
        isSaving: true,
        selectedTrackerId: updated.id,
        clearError: true,
      ),
    );
    await _repo.upsertTracker(updated, uid: _activeUid, isGuest: _isGuest);
    if (isClosed) return;
    emit(state.copyWith(isSaving: false, selectedTrackerId: updated.id));
  }

  Future<void> toggleCompleted(String id) async {
    final target = state.items.where((e) => e.id == id).firstOrNull;
    if (target == null) return;
    final nextStatus = target.status == TrackerStatus.completed
        ? TrackerStatus.pending
        : TrackerStatus.completed;
    await createOrUpdate(target.copyWith(status: nextStatus));
  }

  Future<void> logMinutes(String id, int deltaMinutes) async {
    final target = state.items.where((e) => e.id == id).firstOrNull;
    if (target == null) return;
    final nextMinutes = (target.loggedMinutes + deltaMinutes).clamp(0, 999999);
    final nextStatus = target.status == TrackerStatus.pending && nextMinutes > 0
        ? TrackerStatus.inProgress
        : target.status;
    await createOrUpdate(
      target.copyWith(loggedMinutes: nextMinutes, status: nextStatus),
    );
  }

  Future<void> deleteTracker(String id) async {
    final nextItems = state.items
        .where((e) => e.id != id)
        .toList(growable: false);
    emit(
      state.copyWith(
        items: nextItems,
        clearSelectedTracker: state.selectedTrackerId == id,
      ),
    );
    await _repo.deleteTracker(id, uid: _activeUid, isGuest: _isGuest);
  }

  @override
  Future<void> close() async {
    await _authSub?.cancel();
    await _itemsSub?.cancel();
    return super.close();
  }
}
