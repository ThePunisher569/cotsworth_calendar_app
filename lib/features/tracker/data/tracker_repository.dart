import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../core/config/app_env.dart';
import '../../../core/storage/local_storage_service.dart';
import '../domain/tracker_item.dart';

/// Offline-first repository for [TrackerItem]s backed by [LocalStorageService]
/// and synchronized in real time to `users/{uid}/trackers/{trackerId}`.
class TrackerRepository {
  TrackerRepository(
    this._storage, {
    FirebaseFirestore? firestore,
    bool Function()? isFirebaseInitialized,
  }) : _injectedFirestore = firestore,
       _isFirebaseInitialized =
           isFirebaseInitialized ?? (() => Firebase.apps.isNotEmpty);

  static const String _localKey = 'trackers.items.v1';

  final LocalStorageService _storage;
  final FirebaseFirestore? _injectedFirestore;
  final bool Function() _isFirebaseInitialized;
  final StreamController<List<TrackerItem>> _localController =
      StreamController<List<TrackerItem>>.broadcast();

  FirebaseFirestore? get _firestore {
    if (_injectedFirestore != null) return _injectedFirestore;
    if (!_isFirebaseInitialized()) return null;
    return FirebaseFirestore.instance;
  }

  CollectionReference<Map<String, dynamic>>? _collection(String uid) {
    final db = _firestore;
    if (db == null || uid.trim().isEmpty) return null;
    return db
        .collection(AppEnv.firestoreUsersCollection)
        .doc(uid)
        .collection('trackers');
  }

  List<TrackerItem> loadLocal() {
    final items = TrackerItem.decodeList(_storage.getSettingsJson(_localKey));
    return _sorted(items);
  }

  Future<void> _saveLocalList(List<TrackerItem> items) async {
    final next = _sorted(items);
    await _storage.saveSettingsJson(_localKey, TrackerItem.encodeList(next));
    if (!_localController.isClosed) {
      _localController.add(next);
    }
  }

  List<TrackerItem> _sorted(List<TrackerItem> items) {
    final copy = List<TrackerItem>.from(items);
    copy.sort((a, b) => a.deadlineUtc.compareTo(b.deadlineUtc));
    return List<TrackerItem>.unmodifiable(copy);
  }

  /// Watches trackers continuously: immediately emits local offline cache,
  /// then streams live Firestore updates when signed into a Firebase account.
  Stream<List<TrackerItem>> watchTrackers({
    String? uid,
    required bool isGuest,
    bool emitInitialLocal = true,
    bool includeLocalMutationEchoes = true,
  }) {
    StreamSubscription<List<TrackerItem>>? localSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? remoteSub;
    late final StreamController<List<TrackerItem>> outController;

    outController = StreamController<List<TrackerItem>>(
      onListen: () {
        if (emitInitialLocal) {
          outController.add(loadLocal());
        }
        if (includeLocalMutationEchoes) {
          localSub = _localController.stream.listen((items) {
            if (!outController.isClosed) outController.add(items);
          });
        }

        if (!isGuest && uid != null && uid.isNotEmpty) {
          final col = _collection(uid);
          if (col != null) {
            remoteSub = col
                .orderBy('deadlineUtc')
                .snapshots()
                .listen(
                  (snapshot) async {
                    final remoteItems = snapshot.docs
                        .map(
                          (doc) => TrackerItem.fromMap(
                            doc.data(),
                            idOverride: doc.id,
                          ),
                        )
                        .toList(growable: false);
                    await _storage.saveSettingsJson(
                      _localKey,
                      TrackerItem.encodeList(remoteItems),
                    );
                    if (!outController.isClosed) {
                      outController.add(_sorted(remoteItems));
                    }
                  },
                  onError: (_) {
                    // Stay responsive with cached local items when offline.
                  },
                );
          }
        }
      },
      onCancel: () async {
        await localSub?.cancel();
        await remoteSub?.cancel();
      },
    );

    return outController.stream;
  }

  Future<void> upsertTracker(
    TrackerItem item, {
    String? uid,
    required bool isGuest,
  }) async {
    final current = List<TrackerItem>.from(loadLocal());
    final idx = current.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      current[idx] = item;
    } else {
      current.add(item);
    }
    await _saveLocalList(current);

    if (!isGuest && uid != null && uid.isNotEmpty) {
      final col = _collection(uid);
      if (col != null) {
        try {
          await col
              .doc(item.id)
              .set({
                ...item.toMap(),
                'updatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true))
              .timeout(const Duration(seconds: 5));
        } catch (_) {
          // Offline cache remains authoritative until network reconnects.
        }
      }
    }
  }

  Future<void> deleteTracker(
    String id, {
    String? uid,
    required bool isGuest,
  }) async {
    final next = loadLocal().where((e) => e.id != id).toList(growable: false);
    await _saveLocalList(next);

    if (!isGuest && uid != null && uid.isNotEmpty) {
      final col = _collection(uid);
      if (col != null) {
        try {
          await col.doc(id).delete().timeout(const Duration(seconds: 5));
        } catch (_) {}
      }
    }
  }

  Future<void> clearAllLocal() async {
    await _saveLocalList(const []);
  }

  void dispose() {
    _localController.close();
  }
}
