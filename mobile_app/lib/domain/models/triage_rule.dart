/// Scoring weights loaded from rules.json.
class ScoringWeights {
  const ScoringWeights({
    this.travelTime = 0.5,
    this.facilityMatch = 0.3,
    this.bedAvailability = 0.1,
    this.verificationFreshness = 0.1,
  });

  final double travelTime;
  final double facilityMatch;
  final double bedAvailability;
  final double verificationFreshness;

  factory ScoringWeights.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ScoringWeights();
    return ScoringWeights(
      travelTime: (json['travel_time'] as num?)?.toDouble() ?? 0.5,
      facilityMatch: (json['facility_match'] as num?)?.toDouble() ?? 0.3,
      bedAvailability: (json['bed_availability'] as num?)?.toDouble() ?? 0.1,
      verificationFreshness:
          (json['verification_freshness'] as num?)?.toDouble() ?? 0.1,
    );
  }
}

/// Triage requirement rule for a specific injury category.
class InjuryRule {
  const InjuryRule({
    required this.id,
    required this.labelEn,
    required this.labelTa,
    required this.shortEn,
    required this.shortTa,
    required this.mustHave,
    required this.goodToHave,
    required this.preAlertNeedsEn,
    required this.preAlertNeedsTa,
  });

  final String id;
  final String labelEn;
  final String labelTa;
  final String shortEn;
  final String shortTa;
  final List<String> mustHave;
  final List<String> goodToHave;
  final String preAlertNeedsEn;
  final String preAlertNeedsTa;

  factory InjuryRule.fromJson(Map<String, dynamic> json) {
    return InjuryRule(
      id: json['id'] as String? ?? '',
      labelEn: json['label_en'] as String? ?? '',
      labelTa: json['label_ta'] as String? ?? '',
      shortEn: json['short_en'] as String? ?? '',
      shortTa: json['short_ta'] as String? ?? '',
      mustHave: List<String>.from(json['must_have'] as List<dynamic>? ?? []),
      goodToHave: List<String>.from(json['good_to_have'] as List<dynamic>? ?? []),
      preAlertNeedsEn: json['pre_alert_needs_en'] as String? ?? '',
      preAlertNeedsTa: json['pre_alert_needs_ta'] as String? ?? '',
    );
  }
}

/// Root rules configuration parsed from rules.json.
class TriageRuleset {
  const TriageRuleset({
    required this.scoringWeights,
    required this.injuries,
  });

  final ScoringWeights scoringWeights;
  final Map<String, InjuryRule> injuries;

  factory TriageRuleset.fromJson(Map<String, dynamic> json) {
    final rawInjuries = json['injuries'] as Map<String, dynamic>? ?? {};
    final parsed = <String, InjuryRule>{};
    for (final entry in rawInjuries.entries) {
      if (entry.value is Map<String, dynamic>) {
        parsed[entry.key] = InjuryRule.fromJson(
          entry.value as Map<String, dynamic>,
        );
      }
    }
    return TriageRuleset(
      scoringWeights: ScoringWeights.fromJson(
        json['scoring_weights'] as Map<String, dynamic>?,
      ),
      injuries: parsed,
    );
  }
}
