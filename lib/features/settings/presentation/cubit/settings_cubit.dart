import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/motion_cubit.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../calendar/presentation/bloc/sky_cubit.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// Global reactive settings controller synchronizing UI preferences across
/// [ThemeCubit], [MotionCubit], [SkyCubit], and per-user Firestore storage.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required SettingsRepository repository,
    required ThemeCubit themeCubit,
    required MotionCubit motionCubit,
    required SkyCubit skyCubit,
    this.statusAutoHideDuration = const Duration(seconds: 4),
  }) : _repo = repository,
       _themes = themeCubit,
       _motion = motionCubit,
       _sky = skyCubit,
       super(
         SettingsState(
           settings: repository.loadLocal(),
           cachedEntryCount: repository.cachedEntryCount,
         ),
       );

  final SettingsRepository _repo;
  final ThemeCubit _themes;
  final MotionCubit _motion;
  final SkyCubit _sky;
  final Duration statusAutoHideDuration;

  String? _activeUid;
  bool _isGuest = true;
  Timer? _statusTimer;

  AppSettings get current => state.settings;

  /// Reads [AppSettings] safely even in isolated widget tests without a root [SettingsCubit].
  static AppSettings of(BuildContext context, {bool listen = true}) {
    try {
      return listen
          ? context.watch<SettingsCubit>().state.settings
          : context.read<SettingsCubit>().state.settings;
    } catch (_) {
      return const AppSettings();
    }
  }

  void _emitWithAutoClear(SettingsState nextState) {
    _statusTimer?.cancel();
    super.emit(nextState);
    if (nextState.statusMessage != null &&
        statusAutoHideDuration > Duration.zero) {
      _statusTimer = Timer(statusAutoHideDuration, () {
        if (!isClosed && state.statusMessage != null) {
          emit(state.copyWith(clearStatusMessage: true));
        }
      });
    }
  }

  void clearStatusMessage() {
    _statusTimer?.cancel();
    if (state.statusMessage != null) {
      super.emit(state.copyWith(clearStatusMessage: true));
    }
  }

  /// Synchronizes cloud preferences when authentication state changes.
  Future<void> syncAuthUser({String? uid, required bool isGuest}) async {
    _activeUid = uid;
    _isGuest = isGuest;
    if (isGuest || uid == null || uid.isEmpty) {
      final local = _repo.loadLocal();
      _emitWithAutoClear(
        state.copyWith(
          settings: local,
          isCloudSynced: false,
          cachedEntryCount: _repo.cachedEntryCount,
          clearStatusMessage: true,
        ),
      );
      return;
    }

    _emitWithAutoClear(state.copyWith(isSyncing: true));
    final merged = await _repo.loadForUser(uid: uid, isGuest: false);
    if (isClosed) return;
    await _applySideEffects(current, merged);
    _emitWithAutoClear(
      state.copyWith(
        settings: merged,
        isSyncing: false,
        isCloudSynced: true,
        lastSyncedUtc: DateTime.now().toUtc(),
        cachedEntryCount: _repo.cachedEntryCount,
      ),
    );
  }

  Future<void> updateSettings(
    AppSettings Function(AppSettings s) updater, {
    String? statusMessage,
  }) async {
    final prev = state.settings;
    final next = updater(prev);
    _emitWithAutoClear(
      state.copyWith(
        settings: next,
        isSyncing: !_isGuest && _activeUid != null,
        statusMessage: statusMessage,
      ),
    );

    await _applySideEffects(prev, next);
    await _repo.save(next, uid: _activeUid, isGuest: _isGuest);
    if (isClosed) return;

    _emitWithAutoClear(
      state.copyWith(
        settings: next,
        isSyncing: false,
        isCloudSynced: !_isGuest && _activeUid != null,
        lastSyncedUtc: (!_isGuest && _activeUid != null)
            ? DateTime.now().toUtc()
            : state.lastSyncedUtc,
        cachedEntryCount: _repo.cachedEntryCount,
        statusMessage: statusMessage,
      ),
    );
  }

  Future<void> _applySideEffects(AppSettings prev, AppSettings next) async {
    if (prev.reduceMotion != next.reduceMotion) {
      await _motion.setReduceMotion(next.reduceMotion);
    }
    if (prev.themeModePref != next.themeModePref) {
      switch (next.themeModePref) {
        case AppThemePreference.autoDaylight:
          await _sky.setAutoSolarTheme(true);
        case AppThemePreference.light:
          await _sky.setAutoSolarTheme(false);
          if (_themes.isDarkMode) await _themes.toggleTheme();
        case AppThemePreference.dark:
          await _sky.setAutoSolarTheme(false);
          if (!_themes.isDarkMode) await _themes.toggleTheme();
        case AppThemePreference.system:
          await _sky.setAutoSolarTheme(false);
      }
    }
  }

  Future<void> setThemePreference(AppThemePreference pref) =>
      updateSettings((s) => s.copyWith(themeModePref: pref));

  Future<void> setPalettePreset(AppPalettePreset preset) =>
      updateSettings((s) => s.copyWith(palettePreset: preset));

  Future<void> setLocaleCode(AppLocaleCode locale) =>
      updateSettings((s) => s.copyWith(localeCode: locale));

  Future<void> setNumeralScript(NumeralScript script) =>
      updateSettings((s) => s.copyWith(numeralScript: script));

  Future<void> setReduceMotion(bool value) =>
      updateSettings((s) => s.copyWith(reduceMotion: value));

  void refreshCacheCount() {
    super.emit(state.copyWith(cachedEntryCount: _repo.cachedEntryCount));
  }

  Future<void> clearLocalCache() async {
    await _repo.clearLocalCaches();
    if (isClosed) return;
    _emitWithAutoClear(
      state.copyWith(
        cachedEntryCount: _repo.cachedEntryCount,
        statusMessage: 'Local offline cache cleared.',
      ),
    );
  }

  String exportSettingsAndHistoryJson() => _repo.buildExportJson(current);

  Future<bool> importSettingsAndHistoryJson(
    String rawJson, {
    String? successMessage,
  }) async {
    try {
      final prev = current;
      final imported = await _repo.importExportJson(
        rawJson,
        uid: _activeUid,
        isGuest: _isGuest,
      );
      if (isClosed) return false;
      await _applySideEffects(prev, imported);
      if (isClosed) return false;
      _emitWithAutoClear(
        state.copyWith(
          settings: imported,
          cachedEntryCount: _repo.cachedEntryCount,
          isCloudSynced: !_isGuest && _activeUid != null,
          lastSyncedUtc: (!_isGuest && _activeUid != null)
              ? DateTime.now().toUtc()
              : state.lastSyncedUtc,
          statusMessage:
              successMessage ?? 'Settings and history imported successfully.',
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> close() {
    _statusTimer?.cancel();
    return super.close();
  }
}
