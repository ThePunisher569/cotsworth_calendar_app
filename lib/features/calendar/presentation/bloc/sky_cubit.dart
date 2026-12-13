import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/astronomy/astronomy_service.dart';
import '../../../../core/network/location_geocoding_service.dart';
import '../../../../core/network/weather_service.dart';
import '../../../../core/permissions/location_permission_service.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../profile/data/profile_location_repository.dart';
import '../../../profile/domain/user_location.dart';

enum SkyLocationNotice {
  manualRequiresPreciseLocation,
  denied,
  deniedForever,
  serviceDisabled,
  resolved,
  cleared,
}

class SkyState extends Equatable {
  const SkyState({
    required this.astronomy,
    required this.autoSolarTheme,
    this.weather,
    this.permissionStatus,
    this.isRefreshing = false,
    this.usingLiveLocation = false,
    this.isManualMode = false,
    this.manualCityLabel = '',
    this.profileLocation,
    this.locationNotice,
    this.locationNoticeId = 0,
  });

  final SkyAstronomySnapshot astronomy;
  final WeatherSnapshot? weather;
  final LocationAccessStatus? permissionStatus;
  final bool autoSolarTheme;
  final bool isRefreshing;
  final bool usingLiveLocation;
  final bool isManualMode;
  final String manualCityLabel;
  final UserLocation? profileLocation;
  final SkyLocationNotice? locationNotice;
  final int locationNoticeId;

  bool get isDaylight => weather?.isDay ?? astronomy.solarSnapshot.isDaylight;

  SkyWeatherCondition get effectiveCondition =>
      weather?.condition ?? SkyWeatherCondition.clear;

  String get displayLocationLabel {
    if (isManualMode && manualCityLabel.trim().isNotEmpty) {
      return manualCityLabel.trim();
    }
    final savedLabel = profileLocation?.label.trim();
    if (savedLabel != null && savedLabel.isNotEmpty) {
      return savedLabel;
    }
    if (manualCityLabel.trim().isNotEmpty) {
      return manualCityLabel.trim();
    }
    return '${astronomy.latitude.toStringAsFixed(2)}°, '
        '${astronomy.longitude.toStringAsFixed(2)}°';
  }

  SkyState copyWith({
    SkyAstronomySnapshot? astronomy,
    WeatherSnapshot? weather,
    LocationAccessStatus? permissionStatus,
    bool? autoSolarTheme,
    bool? isRefreshing,
    bool? usingLiveLocation,
    bool? isManualMode,
    String? manualCityLabel,
    UserLocation? profileLocation,
    bool clearProfileLocation = false,
    SkyLocationNotice? locationNotice,
    int? locationNoticeId,
  }) {
    return SkyState(
      astronomy: astronomy ?? this.astronomy,
      weather: weather ?? this.weather,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      autoSolarTheme: autoSolarTheme ?? this.autoSolarTheme,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      usingLiveLocation: usingLiveLocation ?? this.usingLiveLocation,
      isManualMode: isManualMode ?? this.isManualMode,
      manualCityLabel: manualCityLabel ?? this.manualCityLabel,
      profileLocation: clearProfileLocation
          ? null
          : (profileLocation ?? this.profileLocation),
      locationNotice: locationNotice ?? this.locationNotice,
      locationNoticeId: locationNoticeId ?? this.locationNoticeId,
    );
  }

  @override
  List<Object?> get props => [
    astronomy.instantUtc,
    astronomy.latitude,
    astronomy.longitude,
    weather?.condition,
    weather?.temperatureC,
    weather?.isDay,
    permissionStatus,
    autoSolarTheme,
    isRefreshing,
    usingLiveLocation,
    isManualMode,
    manualCityLabel,
    profileLocation,
    locationNotice,
    locationNoticeId,
  ];
}

/// Manages local astronomical phase/daylight state, cross-platform location
/// permissions state machine, Firestore `profile/location` CRUD, cached
/// Open-Meteo weather, and Auto-Solar Day/Night theme sync.
class SkyCubit extends Cubit<SkyState> {
  SkyCubit({
    required LocalStorageService storage,
    required ThemeCubit themeCubit,
    LocationPermissionService? locationService,
    WeatherService? weatherService,
    ProfileLocationRepository? locationRepository,
    LocationGeocodingService? geocodingService,
    DateTime Function()? clock,
  }) : _storage = storage,
       _themes = themeCubit,
       _locationService = locationService ?? const LocationPermissionService(),
       _weatherService =
           weatherService ?? WeatherService(storage, clock: clock),
       _locationRepo = locationRepository ?? ProfileLocationRepository(storage),
       _geocoding = geocodingService ?? LocationGeocodingService(),
       _clock = clock ?? DateTime.now,
       super(_initialState(storage, locationRepository, clock ?? DateTime.now));

  // Neutral fallback coordinates before live GPS is granted.
  static const double _defaultLat = 20.5937;
  static const double _defaultLon = 78.9629;

  final LocalStorageService _storage;
  final ThemeCubit _themes;
  final LocationPermissionService _locationService;
  final WeatherService _weatherService;
  final ProfileLocationRepository _locationRepo;
  final LocationGeocodingService _geocoding;
  final DateTime Function() _clock;
  bool _hasLaunchedLocationFetch = false;
  String? _activeUid;
  bool _isGuest = true;

  static SkyState _initialState(
    LocalStorageService storage,
    ProfileLocationRepository? repo,
    DateTime Function() clock,
  ) {
    final profileRepo = repo ?? ProfileLocationRepository(storage);
    final savedProfile = profileRepo.readLocal();
    final saved = storage.getLastKnownLocation();
    final lat = savedProfile?.latitude ?? saved?.lat ?? _defaultLat;
    final lon = savedProfile?.longitude ?? saved?.lon ?? _defaultLon;
    final nowUtc = clock().toUtc();
    return SkyState(
      astronomy: AstronomyService.snapshot(
        instantUtc: nowUtc,
        latitude: lat,
        longitude: lon,
      ),
      autoSolarTheme: storage.autoSolarTheme,
      usingLiveLocation: savedProfile != null || saved != null,
      profileLocation: savedProfile,
    );
  }

  /// Hydrates `users/{uid}/profile/location` whenever auth user changes.
  Future<void> setAuthContext({String? uid, required bool isGuest}) async {
    _activeUid = uid;
    _isGuest = isGuest;
    if (isGuest || uid == null || uid.isEmpty) return;

    final remoteLoc = await _locationRepo.fetchLocation(
      uid: uid,
      isGuest: false,
    );
    if (isClosed || remoteLoc == null) return;

    final astronomy = AstronomyService.snapshot(
      instantUtc: _clock().toUtc(),
      latitude: remoteLoc.latitude,
      longitude: remoteLoc.longitude,
    );
    emit(
      state.copyWith(
        astronomy: astronomy,
        profileLocation: remoteLoc,
        usingLiveLocation: true,
        isManualMode: remoteLoc.source == LocationSource.manual,
        manualCityLabel: remoteLoc.source == LocationSource.manual
            ? remoteLoc.label
            : state.manualCityLabel,
      ),
    );
  }

  void setLocationConfig({required bool isManual, required String manualCity}) {
    emit(
      state.copyWith(
        isManualMode: isManual,
        manualCityLabel: manualCity.trim(),
      ),
    );
  }

  /// Fetches live location & sky data once at app launch. Subsequent tab
  /// switches skip auto-fetching; use [loadLiveSky] from the Sync action.
  Future<void> loadOnAppLaunch() async {
    if (_hasLaunchedLocationFetch) return;
    _hasLaunchedLocationFetch = true;
    await loadLiveSky(requestPermission: !state.isManualMode);
  }

  /// Resolves live GPS/coarse coordinates, recomputes local moon/sun state,
  /// fetches Open-Meteo weather, and applies Auto-Solar theme if enabled.
  ///
  /// When [state.isManualMode] is true and [requestPermission] is explicitly
  /// triggered (`Enable Location` / `Sync Sky`), emits
  /// [SkyLocationNotice.manualRequiresPreciseLocation] cleanly without forcing
  /// GPS override.
  Future<void> loadLiveSky({
    bool requestPermission = false,
    bool forceWeatherRefresh = false,
  }) async {
    if (requestPermission && state.isManualMode) {
      emit(
        state.copyWith(
          locationNotice: SkyLocationNotice.manualRequiresPreciseLocation,
          locationNoticeId: state.locationNoticeId + 1,
        ),
      );
      return;
    }

    if (state.isRefreshing) return;
    emit(state.copyWith(isRefreshing: true));

    var lat = state.astronomy.latitude;
    var lon = state.astronomy.longitude;
    var permStatus = state.permissionStatus;
    var liveLoc = state.usingLiveLocation;
    var nextProfile = state.profileLocation;
    SkyLocationNotice? notice;

    if (!state.isManualMode) {
      final locResult = await _locationService.resolveLocation(
        requestIfNeeded: requestPermission,
      );
      if (locResult != null) {
        permStatus = locResult.status;
        switch (locResult.status) {
          case LocationAccessStatus.granted:
            lat = locResult.latitude;
            lon = locResult.longitude;
            liveLoc = true;
            await _storage.saveLastKnownLocation(lat, lon);
            final label = _geocoding.reverseGeocodeLabel(lat, lon);
            nextProfile = UserLocation(
              label: label,
              latitude: lat,
              longitude: lon,
              source: LocationSource.gps,
              updatedAtUtc: _clock().toUtc(),
            );
            await _locationRepo.saveLocation(
              nextProfile,
              uid: _activeUid,
              isGuest: _isGuest,
            );
            if (requestPermission) {
              notice = SkyLocationNotice.resolved;
            }
          case LocationAccessStatus.denied:
            if (requestPermission) notice = SkyLocationNotice.denied;
          case LocationAccessStatus.deniedForever:
            if (requestPermission) notice = SkyLocationNotice.deniedForever;
          case LocationAccessStatus.serviceDisabled:
            if (requestPermission) notice = SkyLocationNotice.serviceDisabled;
        }
      }
    }

    final astronomy = AstronomyService.snapshot(
      instantUtc: _clock().toUtc(),
      latitude: lat,
      longitude: lon,
    );

    final weather = await _weatherService.fetchWeather(
      latitude: lat,
      longitude: lon,
      forceRefresh: forceWeatherRefresh,
    );

    final nextState = state.copyWith(
      astronomy: astronomy,
      weather: weather,
      permissionStatus: permStatus,
      isRefreshing: false,
      usingLiveLocation: liveLoc,
      profileLocation: nextProfile,
      locationNotice: notice,
      locationNoticeId: notice != null
          ? state.locationNoticeId + 1
          : state.locationNoticeId,
    );
    emit(nextState);

    if (nextState.autoSolarTheme) {
      await _themes.applySolarTheme(isDaylight: nextState.isDaylight);
    }
  }

  Future<void> setAutoSolarTheme(bool enabled) async {
    await _storage.setAutoSolarTheme(enabled);
    emit(state.copyWith(autoSolarTheme: enabled));
    if (enabled) {
      await _themes.applySolarTheme(isDaylight: state.isDaylight);
    }
  }

  /// Persists and applies a manually chosen city's coordinates and fetches
  /// live astronomy and weather for that location.
  Future<void> applyManualLocation({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    final resolvedLabel = (label != null && label.trim().isNotEmpty)
        ? label.trim()
        : _geocoding.reverseGeocodeLabel(latitude, longitude);
    final savedLoc = UserLocation(
      label: resolvedLabel,
      latitude: latitude,
      longitude: longitude,
      source: LocationSource.manual,
      updatedAtUtc: _clock().toUtc(),
    );
    await _locationRepo.saveLocation(
      savedLoc,
      uid: _activeUid,
      isGuest: _isGuest,
    );
    final astronomy = AstronomyService.snapshot(
      instantUtc: _clock().toUtc(),
      latitude: latitude,
      longitude: longitude,
    );
    final weather = await _weatherService.fetchWeather(
      latitude: latitude,
      longitude: longitude,
      forceRefresh: true,
    );
    final nextState = state.copyWith(
      astronomy: astronomy,
      weather: weather ?? state.weather,
      usingLiveLocation: true,
      isManualMode: true,
      manualCityLabel: resolvedLabel,
      profileLocation: savedLoc,
    );
    emit(nextState);
    if (nextState.autoSolarTheme) {
      await _themes.applySolarTheme(isDaylight: nextState.isDaylight);
    }
  }

  /// Clears saved user location from local cache and `users/{uid}/profile/location`.
  Future<void> clearSavedLocation() async {
    await _locationRepo.clearLocation(uid: _activeUid, isGuest: _isGuest);
    final astronomy = AstronomyService.snapshot(
      instantUtc: _clock().toUtc(),
      latitude: _defaultLat,
      longitude: _defaultLon,
    );
    emit(
      state.copyWith(
        astronomy: astronomy,
        usingLiveLocation: false,
        manualCityLabel: '',
        clearProfileLocation: true,
        locationNotice: SkyLocationNotice.cleared,
        locationNoticeId: state.locationNoticeId + 1,
      ),
    );
  }

  /// Applies a deterministic snapshot in tests or preview modes.
  Future<void> applyManualSnapshot({
    required double latitude,
    required double longitude,
    DateTime? instantUtc,
    WeatherSnapshot? weather,
  }) async {
    final astronomy = AstronomyService.snapshot(
      instantUtc: (instantUtc ?? _clock()).toUtc(),
      latitude: latitude,
      longitude: longitude,
    );
    final nextState = state.copyWith(
      astronomy: astronomy,
      weather: weather,
      usingLiveLocation: true,
    );
    emit(nextState);
    if (nextState.autoSolarTheme) {
      await _themes.applySolarTheme(isDaylight: nextState.isDaylight);
    }
  }

  Future<bool> openLocationSettings() =>
      _locationService.openAppLocationSettings();

  Future<bool> openSystemLocationServices() =>
      _locationService.openSystemLocationServices();
}
