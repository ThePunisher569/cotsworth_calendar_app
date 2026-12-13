import 'dart:convert';

import 'package:equatable/equatable.dart';

enum LocationSource {
  gps('GPS'),
  manual('Manual');

  const LocationSource(this.label);
  final String label;

  static LocationSource fromString(String? raw) {
    return raw == 'manual' ? LocationSource.manual : LocationSource.gps;
  }
}

/// Persisted user sky location stored per authenticated user under
/// `users/{uid}/profile/location` and cached locally for offline/guest sessions.
class UserLocation extends Equatable {
  const UserLocation({
    required this.label,
    required this.latitude,
    required this.longitude,
    required this.source,
    required this.updatedAtUtc,
  });

  final String label;
  final double latitude;
  final double longitude;
  final LocationSource source;
  final DateTime updatedAtUtc;

  String get coordsLabel =>
      '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°';

  Map<String, dynamic> toMap() => {
    'label': label,
    'latitude': latitude,
    'longitude': longitude,
    'source': source.name,
    'updatedAtUtc': updatedAtUtc.toUtc().toIso8601String(),
  };

  factory UserLocation.fromMap(Map<String, dynamic> map) {
    final label = (map['label']?.toString().trim() ?? '');
    final lat = (map['latitude'] as num?)?.toDouble() ?? 0.0;
    final lon = (map['longitude'] as num?)?.toDouble() ?? 0.0;
    final source = LocationSource.fromString(map['source']?.toString());
    final updatedRaw = map['updatedAtUtc']?.toString();
    final parsed = updatedRaw != null
        ? DateTime.tryParse(updatedRaw)?.toUtc()
        : null;
    return UserLocation(
      label: label.isEmpty
          ? '${lat.toStringAsFixed(2)}°, ${lon.toStringAsFixed(2)}°'
          : label,
      latitude: lat,
      longitude: lon,
      source: source,
      updatedAtUtc: parsed ?? DateTime.now().toUtc(),
    );
  }

  String toJsonString() => jsonEncode(toMap());

  static UserLocation? tryFromJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return UserLocation.fromMap(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return null;
    }
  }

  @override
  List<Object?> get props => [label, latitude, longitude, source, updatedAtUtc];
}
