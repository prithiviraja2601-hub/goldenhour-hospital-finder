import 'dart:math' as math;

import '../models/hospital.dart';
import '../models/hospital_match.dart';
import '../models/triage_rule.dart';

const double _earthRadiusKm = 6371.0;

double _toRad(double deg) => deg * math.pi / 180.0;

/// Great-circle Haversine distance in kilometers.
double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  final dLat = _toRad(lat2 - lat1);
  final dLng = _toRad(lng2 - lng1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRad(lat1)) *
          math.cos(_toRad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return _earthRadiusKm * c;
}

/// Realistic urban/highway ambulance speed fallback when OSRM is unavailable.
int estimateFallbackEtaMinutes(double distanceKm) {
  final effectiveRoadKm = distanceKm * 1.25;
  final avgSpeedKmh = distanceKm < 8 ? 26.0 : 36.0;
  final mins = ((effectiveRoadKm / avgSpeedKmh) * 60).round();
  return math.max(2, mins);
}

int daysSinceVerified(String verifiedOn, {DateTime? now}) {
  if (verifiedOn.isEmpty) return 30;
  final parsed = DateTime.tryParse(verifiedOn);
  if (parsed == null) return 30;
  final ref = now ?? DateTime.now();
  final diff = ref.difference(parsed).inDays;
  return math.max(0, diff);
}

/// Evaluates, filters, and ranks hospitals for an injury rule and origin.
MatchingResult matchAndRankHospitals({
  required List<Hospital> hospitals,
  required InjuryRule? rule,
  required OriginLocation origin,
  Map<String, RouteMetric> routeMetricsMap = const {},
  bool isCritical = false,
  ScoringWeights weights = const ScoringWeights(),
  DateTime? now,
}) {
  if (rule == null || hospitals.isEmpty) {
    return const MatchingResult(
      fullMatches: [],
      partialMatches: [],
      skippedNearer: [],
      isPartialFallback: false,
    );
  }

  final mustHave = rule.mustHave;
  final goodToHave = rule.goodToHave;
  final totalRuleItems = mustHave.length + goodToHave.length;

  final evaluated = hospitals.map((hospital) {
    final matchedMust = <String>[];
    final missingMust = <String>[];
    for (final req in mustHave) {
      if (hospital.checkFacility(req)) {
        matchedMust.add(req);
      } else {
        missingMust.add(req);
      }
    }

    final matchedGood = <String>[];
    final missingGood = <String>[];
    for (final opt in goodToHave) {
      if (hospital.checkFacility(opt)) {
        matchedGood.add(opt);
      } else {
        missingGood.add(opt);
      }
    }

    final straightKm = haversineKm(
      origin.lat,
      origin.lng,
      hospital.lat,
      hospital.lng,
    );
    final osrmMetric = routeMetricsMap[hospital.id];
    final hasOsrm =
        osrmMetric != null && osrmMetric.durationSeconds > 0;

    final distanceKm = double.parse(
      (hasOsrm ? osrmMetric.distanceMeters / 1000.0 : straightKm)
          .toStringAsFixed(1),
    );
    final etaMinutes = hasOsrm
        ? math.max(1, (osrmMetric.durationSeconds / 60.0).round())
        : estimateFallbackEtaMinutes(straightKm);
    final routingSource =
        hasOsrm ? RoutingSource.osrm : RoutingSource.fallback;

    final travelTimeScore = (1.0 - etaMinutes / 60.0).clamp(0.0, 1.0);
    final facilityRatio = totalRuleItems > 0
        ? (matchedMust.length + matchedGood.length) / totalRuleItems
        : 1.0;

    double bedAvailability = (hospital.icuBedsFree / 8.0).clamp(0.0, 1.0);
    if (isCritical &&
        hospital.icuBedsFree > 0 &&
        hospital.ventilatorsFree > 0) {
      bedAvailability = (bedAvailability * 0.8 + 0.2).clamp(0.0, 1.0);
    }

    final verifiedDays = daysSinceVerified(hospital.verifiedOn, now: now);
    final verificationFreshness =
        (1.0 - verifiedDays / 30.0).clamp(0.0, 1.0);

    final rawScore = weights.travelTime * travelTimeScore +
        weights.facilityMatch * facilityRatio +
        weights.bedAvailability * bedAvailability +
        weights.verificationFreshness * verificationFreshness;

    final criticalPenalty =
        isCritical && mustHave.contains('icu') && hospital.icuBedsFree == 0
            ? 0.12
            : 0.0;

    final mustRatio =
        mustHave.isNotEmpty ? matchedMust.length / mustHave.length : 1.0;
    final partialScore = mustRatio * 0.65 + rawScore * 0.35;

    return HospitalMatch(
      hospital: hospital,
      matchedMustHave: matchedMust,
      missingMustHave: missingMust,
      matchedGoodToHave: matchedGood,
      missingGoodToHave: missingGood,
      distanceKm: distanceKm,
      straightLineKm: double.parse(straightKm.toStringAsFixed(1)),
      etaMinutes: etaMinutes,
      routingSource: routingSource,
      verifiedDays: verifiedDays,
      facilityMatchPercent: (facilityRatio * 100).round(),
      score: double.parse((rawScore - criticalPenalty).toStringAsFixed(4)),
      partialScore: double.parse(partialScore.toStringAsFixed(4)),
      isFullMatch: missingMust.isEmpty,
    );
  }).toList();

  final fullMatches = evaluated.where((m) => m.isFullMatch).toList()
    ..sort((a, b) {
      final scoreCmp = b.score.compareTo(a.score);
      if (scoreCmp != 0) return scoreCmp;
      return a.etaMinutes.compareTo(b.etaMinutes);
    });

  if (fullMatches.isNotEmpty) {
    final best = fullMatches.first;
    final skippedNearer = evaluated
        .where(
          (m) =>
              !m.isFullMatch &&
              (m.distanceKm <= best.distanceKm ||
                  m.etaMinutes <= best.etaMinutes),
        )
        .toList()
      ..sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    return MatchingResult(
      fullMatches: fullMatches,
      partialMatches: const [],
      skippedNearer: skippedNearer,
      isPartialFallback: false,
    );
  }

  final partialMatches = List<HospitalMatch>.from(evaluated)
    ..sort((a, b) {
      final pCmp = b.partialScore.compareTo(a.partialScore);
      if (pCmp != 0) return pCmp;
      return a.etaMinutes.compareTo(b.etaMinutes);
    });

  return MatchingResult(
    fullMatches: const [],
    partialMatches: partialMatches,
    skippedNearer: const [],
    isPartialFallback: true,
  );
}

class VoiceParseResult {
  const VoiceParseResult({this.injuryId, required this.isCritical});

  final String? injuryId;
  final bool isCritical;
}

const Map<String, List<String>> _keywordRules = {
  'multiple_injuries': ['multiple', 'polytrauma', 'poly trauma', 'பல காய', 'பலத்த'],
  'head': ['head', 'brain', 'skull', 'concussion', 'தலை'],
  'spine': ['spine', 'spinal', 'back', 'neck', 'முதுகு', 'முதுகெலும்பு'],
  'severe_bleeding': ['bleed', 'blood', 'hemorrhage', 'haemorrhage', 'இரத்த'],
  'chest_abdomen': ['chest', 'abdomen', 'stomach', 'rib', 'internal', 'மார்பு', 'வயிறு'],
  'fracture': ['fracture', 'broken', 'bone', 'leg', 'arm', 'எலும்பு', 'முறிவு'],
  'burns': ['burn', 'fire', 'scald', 'தீ', 'தீக்காயம்'],
  'cardiac': ['cardiac', 'heart', 'attack', 'pulse', 'இதய', 'நெஞ்சு'],
  'child': ['child', 'kid', 'baby', 'infant', 'pediatric', 'குழந்தை'],
  'pregnancy': ['pregnan', 'maternity', 'labor', 'labour', 'delivery', 'கர்ப்ப', 'பிரசவ'],
};

const List<String> _criticalPatterns = [
  'unconscious',
  'critical',
  'not responding',
  'unresponsive',
  'coma',
  'severe',
  'மயக்கம்',
  'ஆபத்தான',
  'சுயநினைவு',
];

VoiceParseResult parseVoiceTranscript(String transcript) {
  final normalized = transcript.toLowerCase();
  String? injuryId;
  for (final entry in _keywordRules.entries) {
    if (entry.value.any((p) => normalized.contains(p))) {
      injuryId = entry.key;
      break;
    }
  }
  final isCritical = _criticalPatterns.any((p) => normalized.contains(p));
  return VoiceParseResult(injuryId: injuryId, isCritical: isCritical);
}
