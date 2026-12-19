import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../domain/models/hospital.dart';
import '../../domain/models/hospital_match.dart';

class MapCoordinate {
  const MapCoordinate(this.lat, this.lng);

  final double lat;
  final double lng;
}

class OsrmTableResult {
  const OsrmTableResult({
    required this.metrics,
    required this.ok,
    required this.isOffline,
  });

  final Map<String, RouteMetric> metrics;
  final bool ok;
  final bool isOffline;
}

/// Service wrapping the free OSRM routing API with short timeouts and clean fallback.
class OsrmService {
  static const String _baseUrl = 'https://router.project-osrm.org';

  Future<bool> hasInternetAccess() async {
    try {
      final result = await InternetAddress.lookup('router.project-osrm.org')
          .timeout(const Duration(seconds: 2));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<OsrmTableResult> fetchTable({
    required OriginLocation origin,
    required List<Hospital> hospitals,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    if (hospitals.isEmpty) {
      return const OsrmTableResult(metrics: {}, ok: false, isOffline: false);
    }

    final coords = [
      '${origin.lng},${origin.lat}',
      ...hospitals.map((h) => '${h.lng},${h.lat}'),
    ].join(';');

    final uri = Uri.parse(
      '$_baseUrl/table/v1/driving/$coords?sources=0&annotations=duration,distance',
    );

    try {
      final res = await http.get(uri).timeout(timeout);
      if (res.statusCode != 200) {
        return const OsrmTableResult(metrics: {}, ok: false, isOffline: false);
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (data['code'] != 'Ok') {
        return const OsrmTableResult(metrics: {}, ok: false, isOffline: false);
      }

      final durations = (data['durations'] as List<dynamic>?)?.firstOrNull
          as List<dynamic>?;
      final distances = (data['distances'] as List<dynamic>?)?.firstOrNull
          as List<dynamic>?;

      if (durations == null || distances == null) {
        return const OsrmTableResult(metrics: {}, ok: false, isOffline: false);
      }

      final metrics = <String, RouteMetric>{};
      for (var i = 0; i < hospitals.length; i++) {
        final dur = durations[i + 1];
        final dist = distances[i + 1];
        if (dur is num && dist is num) {
          metrics[hospitals[i].id] = RouteMetric(
            durationSeconds: dur.toDouble(),
            distanceMeters: dist.toDouble(),
          );
        }
      }
      return OsrmTableResult(metrics: metrics, ok: true, isOffline: false);
    } on SocketException {
      return const OsrmTableResult(metrics: {}, ok: false, isOffline: true);
    } catch (_) {
      final online = await hasInternetAccess();
      return OsrmTableResult(metrics: const {}, ok: false, isOffline: !online);
    }
  }

  Future<List<MapCoordinate>?> fetchRouteGeometry({
    required OriginLocation origin,
    required Hospital destination,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/route/v1/driving/${origin.lng},${origin.lat};'
      '${destination.lng},${destination.lat}?overview=full&geometries=geojson',
    );

    try {
      final res = await http.get(uri).timeout(timeout);
      if (res.statusCode != 200) return null;
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final routes = data['routes'] as List<dynamic>?;
      final firstRoute = routes?.firstOrNull as Map<String, dynamic>?;
      final geometry = firstRoute?['geometry'] as Map<String, dynamic>?;
      final coords = geometry?['coordinates'] as List<dynamic>?;
      if (coords == null) return null;

      return coords
          .whereType<List<dynamic>>()
          .where((c) => c.length >= 2)
          .map(
            (c) => MapCoordinate(
              (c[1] as num).toDouble(),
              (c[0] as num).toDouble(),
            ),
          )
          .toList();
    } catch (_) {
      return null;
    }
  }
}
