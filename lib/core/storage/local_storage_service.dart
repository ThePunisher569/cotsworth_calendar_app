import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb, visibleForTesting;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Interface for local persistence (settings via SharedPreferences, cache via
/// Hive on native platforms or JSON-encoded SharedPreferences on Web/Wasm).
abstract interface class LocalStorageService {
  bool get isDarkMode;
  Future<void> setDarkMode(bool value);
  bool get autoSolarTheme;
  Future<void> setAutoSolarTheme(bool value);
  bool get reduceMotion;
  Future<void> setReduceMotion(bool value);
  bool get isGuestLoggedIn;
  Future<void> setGuestLoggedIn(bool value);
  bool get hasSeenIntro;
  Future<void> setHasSeenIntro(bool value);
  ({int year, int monthNumber})? getLastViewedMonth();
  Future<void> saveLastViewedMonth(int year, int monthNumber);
  List<Map<String, dynamic>> getConverterHistory();
  Future<void> saveConverterHistory(List<Map<String, dynamic>> entries);
  ({double lat, double lon})? getLastKnownLocation();
  Future<void> saveLastKnownLocation(double lat, double lon);
  Map<String, dynamic>? getCachedWeather(String gridKey);
  Future<void> saveCachedWeather(String gridKey, Map<String, dynamic> data);
  String? getSettingsJson(String key);
  Future<void> saveSettingsJson(String key, String json);
  int get cachedEntryCount;
  Future<void> clearLocalCaches();
}

abstract interface class _KeyValueCacheBox {
  dynamic get(String key);
  Future<void> put(String key, dynamic value);
  int get length;
  Future<void> clear();
}

class _HiveCacheBox implements _KeyValueCacheBox {
  _HiveCacheBox(this._box);

  final Box<dynamic> _box;

  @override
  dynamic get(String key) => _box.get(key);

  @override
  Future<void> put(String key, dynamic value) => _box.put(key, value);

  @override
  int get length => _box.length;

  @override
  Future<void> clear() => _box.clear();
}

/// Web/Wasm-safe key-value cache backed by [SharedPreferences] so Flutter Web
/// Wasm builds never hit `hive`'s legacy `dart:html` stub (`UnimplementedError`).
class _PrefsJsonCacheBox implements _KeyValueCacheBox {
  _PrefsJsonCacheBox(this._prefs, this._prefix);

  final SharedPreferences _prefs;
  final String _prefix;

  Iterable<String> get _ownedKeys =>
      _prefs.getKeys().where((k) => k.startsWith(_prefix));

  @override
  dynamic get(String key) {
    final raw = _prefs.getString('$_prefix$key');
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> put(String key, dynamic value) =>
      _prefs.setString('$_prefix$key', jsonEncode(value));

  @override
  int get length => _ownedKeys.length;

  @override
  Future<void> clear() async {
    for (final k in _ownedKeys.toList()) {
      await _prefs.remove(k);
    }
  }
}

class AppLocalStorageService implements LocalStorageService {
  AppLocalStorageService._(this._prefs, this._calendarBox, this._converterBox);

  static const _kDarkMode = 'settings.is_dark_mode';
  static const _kAutoSolarTheme = 'settings.auto_solar_theme';
  static const _kReduceMotion = 'settings.reduce_motion';
  static const _kGuestLoggedIn = 'auth.is_guest_logged_in';
  static const _kHasSeenIntro = 'onboarding.has_seen_intro';
  static const _kCalendarBoxName = 'calendar_cache';
  static const _kConverterBoxName = 'converter_history';
  static const _kWebCalendarPrefix = 'cache.calendar.';
  static const _kWebConverterPrefix = 'cache.converter.';

  final SharedPreferences _prefs;
  final _KeyValueCacheBox _calendarBox;
  final _KeyValueCacheBox _converterBox;

  static Future<AppLocalStorageService> initialize({
    @visibleForTesting bool? isWebOverride,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final isWeb = isWebOverride ?? kIsWeb;

    if (!isWeb) {
      try {
        await Hive.initFlutter();
        final calendarBox = await Hive.openBox<dynamic>(_kCalendarBoxName);
        final converterBox = await Hive.openBox<dynamic>(_kConverterBoxName);
        return AppLocalStorageService._(
          prefs,
          _HiveCacheBox(calendarBox),
          _HiveCacheBox(converterBox),
        );
      } catch (_) {
        // Fall through to SharedPreferences-backed JSON cache if Hive cannot open.
      }
    }

    return AppLocalStorageService._(
      prefs,
      _PrefsJsonCacheBox(prefs, _kWebCalendarPrefix),
      _PrefsJsonCacheBox(prefs, _kWebConverterPrefix),
    );
  }

  /// Defaults to dark mode on fresh launch to match the dark calendar theme.
  @override
  bool get isDarkMode => _prefs.getBool(_kDarkMode) ?? true;
  @override
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  @override
  bool get autoSolarTheme => _prefs.getBool(_kAutoSolarTheme) ?? true;
  @override
  Future<void> setAutoSolarTheme(bool value) =>
      _prefs.setBool(_kAutoSolarTheme, value);

  @override
  bool get reduceMotion => _prefs.getBool(_kReduceMotion) ?? false;
  @override
  Future<void> setReduceMotion(bool value) =>
      _prefs.setBool(_kReduceMotion, value);

  @override
  bool get isGuestLoggedIn => _prefs.getBool(_kGuestLoggedIn) ?? false;
  @override
  Future<void> setGuestLoggedIn(bool value) =>
      _prefs.setBool(_kGuestLoggedIn, value);

  @override
  bool get hasSeenIntro => _prefs.getBool(_kHasSeenIntro) ?? false;
  @override
  Future<void> setHasSeenIntro(bool value) =>
      _prefs.setBool(_kHasSeenIntro, value);

  @override
  ({int year, int monthNumber})? getLastViewedMonth() {
    final y = _calendarBox.get('last_year');
    final m = _calendarBox.get('last_month');
    if (y is num && m is num) {
      final year = y.toInt();
      final month = m.toInt();
      if (month >= 1 && month <= 13) {
        return (year: year, monthNumber: month);
      }
    }
    return null;
  }

  @override
  Future<void> saveLastViewedMonth(int year, int monthNumber) async {
    await _calendarBox.put('last_year', year);
    await _calendarBox.put('last_month', monthNumber);
  }

  @override
  List<Map<String, dynamic>> getConverterHistory() {
    final raw = _converterBox.get('history');
    if (raw is! List) return const [];
    return raw
        .whereType<Map<dynamic, dynamic>>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
  }

  @override
  Future<void> saveConverterHistory(List<Map<String, dynamic>> entries) =>
      _converterBox.put('history', entries);

  @override
  ({double lat, double lon})? getLastKnownLocation() {
    final lat = _calendarBox.get('sky_lat');
    final lon = _calendarBox.get('sky_lon');
    if (lat is num && lon is num) {
      return (lat: lat.toDouble(), lon: lon.toDouble());
    }
    return null;
  }

  @override
  Future<void> saveLastKnownLocation(double lat, double lon) async {
    await _calendarBox.put('sky_lat', lat);
    await _calendarBox.put('sky_lon', lon);
  }

  @override
  Map<String, dynamic>? getCachedWeather(String gridKey) {
    final raw = _calendarBox.get('weather_$gridKey');
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  @override
  Future<void> saveCachedWeather(String gridKey, Map<String, dynamic> data) =>
      _calendarBox.put('weather_$gridKey', data);

  @override
  String? getSettingsJson(String key) => _prefs.getString(key);

  @override
  Future<void> saveSettingsJson(String key, String json) =>
      _prefs.setString(key, json);

  @override
  int get cachedEntryCount => _calendarBox.length + _converterBox.length;

  @override
  Future<void> clearLocalCaches() async {
    await _calendarBox.clear();
    await _converterBox.clear();
  }
}

/// In-memory implementation for tests.
class InMemoryLocalStorageService implements LocalStorageService {
  InMemoryLocalStorageService({
    bool darkMode = false,
    bool autoSolarTheme = true,
    bool reduceMotion = false,
    bool guestLoggedIn = false,
    bool hasSeenIntro = true,
  }) : _dark = darkMode,
       _autoSolar = autoSolarTheme,
       _motionReduced = reduceMotion,
       _guest = guestLoggedIn,
       _introSeen = hasSeenIntro;

  bool _dark;
  bool _autoSolar;
  bool _motionReduced;
  bool _guest;
  bool _introSeen;
  ({int year, int monthNumber})? _lastMonth;
  ({double lat, double lon})? _lastLocation;
  List<Map<String, dynamic>> _history = [];
  final Map<String, Map<String, dynamic>> _weatherCache = {};
  final Map<String, String> _settingsJson = {};

  @override
  bool get isDarkMode => _dark;
  @override
  Future<void> setDarkMode(bool value) async => _dark = value;
  @override
  bool get autoSolarTheme => _autoSolar;
  @override
  Future<void> setAutoSolarTheme(bool value) async => _autoSolar = value;
  @override
  bool get reduceMotion => _motionReduced;
  @override
  Future<void> setReduceMotion(bool value) async => _motionReduced = value;
  @override
  bool get isGuestLoggedIn => _guest;
  @override
  Future<void> setGuestLoggedIn(bool value) async => _guest = value;
  @override
  bool get hasSeenIntro => _introSeen;
  @override
  Future<void> setHasSeenIntro(bool value) async => _introSeen = value;
  @override
  ({int year, int monthNumber})? getLastViewedMonth() => _lastMonth;
  @override
  Future<void> saveLastViewedMonth(int year, int monthNumber) async =>
      _lastMonth = (year: year, monthNumber: monthNumber);
  @override
  List<Map<String, dynamic>> getConverterHistory() => _history;
  @override
  Future<void> saveConverterHistory(List<Map<String, dynamic>> entries) async =>
      _history = List.from(entries);
  @override
  ({double lat, double lon})? getLastKnownLocation() => _lastLocation;
  @override
  Future<void> saveLastKnownLocation(double lat, double lon) async =>
      _lastLocation = (lat: lat, lon: lon);
  @override
  Map<String, dynamic>? getCachedWeather(String gridKey) =>
      _weatherCache[gridKey];
  @override
  Future<void> saveCachedWeather(
    String gridKey,
    Map<String, dynamic> data,
  ) async => _weatherCache[gridKey] = Map<String, dynamic>.from(data);
  @override
  String? getSettingsJson(String key) => _settingsJson[key];
  @override
  Future<void> saveSettingsJson(String key, String json) async =>
      _settingsJson[key] = json;
  @override
  int get cachedEntryCount =>
      (_lastMonth != null ? 1 : 0) +
      (_lastLocation != null ? 1 : 0) +
      _history.length +
      _weatherCache.length;
  @override
  Future<void> clearLocalCaches() async {
    _lastMonth = null;
    _lastLocation = null;
    _history = [];
    _weatherCache.clear();
  }
}
