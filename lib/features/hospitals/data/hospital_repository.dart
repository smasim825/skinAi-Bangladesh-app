import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/features/hospitals/domain/hospital_model.dart';

final hospitalRepositoryProvider = Provider<HospitalRepository>((ref) {
  return HospitalRepository(
    Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 6),
        receiveTimeout: const Duration(seconds: 8),
      ),
    ),
  );
});

/// Finds nearby hospitals in Bangladesh using OpenStreetMap Overpass API,
/// matching `map/hospital_finder.py` in the backend repo, with instant
/// DGHS division-level Medical College Hospital fallback and per-district caching.
class HospitalRepository {
  HospitalRepository(this._dio);

  final Dio _dio;
  final Map<String, List<HospitalInfo>> _cache = {};

  static const _overpassUrl = 'https://overpass-api.de/api/interpreter';

  static const Map<String, (double, double)> districtCoords = {
    'Dhaka': (23.8103, 90.4125),
    'Chattogram': (22.3569, 91.7832),
    'Rajshahi': (24.3745, 88.6042),
    'Khulna': (22.8456, 89.5403),
    'Sylhet': (24.8949, 91.8687),
    'Barishal': (22.7010, 90.3535),
    'Rangpur': (25.7439, 89.2752),
    'Mymensingh': (24.7471, 90.4203),
    'Cumilla': (23.4607, 91.1809),
    'Narayanganj': (23.6238, 90.4997),
    'Gazipur': (23.9999, 90.4203),
    "Cox's Bazar": (21.4272, 92.0058),
    'Bogura': (24.8465, 89.3773),
    'Jashore': (23.1667, 89.2167),
    'Dinajpur': (25.6279, 88.6338),
    'Tangail': (24.2513, 89.9167),
    'Faridpur': (23.6070, 89.8429),
    'Noakhali': (22.8696, 91.0988),
    'Pabna': (24.0064, 89.2372),
    'Kushtia': (23.9014, 89.1203),
    'Feni': (23.0183, 91.3976),
    'Brahmanbaria': (23.9571, 91.1115),
    'Habiganj': (24.3745, 91.4156),
    'Moulvibazar': (24.4826, 91.7774),
    'Sunamganj': (25.0657, 91.3950),
    'Jamalpur': (24.9372, 89.9378),
    'Sirajganj': (24.4536, 89.7058),
    'Satkhira': (22.7183, 89.0683),
    'Patuakhali': (22.3596, 90.3296),
    'Rangamati': (22.6523, 92.1803),
    'Bandarban': (22.1953, 92.2183),
  };

  static const List<HospitalInfo> _dghsDivisionFallback = [
    HospitalInfo(
      name: 'Dhaka Medical College Hospital',
      address: 'Bakshi Bazar, Dhaka',
      lat: 23.7248,
      lon: 90.3976,
      distanceKm: 0,
      phone: '02-55165088',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Chittagong Medical College Hospital',
      address: 'K B Fazlul Kader Rd, Chattogram',
      lat: 22.3574,
      lon: 91.8225,
      distanceKm: 0,
      phone: '031-636368',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Rajshahi Medical College Hospital',
      address: 'Rajshahi',
      lat: 24.3673,
      lon: 88.5890,
      distanceKm: 0,
      phone: '0721-772150',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Khulna Medical College Hospital',
      address: 'Khulna',
      lat: 22.8328,
      lon: 89.5396,
      distanceKm: 0,
      phone: '041-731012',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Sylhet MAG Osmani Medical College Hospital',
      address: 'Sylhet',
      lat: 24.8906,
      lon: 91.8833,
      distanceKm: 0,
      phone: '0821-713375',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Barisal Sher-E-Bangla Medical College Hospital',
      address: 'Barishal',
      lat: 22.7108,
      lon: 90.3616,
      distanceKm: 0,
      phone: '0431-64213',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Rangpur Medical College Hospital',
      address: 'Rangpur',
      lat: 25.7483,
      lon: 89.2527,
      distanceKm: 0,
      phone: '0521-63970',
      isFallback: true,
    ),
    HospitalInfo(
      name: 'Mymensingh Medical College Hospital',
      address: 'Mymensingh',
      lat: 24.7476,
      lon: 90.4054,
      distanceKm: 0,
      phone: '091-65001',
      isFallback: true,
    ),
  ];

  /// Returns cached hospitals if available, otherwise instant DGHS fallback.
  List<HospitalInfo> getInstantHospitals(String district, {int limit = 5}) {
    final cached = _cache[district];
    if (cached != null && cached.isNotEmpty) return cached;
    final coords = districtCoords[district] ?? (23.8103, 90.4125);
    return _nearestFallback(coords.$1, coords.$2, limit: limit);
  }

  bool hasCached(String district) => _cache.containsKey(district);

  Future<List<HospitalInfo>> findByDistrict(
    String district, {
    int limit = 8,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh && _cache.containsKey(district)) {
      return _cache[district]!;
    }

    final coords = districtCoords[district] ?? (23.8103, 90.4125);
    final lat = coords.$1;
    final lon = coords.$2;

    final query = '''
[out:json][timeout:6];
node["amenity"="hospital"](around:15000,$lat,$lon);
out $limit;
''';

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        _overpassUrl,
        data: {'data': query},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );
      final elements =
          (response.data?['elements'] as List<dynamic>?) ?? const [];
      final results = <HospitalInfo>[];
      for (final el in elements) {
        if (el is! Map<String, dynamic>) continue;
        final tags = (el['tags'] as Map<String, dynamic>?) ?? const {};
        final name = (tags['name:en'] ?? tags['name'])?.toString().trim();
        if (name == null || name.isEmpty) continue;

        final center = el['center'] as Map<String, dynamic>?;
        final elLat =
            ((el['lat'] ?? center?['lat']) as num?)?.toDouble();
        final elLon =
            ((el['lon'] ?? center?['lon']) as num?)?.toDouble();
        if (elLat == null || elLon == null) continue;

        final addrParts = [
          tags['addr:street'],
          tags['addr:city'] ?? district,
        ].whereType<String>().where((s) => s.trim().isNotEmpty).toList();

        results.add(
          HospitalInfo(
            name: name,
            address: addrParts.isEmpty ? district : addrParts.join(', '),
            lat: elLat,
            lon: elLon,
            distanceKm: _haversineKm(lat, lon, elLat, elLon),
            phone: (tags['phone'] ?? tags['contact:phone'])?.toString(),
          ),
        );
      }

      if (results.isNotEmpty) {
        results.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
        final trimmed = results.take(limit).toList();
        _cache[district] = trimmed;
        return trimmed;
      }
    } catch (_) {
      // Fall back to static DGHS division hospitals below.
    }

    return _nearestFallback(lat, lon, limit: 5);
  }

  List<HospitalInfo> _nearestFallback(
    double lat,
    double lon, {
    int limit = 5,
  }) {
    final scored = _dghsDivisionFallback
        .map(
          (h) => HospitalInfo(
            name: h.name,
            address: h.address,
            lat: h.lat,
            lon: h.lon,
            distanceKm: _haversineKm(lat, lon, h.lat, h.lon),
            phone: h.phone,
            isFallback: true,
          ),
        )
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    return scored.take(limit).toList();
  }

  static double _haversineKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadiusKm = 6371.0;
    final dLat = _degToRad(lat2 - lat1);
    final dLon = _degToRad(lon2 - lon1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degToRad(lat1)) *
            math.cos(_degToRad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return double.parse((earthRadiusKm * c).toStringAsFixed(1));
  }

  static double _degToRad(double deg) => deg * (math.pi / 180.0);
}
