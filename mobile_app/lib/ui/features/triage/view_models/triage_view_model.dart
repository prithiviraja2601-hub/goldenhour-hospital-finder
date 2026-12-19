import 'package:flutter/foundation.dart';

import 'package:goldenhour_app/data/repositories/hospital_repository.dart';
import 'package:goldenhour_app/data/services/location_service.dart';
import 'package:goldenhour_app/data/services/osrm_service.dart';
import 'package:goldenhour_app/data/services/platform_bridge.dart';
import 'package:goldenhour_app/data/services/voice_service.dart';
import 'package:goldenhour_app/domain/models/hospital.dart';
import 'package:goldenhour_app/domain/models/hospital_match.dart';
import 'package:goldenhour_app/domain/models/triage_rule.dart';
import 'package:goldenhour_app/domain/use_cases/hospital_matcher.dart';

enum AppTab { triage, results, admin }

/// Central ViewModel managing triage state, OSRM routing, offline cache, and admin updates.
class EmergencyViewModel extends ChangeNotifier {
  EmergencyViewModel({
    required this.repository,
    required this.osrmService,
    required this.locationService,
    required this.voiceService,
    required this.platformBridge,
  });

  final HospitalRepository repository;
  final OsrmService osrmService;
  final LocationService locationService;
  final VoiceService voiceService;
  final PlatformBridge platformBridge;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String _lang = 'en';
  String get lang => _lang;

  bool _darkMode = false;
  bool get darkMode => _darkMode;

  bool _isOffline = false;
  bool get isOffline => _isOffline;

  AppTab _currentTab = AppTab.triage;
  AppTab get currentTab => _currentTab;

  TriageRuleset? _ruleset;
  TriageRuleset? get ruleset => _ruleset;

  List<Hospital> _hospitals = [];
  List<Hospital> get hospitals => _hospitals;

  OriginLocation _origin = LocationService.defaultChennaiOrigin;
  OriginLocation get origin => _origin;

  GpsStatus _gpsStatus = GpsStatus.detecting;
  GpsStatus get gpsStatus => _gpsStatus;

  String _selectedInjuryId = 'head';
  String get selectedInjuryId => _selectedInjuryId;

  bool _isCritical = false;
  bool get isCritical => _isCritical;

  Map<String, RouteMetric> _routeMetricsMap = {};
  bool _osrmFallback = false;
  bool get osrmFallback => _osrmFallback;

  bool _routingLoading = false;
  bool get routingLoading => _routingLoading;

  String? _lastVoiceTranscript;
  String? get lastVoiceTranscript => _lastVoiceTranscript;

  InjuryRule? get activeRule => _ruleset?.injuries[_selectedInjuryId];

  MatchingResult get matchingResult => matchAndRankHospitals(
        hospitals: _hospitals,
        rule: activeRule,
        origin: _origin,
        routeMetricsMap: _routeMetricsMap,
        isCritical: _isCritical,
        weights: _ruleset?.scoringWeights ?? const ScoringWeights(),
      );

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    _ruleset = await repository.loadRules();
    _hospitals = await repository.loadHospitals();
    _isLoading = false;
    notifyListeners();

    await detectGps(forceExactGps: false);
    await refreshOsrmRouting();
  }

  void setTab(AppTab tab) {
    _currentTab = tab;
    notifyListeners();
  }

  void toggleLang() {
    _lang = _lang == 'en' ? 'ta' : 'en';
    notifyListeners();
  }

  void toggleDarkMode() {
    _darkMode = !_darkMode;
    notifyListeners();
  }

  void toggleCritical([bool? value]) {
    _isCritical = value ?? !_isCritical;
    notifyListeners();
  }

  Future<void> detectGps({required bool forceExactGps}) async {
    _gpsStatus = GpsStatus.detecting;
    notifyListeners();

    final res = await locationService.detectCurrentLocation(
      forceExactGps: forceExactGps,
    );
    _origin = res.location;
    _gpsStatus = res.status;
    notifyListeners();

    await refreshOsrmRouting();
  }

  Future<void> setCustomOrigin(OriginLocation location) async {
    _origin = location;
    _gpsStatus = GpsStatus.demo;
    notifyListeners();
    await refreshOsrmRouting();
  }

  Future<void> refreshOsrmRouting() async {
    if (_hospitals.isEmpty) return;
    _routingLoading = true;
    notifyListeners();

    final res = await osrmService.fetchTable(
      origin: _origin,
      hospitals: _hospitals,
    );
    _routeMetricsMap = res.metrics;
    _osrmFallback = !res.ok;
    _isOffline = res.isOffline;
    _routingLoading = false;
    notifyListeners();
  }

  Future<List<MapCoordinate>?> fetchRoutePolyline(Hospital destination) {
    if (_isOffline) return Future.value(null);
    return osrmService.fetchRouteGeometry(
      origin: _origin,
      destination: destination,
    );
  }

  void selectInjuryAndShowResults(String injuryId, {bool? critical}) {
    _selectedInjuryId = injuryId;
    if (critical != null) _isCritical = critical;
    _currentTab = AppTab.results;
    notifyListeners();
  }

  Future<String?> runVoiceTriage() async {
    final transcript = await voiceService.captureInjuryTranscript(lang: _lang);
    if (transcript == null || transcript.trim().isEmpty) return null;
    applyVoiceTranscript(transcript);
    return transcript;
  }

  void applyVoiceTranscript(String transcript) {
    _lastVoiceTranscript = transcript;
    final parsed = parseVoiceTranscript(transcript);
    if (parsed.isCritical) _isCritical = true;
    if (parsed.injuryId != null) {
      _selectedInjuryId = parsed.injuryId!;
      _currentTab = AppTab.results;
    }
    notifyListeners();
  }

  Future<void> updateHospital(Hospital updated) async {
    _hospitals = _hospitals
        .map((h) => h.id == updated.id ? updated : h)
        .toList();
    await repository.saveHospitals(_hospitals);
    notifyListeners();
  }

  Future<void> resetDemoHospitals() async {
    _hospitals = await repository.resetHospitals();
    notifyListeners();
  }

  Future<bool> launchExternalUrl(String url) {
    return platformBridge.launchExternalUrl(url);
  }
}
