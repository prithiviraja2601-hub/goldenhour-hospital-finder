import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;

import '../../domain/models/hospital.dart';
import '../../domain/models/triage_rule.dart';
import '../services/platform_bridge.dart';

/// Single source of truth for hospital data, rules, and local offline cache.
class HospitalRepository {
  HospitalRepository({PlatformBridge? bridge})
      : _bridge = bridge ?? PlatformBridge();

  final PlatformBridge _bridge;
  List<Hospital>? _memoryCache;

  Future<TriageRuleset> loadRules() async {
    final raw = await rootBundle.loadString('assets/data/rules.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return TriageRuleset.fromJson(decoded);
  }

  Future<File?> _getCacheFile() async {
    final dir = await _bridge.getAppDataDir();
    if (dir == null || dir.isEmpty) return null;
    return File('$dir${Platform.pathSeparator}goldenhour_hospitals_v1.json');
  }

  Future<List<Hospital>> loadHospitals() async {
    if (_memoryCache != null) return _memoryCache!;

    try {
      final file = await _getCacheFile();
      if (file != null && await file.exists()) {
        final raw = await file.readAsString();
        final list = jsonDecode(raw) as List<dynamic>;
        _memoryCache = list
            .whereType<Map<String, dynamic>>()
            .map(Hospital.fromJson)
            .toList();
        return _memoryCache!;
      }
    } catch (_) {
      // Fallback to bundled asset if local file read fails
    }

    return resetHospitals();
  }

  Future<void> saveHospitals(List<Hospital> hospitals) async {
    _memoryCache = hospitals;
    try {
      final file = await _getCacheFile();
      if (file != null) {
        final encoded = jsonEncode(hospitals.map((h) => h.toJson()).toList());
        await file.writeAsString(encoded);
      }
    } catch (_) {
      // Memory cache still holds the latest state when filesystem is unavailable
    }
  }

  Future<List<Hospital>> resetHospitals() async {
    final raw = await rootBundle.loadString('assets/data/hospitals.json');
    final list = jsonDecode(raw) as List<dynamic>;
    final hospitals = list
        .whereType<Map<String, dynamic>>()
        .map(Hospital.fromJson)
        .toList();
    await saveHospitals(hospitals);
    return hospitals;
  }
}
