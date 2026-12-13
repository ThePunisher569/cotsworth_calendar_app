import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

enum LocationAccessStatus { granted, denied, deniedForever, serviceDisabled }

class LocationResult {
  const LocationResult({
    required this.status,
    required this.latitude,
    required this.longitude,
    this.isFallback = false,
  });

  final LocationAccessStatus status;
  final double latitude;
  final double longitude;
  final bool isFallback;
}

/// Cross-platform location permission & coordinate state machine (Android, iOS, Web).
class LocationPermissionService {
  const LocationPermissionService({
    this.isWebOverride,
    this.isServiceEnabledOverride,
    this.checkNativePermissionOverride,
    this.requestNativePermissionOverride,
    this.checkGeoPermissionOverride,
    this.requestGeoPermissionOverride,
    this.getCurrentCoordinatesOverride,
    this.openAppSettingsOverride,
    this.openLocationSettingsOverride,
  });

  final bool? isWebOverride;
  final Future<bool> Function()? isServiceEnabledOverride;
  final Future<ph.PermissionStatus> Function()? checkNativePermissionOverride;
  final Future<ph.PermissionStatus> Function()? requestNativePermissionOverride;
  final Future<LocationPermission> Function()? checkGeoPermissionOverride;
  final Future<LocationPermission> Function()? requestGeoPermissionOverride;
  final Future<({double latitude, double longitude})> Function()?
  getCurrentCoordinatesOverride;
  final Future<bool> Function()? openAppSettingsOverride;
  final Future<bool> Function()? openLocationSettingsOverride;

  bool get _isWeb => isWebOverride ?? kIsWeb;

  /// Evaluates `(serviceEnabled × permission)` across native and Web platforms,
  /// optionally prompting the user when [requestIfNeeded] is `true`.
  Future<LocationResult?> resolveLocation({
    bool requestIfNeeded = false,
  }) async {
    try {
      final serviceEnabled = await (isServiceEnabledOverride != null
          ? isServiceEnabledOverride!()
          : Geolocator.isLocationServiceEnabled());
      if (!serviceEnabled) {
        return const LocationResult(
          status: LocationAccessStatus.serviceDisabled,
          latitude: 0,
          longitude: 0,
          isFallback: true,
        );
      }

      if (!_isWeb) {
        var phStatus = await (checkNativePermissionOverride != null
            ? checkNativePermissionOverride!()
            : ph.Permission.locationWhenInUse.status);
        if (phStatus.isDenied && requestIfNeeded) {
          phStatus = await (requestNativePermissionOverride != null
              ? requestNativePermissionOverride!()
              : ph.Permission.locationWhenInUse.request());
        }
        if (phStatus.isPermanentlyDenied || phStatus.isRestricted) {
          return const LocationResult(
            status: LocationAccessStatus.deniedForever,
            latitude: 0,
            longitude: 0,
            isFallback: true,
          );
        }
        if (!phStatus.isGranted && !phStatus.isLimited) {
          return const LocationResult(
            status: LocationAccessStatus.denied,
            latitude: 0,
            longitude: 0,
            isFallback: true,
          );
        }
      } else {
        var geoPerm = await (checkGeoPermissionOverride != null
            ? checkGeoPermissionOverride!()
            : Geolocator.checkPermission());
        if (geoPerm == LocationPermission.denied && requestIfNeeded) {
          geoPerm = await (requestGeoPermissionOverride != null
              ? requestGeoPermissionOverride!()
              : Geolocator.requestPermission());
        }
        if (geoPerm == LocationPermission.deniedForever) {
          return const LocationResult(
            status: LocationAccessStatus.deniedForever,
            latitude: 0,
            longitude: 0,
            isFallback: true,
          );
        }
        if (geoPerm == LocationPermission.denied ||
            geoPerm == LocationPermission.unableToDetermine) {
          return const LocationResult(
            status: LocationAccessStatus.denied,
            latitude: 0,
            longitude: 0,
            isFallback: true,
          );
        }
      }

      final coords = getCurrentCoordinatesOverride != null
          ? await getCurrentCoordinatesOverride!()
          : await (() async {
              final pos = await Geolocator.getCurrentPosition(
                locationSettings: const LocationSettings(
                  accuracy: LocationAccuracy.low,
                  timeLimit: Duration(seconds: 8),
                ),
              );
              return (latitude: pos.latitude, longitude: pos.longitude);
            })();

      return LocationResult(
        status: LocationAccessStatus.granted,
        latitude: coords.latitude,
        longitude: coords.longitude,
      );
    } catch (_) {
      return const LocationResult(
        status: LocationAccessStatus.denied,
        latitude: 0,
        longitude: 0,
        isFallback: true,
      );
    }
  }

  /// Opens OS app permission settings on Android/iOS (`false` on Web).
  Future<bool> openAppLocationSettings() async {
    if (_isWeb) return false;
    if (openAppSettingsOverride != null) return openAppSettingsOverride!();
    return ph.openAppSettings();
  }

  /// Opens system GPS / Location toggle screen on Android/iOS (`false` on Web).
  Future<bool> openSystemLocationServices() async {
    if (_isWeb) return false;
    if (openLocationSettingsOverride != null) {
      return openLocationSettingsOverride!();
    }
    return Geolocator.openLocationSettings();
  }
}
