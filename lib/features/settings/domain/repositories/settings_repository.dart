import '../entities/app_settings.dart';

/// Abstraction coordinating local device settings and per-user Cloud Firestore
/// settings sync (`users/{uid}/settings/preferences`).
abstract interface class SettingsRepository {
  /// Loads settings immediately from local storage.
  AppSettings loadLocal();

  /// Loads cloud settings for [uid] when signed into Firebase (non-guest)
  /// and merges them cleanly with device-local preferences.
  Future<AppSettings> loadForUser({String? uid, bool isGuest = true});

  /// Persists updated settings locally and syncs cloud-scoped fields to
  /// Firestore when [uid] is a non-guest Firebase user.
  Future<void> save(AppSettings settings, {String? uid, bool isGuest = true});

  /// Exports settings + cached history snapshot into a portable JSON/ICS bundle.
  String buildExportJson(AppSettings settings);

  /// Validates and imports settings + optional calendar/converter snapshot JSON.
  Future<AppSettings> importExportJson(
    String rawJson, {
    String? uid,
    bool isGuest = true,
  });

  /// Returns the number of cached local records/entries.
  int get cachedEntryCount;

  /// Clears local Hive weather/calendar/converter caches.
  Future<void> clearLocalCaches();
}
