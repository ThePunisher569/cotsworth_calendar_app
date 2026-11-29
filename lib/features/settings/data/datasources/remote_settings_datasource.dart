import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../../../core/config/app_env.dart';
import '../models/app_settings_model.dart';

/// Reads and writes cloud-synced user preferences strictly under
/// `users/{uid}/settings/preferences` in Cloud Firestore.
class RemoteSettingsDataSource {
  RemoteSettingsDataSource({
    FirebaseFirestore? firestore,
    bool Function()? isFirebaseInitialized,
  }) : _injectedFirestore = firestore,
       _isFirebaseInitialized =
           isFirebaseInitialized ?? (() => Firebase.apps.isNotEmpty);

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
        .collection('settings')
        .doc('preferences');
  }

  Future<Map<String, dynamic>?> fetchPreferences(String uid) async {
    final ref = _docRef(uid);
    if (ref == null) return null;
    try {
      final snap = await ref.get().timeout(const Duration(seconds: 5));
      if (!snap.exists) return null;
      return snap.data();
    } catch (_) {
      return null;
    }
  }

  Future<bool> savePreferences(String uid, AppSettingsModel model) async {
    final ref = _docRef(uid);
    if (ref == null) return false;
    try {
      await ref
          .set({
            ...model.toCloudMap(),
            'updatedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true))
          .timeout(const Duration(seconds: 5));
      return true;
    } catch (_) {
      return false;
    }
  }
}
