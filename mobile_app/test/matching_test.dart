import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:goldenhour_app/domain/models/hospital.dart';
import 'package:goldenhour_app/domain/models/hospital_match.dart';
import 'package:goldenhour_app/domain/models/triage_rule.dart';
import 'package:goldenhour_app/domain/use_cases/hospital_matcher.dart';

void main() {
  final rawHospitals =
      jsonDecode(File('assets/data/hospitals.json').readAsStringSync())
          as List<dynamic>;
  final hospitals = rawHospitals
      .whereType<Map<String, dynamic>>()
      .map(Hospital.fromJson)
      .toList();

  final rawRules = jsonDecode(File('assets/data/rules.json').readAsStringSync())
      as Map<String, dynamic>;
  final ruleset = TriageRuleset.fromJson(rawRules);

  test('loads 40 Chennai hospitals and all 10 injury rules', () {
    expect(hospitals.length, 40);
    expect(ruleset.injuries.length, 10);
    final types = hospitals.map((h) => h.type).toSet();
    expect(types, containsAll(['government', 'private', 'trust']));
  });

  test('Head injury + Unconscious at Guindy skips closer unequipped clinics', () {
    const guindy = OriginLocation(
      id: 'guindy',
      label: 'Guindy',
      lat: 13.0067,
      lng: 80.2086,
    );

    final result = matchAndRankHospitals(
      hospitals: hospitals,
      rule: ruleset.injuries['head'],
      origin: guindy,
      isCritical: true,
      now: DateTime.parse('2026-12-19T12:00:00+05:30'),
    );

    expect(result.isPartialFallback, isFalse);
    expect(result.fullMatches.length, greaterThanOrEqualTo(3));
    expect(
      result.skippedNearer.any((s) => s.hospital.id == 'chn-08'),
      isTrue,
    );

    final top = result.fullMatches.first.hospital;
    expect(top.ct, isTrue);
    expect(top.neurosurgery, isTrue);
    expect(top.icuTotal, greaterThan(0));
    expect(top.otCount > 0 && top.open24x7, isTrue);
  });

  test('All 10 injury rules yield equipped hospitals in Chennai', () {
    const origin = OriginLocation(
      id: 'anna_salai',
      label: 'Anna Salai',
      lat: 13.0585,
      lng: 80.2565,
    );

    for (final rule in ruleset.injuries.values) {
      final res = matchAndRankHospitals(
        hospitals: hospitals,
        rule: rule,
        origin: origin,
        now: DateTime.parse('2026-12-19T12:00:00+05:30'),
      );
      expect(res.isPartialFallback, isFalse);
      expect(res.fullMatches, isNotEmpty);
    }
  });

  test('Partial match fallback engages when no hospital has all must-have items', () {
    final noBurnUnits =
        hospitals.map((h) => h.copyWith(burnUnit: false)).toList();

    final res = matchAndRankHospitals(
      hospitals: noBurnUnits,
      rule: ruleset.injuries['burns'],
      origin: const OriginLocation(
        id: 'guindy',
        label: 'Guindy',
        lat: 13.0067,
        lng: 80.2086,
      ),
      now: DateTime.parse('2026-12-19T12:00:00+05:30'),
    );

    expect(res.isPartialFallback, isTrue);
    expect(res.fullMatches, isEmpty);
    expect(res.partialMatches, isNotEmpty);
    expect(res.partialMatches.first.missingMustHave, contains('burn_unit'));
  });

  test('Voice transcript parser extracts English and Tamil injuries', () {
    final enRes = parseVoiceTranscript('Head injury patient is unconscious');
    expect(enRes.injuryId, 'head');
    expect(enRes.isCritical, isTrue);

    final taRes = parseVoiceTranscript('தலை காயம் மயக்கம்');
    expect(taRes.injuryId, 'head');
    expect(taRes.isCritical, isTrue);
  });
}
