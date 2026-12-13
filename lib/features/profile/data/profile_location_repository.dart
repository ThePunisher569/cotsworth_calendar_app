import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../core/config/app_env.dart';
import '../../../core/storage/local_storage_service.dart';
import '../domain/user_location.dart';

/// Full CRUD repository for user astronomical location under
/// `users/{uid}/profile/location`, with local offline fallback in [LocalStorageService].
class ProfileLocationRepository {
  ProfileLocationRepository(
    this._storage, {
    FirebaseFirestore? firestore,
    bool Function()? isFirebaseInitialized,
  }) : _injectedFirestore = firestore,
       _isFirebaseInitialized =
           isFirebaseInitialized ?? (() => Firebase.apps.isNotEmpty);

  static const String _localKey = 'profile.location.v1';

  final LocalStorageService _storage;
  final FirebaseFirestore? _injectedFirestore;
  final bool Function() _isFirebaseInitialized;

  FirebaseFirestore? get _firestore {
    if (_injectedFirestore != null) return _injectedFirestore;
    if (!_isFirebaseInitialized()) return null;
    return FirebaseFirestore.instance;
  }

  DocumentReference<Map<String, dynamic>>? _docRef(String uid) {
    final db = _firestore;
    if (db == null || uid.trim().isEmpty) return null;
    return db
        .collection(AppEnv.firestoreUsersCollection)
        .doc(uid)
        .collection('profile')
        .doc('location');
  }

  UserLocation? readLocal() =>
      UserLocation.tryFromJsonString(_storage.getSettingsJson(_localKey));

  /// Reads remote location from `users/{uid}/profile/location` first on
  /// authenticated restore/reinstall, falling back to local cache when offline.
  Future<UserLocation?> fetchLocation({
    String? uid,
    required bool isGuest,
  }) async {
    if (!isGuest && uid != null && uid.isNotEmpty) {
      final ref = _docRef(uid);
      if (ref != null) {
        try {
          final snap = await ref.get().timeout(const Duration(seconds: 5));
          final data = snap.data();
          if (snap.exists && data != null) {
            final remoteLoc = UserLocation.fromMap(data);
            await _storage.saveSettingsJson(
              _localKey,
              remoteLoc.toJsonString(),
            );
            await _storage.saveLastKnownLocation(
              remoteLoc.latitude,
              remoteLoc.longitude,
            );
            return remoteLoc;
          }
        } catch (_) {
          // Fall back to local cache on network timeouts/offline mode.
        }
      }
    }
    return readLocal();
  }

  /// Creates or updates location locally and under `users/{uid}/profile/location`.
  Future<void> saveLocation(
    UserLocation location, {
    String? uid,
    required bool isGuest,
  }) async {
    await _storage.saveSettingsJson(_localKey, location.toJsonString());
    await _storage.saveLastKnownLocation(location.latitude, location.longitude);

    if (!isGuest && uid != null && uid.isNotEmpty) {
      final ref = _docRef(uid);
      if (ref != null) {
        try {
          await ref
              .set({
                ...location.toMap(),
                'updatedAt': FieldValue.serverTimestamp(),
              }, SetOptions(merge: true))
              .timeout(const Duration(seconds: 5));
        } catch (_) {
          // Local copy remains intact for retry.
        }
      }
    }
  }

  /// Deletes location from local cache and `users/{uid}/profile/location`.
  Future<void> clearLocation({String? uid, required bool isGuest}) async {
    await _storage.saveSettingsJson(_localKey, '');
    if (!isGuest && uid != null && uid.isNotEmpty) {
      final ref = _docRef(uid);
      if (ref != null) {
        try {
          await ref.delete().timeout(const Duration(seconds: 5));
        } catch (_) {
          // Ignore missing document or offline errors.
        }
      }
    }
  }
}
