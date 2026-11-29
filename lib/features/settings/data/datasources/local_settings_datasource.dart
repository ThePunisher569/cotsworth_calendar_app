import 'dart:convert';

import '../../../../core/storage/local_storage_service.dart';
import '../models/app_settings_model.dart';

/// Persists device-local settings and offline cloud fallback JSON using
/// [LocalStorageService] (backed by SharedPreferences in production and
/// in-memory storage in unit/widget tests).
class LocalSettingsDataSource {
  const LocalSettingsDataSource(this._storage);

  static const String _storageKey = 'settings.preferences.v1';

  final LocalStorageService _storage;

  Map<String, dynamic>? readRawMap() {
    final raw = _storage.getSettingsJson(_storageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {
      // Ignore corrupt local payload and fall back to defaults.
    }
    return null;
  }

  AppSettingsModel load() {
    final map = readRawMap();
    final model = AppSettingsModel.fromMaps(local: map);
    // Reconcile reduceMotion & autoSolarTheme with dedicated storage flags.
    return AppSettingsModel.fromEntity(
      model.copyWith(reduceMotion: _storage.reduceMotion),
    );
  }

  Future<void> save(AppSettingsModel model) async {
    await _storage.saveSettingsJson(
      _storageKey,
      jsonEncode(model.toLocalMap()),
    );
    await _storage.setReduceMotion(model.reduceMotion);
  }

  String exportSnapshotJson(AppSettingsModel model) {
    final payload = <String, dynamic>{
      'exportedAtUtc': DateTime.now().toUtc().toIso8601String(),
      'calendarSystem': 'cotsworth_13x28',
      'settings': model.toLocalMap(),
      'lastViewedMonth': switch (_storage.getLastViewedMonth()) {
        final m? => {'year': m.year, 'monthNumber': m.monthNumber},
        null => null,
      },
      'converterHistory': _storage.getConverterHistory(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  int get cachedEntryCount => _storage.cachedEntryCount;

  Future<void> clearCaches() => _storage.clearLocalCaches();
}
