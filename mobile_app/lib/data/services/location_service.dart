import '../../domain/models/hospital_match.dart';
import '../../domain/use_cases/hospital_matcher.dart';
import 'platform_bridge.dart';

enum GpsStatus { detecting, gps, demo }

class LocationDetectResult {
  const LocationDetectResult({required this.location, required this.status});

  final OriginLocation location;
  final GpsStatus status;
}

/// Detects device GPS via native platform bridge with Chennai hotspot fallback.
class LocationService {
  LocationService({PlatformBridge? bridge})
      : _bridge = bridge ?? PlatformBridge();

  final PlatformBridge _bridge;

  static const OriginLocation defaultChennaiOrigin = OriginLocation(
    id: 'guindy',
    label: 'Guindy / Kathipara Junction',
    lat: 13.0067,
    lng: 80.2086,
  );

  Future<LocationDetectResult> detectCurrentLocation({
    bool forceExactGps = false,
  }) async {
    final coords = await _bridge.getNativeLocation();
    if (coords == null) {
      return const LocationDetectResult(
        location: defaultChennaiOrigin,
        status: GpsStatus.demo,
      );
    }

    final lat = coords['lat']!;
    final lng = coords['lng']!;
    final distKm = haversineKm(lat, lng, 13.0827, 80.2707);

    if (forceExactGps || distKm <= 80.0) {
      return LocationDetectResult(
        location: OriginLocation(
          id: 'gps',
          label: 'GPS (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})',
          lat: lat,
          lng: lng,
        ),
        status: GpsStatus.gps,
      );
    }

    return const LocationDetectResult(
      location: defaultChennaiOrigin,
      status: GpsStatus.demo,
    );
  }
}
