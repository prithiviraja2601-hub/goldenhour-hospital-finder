import 'hospital.dart';

class OriginLocation {
  const OriginLocation({
    required this.id,
    required this.label,
    required this.lat,
    required this.lng,
  });

  final String id;
  final String label;
  final double lat;
  final double lng;
}

class RouteMetric {
  const RouteMetric({
    required this.durationSeconds,
    required this.distanceMeters,
  });

  final double durationSeconds;
  final double distanceMeters;
}

enum RoutingSource { osrm, fallback }

class HospitalMatch {
  const HospitalMatch({
    required this.hospital,
    required this.matchedMustHave,
    required this.missingMustHave,
    required this.matchedGoodToHave,
    required this.missingGoodToHave,
    required this.distanceKm,
    required this.straightLineKm,
    required this.etaMinutes,
    required this.routingSource,
    required this.verifiedDays,
    required this.facilityMatchPercent,
    required this.score,
    required this.partialScore,
    required this.isFullMatch,
  });

  final Hospital hospital;
  final List<String> matchedMustHave;
  final List<String> missingMustHave;
  final List<String> matchedGoodToHave;
  final List<String> missingGoodToHave;
  final double distanceKm;
  final double straightLineKm;
  final int etaMinutes;
  final RoutingSource routingSource;
  final int verifiedDays;
  final int facilityMatchPercent;
  final double score;
  final double partialScore;
  final bool isFullMatch;
}

class MatchingResult {
  const MatchingResult({
    required this.fullMatches,
    required this.partialMatches,
    required this.skippedNearer,
    required this.isPartialFallback,
  });

  final List<HospitalMatch> fullMatches;
  final List<HospitalMatch> partialMatches;
  final List<HospitalMatch> skippedNearer;
  final bool isPartialFallback;

  List<HospitalMatch> get activeList =>
      isPartialFallback ? partialMatches : fullMatches;
}
