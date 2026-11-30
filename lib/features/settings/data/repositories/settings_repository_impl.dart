import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/local_settings_datasource.dart';
import '../datasources/remote_settings_datasource.dart';
import '../models/app_settings_model.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  const SettingsRepositoryImpl({required this.local, required this.remote});

  final LocalSettingsDataSource local;
  final RemoteSettingsDataSource remote;

  @override
  AppSettings loadLocal() => local.load();

  @override
  Future<AppSettings> loadForUser({String? uid, bool isGuest = true}) async {
    final localMap = local.readRawMap();
    final localModel = local.load();

    if (isGuest || uid == null || uid.isEmpty) {
      return localModel;
    }

    final cloudMap = await remote.fetchPreferences(uid);
    if (cloudMap == null) {
      return localModel;
    }

    final merged = AppSettingsModel.fromMaps(
      local: localMap ?? localModel.toLocalMap(),
      cloud: cloudMap,
    );
    await local.save(merged);
    return merged;
  }

  @override
  Future<void> save(
    AppSettings settings, {
    String? uid,
    bool isGuest = true,
  }) async {
    final model = AppSettingsModel.fromEntity(settings);
    await local.save(model);
    if (!isGuest && uid != null && uid.isNotEmpty) {
      await remote.savePreferences(uid, model);
    }
  }

  @override
  String buildExportJson(AppSettings settings) =>
      local.exportSnapshotJson(AppSettingsModel.fromEntity(settings));

  @override
  Future<AppSettings> importExportJson(
    String rawJson, {
    String? uid,
    bool isGuest = true,
  }) async {
    final model = await local.importSnapshotJson(rawJson);
    if (!isGuest && uid != null && uid.isNotEmpty) {
      await remote.savePreferences(uid, model);
    }
    return model;
  }

  @override
  int get cachedEntryCount => local.cachedEntryCount;

  @override
  Future<void> clearLocalCaches() => local.clearCaches();
}
