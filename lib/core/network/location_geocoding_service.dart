import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

/// Immutable city location match returned by [LocationGeocodingService].
class CityLocationOption {
  const CityLocationOption({
    required this.name,
    required this.country,
    required this.latitude,
    required this.longitude,
    this.admin1,
  });

  final String name;
  final String country;
  final String? admin1;
  final double latitude;
  final double longitude;

  String get displayName {
    final region = admin1?.trim();
    if (region != null &&
        region.isNotEmpty &&
        region.toLowerCase() != name.toLowerCase()) {
      return '$name, $region, $country';
    }
    return '$name, $country';
  }

  String get coordsLabel =>
      '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°';
}

/// Searches cities for Settings -> Location Source -> Manual City using
/// curated offline fallback matches plus live Open-Meteo Geocoding API results.
class LocationGeocodingService {
  LocationGeocodingService({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  static const List<CityLocationOption> _curatedCities = [
    CityLocationOption(
      name: 'Pune',
      admin1: 'Maharashtra',
      country: 'India',
      latitude: 18.5204,
      longitude: 73.8567,
    ),
    CityLocationOption(
      name: 'Mumbai',
      admin1: 'Maharashtra',
      country: 'India',
      latitude: 19.0760,
      longitude: 72.8777,
    ),
    CityLocationOption(
      name: 'New Delhi',
      admin1: 'Delhi',
      country: 'India',
      latitude: 28.6139,
      longitude: 77.2090,
    ),
    CityLocationOption(
      name: 'Bengaluru',
      admin1: 'Karnataka',
      country: 'India',
      latitude: 12.9716,
      longitude: 77.5946,
    ),
    CityLocationOption(
      name: 'Hyderabad',
      admin1: 'Telangana',
      country: 'India',
      latitude: 17.3850,
      longitude: 78.4867,
    ),
    CityLocationOption(
      name: 'Chennai',
      admin1: 'Tamil Nadu',
      country: 'India',
      latitude: 13.0827,
      longitude: 80.2707,
    ),
    CityLocationOption(
      name: 'Kolkata',
      admin1: 'West Bengal',
      country: 'India',
      latitude: 22.5726,
      longitude: 88.3639,
    ),
    CityLocationOption(
      name: 'Karachi',
      admin1: 'Sindh',
      country: 'Pakistan',
      latitude: 24.8607,
      longitude: 67.0011,
    ),
    CityLocationOption(
      name: 'Lahore',
      admin1: 'Punjab',
      country: 'Pakistan',
      latitude: 31.5204,
      longitude: 74.3587,
    ),
    CityLocationOption(
      name: 'Islamabad',
      admin1: 'Islamabad',
      country: 'Pakistan',
      latitude: 33.6844,
      longitude: 73.0479,
    ),
    CityLocationOption(
      name: 'Dubai',
      admin1: 'Dubai',
      country: 'United Arab Emirates',
      latitude: 25.2048,
      longitude: 55.2708,
    ),
    CityLocationOption(
      name: 'Riyadh',
      admin1: 'Riyadh',
      country: 'Saudi Arabia',
      latitude: 24.7136,
      longitude: 46.6753,
    ),
    CityLocationOption(
      name: 'Cairo',
      admin1: 'Cairo',
      country: 'Egypt',
      latitude: 30.0444,
      longitude: 31.2357,
    ),
    CityLocationOption(
      name: 'London',
      admin1: 'England',
      country: 'United Kingdom',
      latitude: 51.5072,
      longitude: -0.1276,
    ),
    CityLocationOption(
      name: 'Paris',
      admin1: 'Île-de-France',
      country: 'France',
      latitude: 48.8566,
      longitude: 2.3522,
    ),
    CityLocationOption(
      name: 'Lisbon',
      admin1: 'Lisbon',
      country: 'Portugal',
      latitude: 38.7223,
      longitude: -9.1393,
    ),
    CityLocationOption(
      name: 'São Paulo',
      admin1: 'São Paulo',
      country: 'Brazil',
      latitude: -23.5505,
      longitude: -46.6333,
    ),
    CityLocationOption(
      name: 'New York',
      admin1: 'New York',
      country: 'United States',
      latitude: 40.7128,
      longitude: -74.0060,
    ),
    CityLocationOption(
      name: 'San Francisco',
      admin1: 'California',
      country: 'United States',
      latitude: 37.7749,
      longitude: -122.4194,
    ),
    CityLocationOption(
      name: 'Tokyo',
      admin1: 'Tokyo',
      country: 'Japan',
      latitude: 35.6762,
      longitude: 139.6503,
    ),
    CityLocationOption(
      name: 'Beijing',
      admin1: 'Beijing',
      country: 'China',
      latitude: 39.9042,
      longitude: 116.4074,
    ),
    CityLocationOption(
      name: 'Shanghai',
      admin1: 'Shanghai',
      country: 'China',
      latitude: 31.2304,
      longitude: 121.4737,
    ),
    CityLocationOption(
      name: 'Singapore',
      country: 'Singapore',
      latitude: 1.3521,
      longitude: 103.8198,
    ),
    CityLocationOption(
      name: 'Sydney',
      admin1: 'New South Wales',
      country: 'Australia',
      latitude: -33.8688,
      longitude: 151.2093,
    ),
  ];

  /// Instant offline matches from [_curatedCities] so typing immediately
  /// surfaces suggestions without waiting for network round-trips.
  List<CityLocationOption> matchOffline(String query, {int limit = 6}) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return _curatedCities.take(limit).toList();
    return _curatedCities
        .where(
          (c) =>
              c.name.toLowerCase().contains(clean) ||
              c.country.toLowerCase().contains(clean) ||
              (c.admin1?.toLowerCase().contains(clean) ?? false),
        )
        .take(limit)
        .toList();
  }

  /// Queries Open-Meteo Geocoding API and falls back cleanly to [matchOffline].
  Future<List<CityLocationOption>> search(String query, {int limit = 6}) async {
    final clean = query.trim();
    final offline = matchOffline(clean, limit: limit);
    if (clean.length < 2) return offline;

    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': clean,
      'count': '$limit',
      'language': 'en',
      'format': 'json',
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) return offline;
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) return offline;
      final rawResults = decoded['results'];
      if (rawResults is! List) return offline;

      final live = <CityLocationOption>[];
      final seen = <String>{};
      for (final item in rawResults) {
        if (item is! Map) continue;
        final name = item['name']?.toString().trim() ?? '';
        final country = item['country']?.toString().trim() ?? '';
        final lat = (item['latitude'] as num?)?.toDouble();
        final lon = (item['longitude'] as num?)?.toDouble();
        if (name.isEmpty || lat == null || lon == null) continue;
        final key = '${name.toLowerCase()}|${country.toLowerCase()}';
        if (!seen.add(key)) continue;
        live.add(
          CityLocationOption(
            name: name,
            country: country.isEmpty ? 'Unknown' : country,
            admin1: item['admin1']?.toString(),
            latitude: lat,
            longitude: lon,
          ),
        );
      }
      return live.isNotEmpty ? live.take(limit).toList() : offline;
    } catch (_) {
      return offline;
    }
  }

  /// Finds the nearest known curated city within [maxDistanceKm] using spherical
  /// distance so GPS coordinates quickly resolve to a readable city label offline.
  CityLocationOption? nearestCuratedCity(
    double latitude,
    double longitude, {
    double maxDistanceKm = 85.0,
  }) {
    CityLocationOption? best;
    var bestDist = double.infinity;
    for (final city in _curatedCities) {
      final dKm = _haversineKm(
        latitude,
        longitude,
        city.latitude,
        city.longitude,
      );
      if (dKm < bestDist && dKm <= maxDistanceKm) {
        bestDist = dKm;
        best = city;
      }
    }
    return best;
  }

  /// Produces a readable display label for resolved GPS coordinates.
  String reverseGeocodeLabel(double latitude, double longitude) {
    final near = nearestCuratedCity(latitude, longitude);
    if (near != null) return near.displayName;
    return '${latitude.toStringAsFixed(2)}°, ${longitude.toStringAsFixed(2)}°';
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const rKm = 6371.0;
    final dLat = (lat2 - lat1) * math.pi / 180.0;
    final dLon = (lon2 - lon1) * math.pi / 180.0;
    final a =
        math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * math.pi / 180.0) *
            math.cos(lat2 * math.pi / 180.0) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    return 2 * rKm * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }
}
