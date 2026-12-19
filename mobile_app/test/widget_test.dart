import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:goldenhour_app/data/repositories/hospital_repository.dart';
import 'package:goldenhour_app/data/services/location_service.dart';
import 'package:goldenhour_app/data/services/osrm_service.dart';
import 'package:goldenhour_app/data/services/platform_bridge.dart';
import 'package:goldenhour_app/data/services/voice_service.dart';
import 'package:goldenhour_app/domain/models/hospital.dart';
import 'package:goldenhour_app/domain/models/hospital_match.dart';
import 'package:goldenhour_app/main.dart';
import 'package:goldenhour_app/ui/features/triage/view_models/triage_view_model.dart';

class _FakeOsrmService extends OsrmService {
  @override
  Future<OsrmTableResult> fetchTable({
    required OriginLocation origin,
    required List<Hospital> hospitals,
    Duration timeout = const Duration(seconds: 5),
  }) async {
    return const OsrmTableResult(metrics: {}, ok: false, isOffline: true);
  }

  @override
  Future<List<MapCoordinate>?> fetchRouteGeometry({
    required OriginLocation origin,
    required Hospital destination,
    Duration timeout = const Duration(seconds: 4),
  }) async {
    return null;
  }
}

class _FakeBridge extends PlatformBridge {
  @override
  Future<String?> getAppDataDir() async => null;

  @override
  Future<Map<String, double>?> getNativeLocation() async => null;

  @override
  Future<bool> launchExternalUrl(String url) async => true;
}

void main() {
  testWidgets(
    'Full demo flow: Head Injury + Unconscious -> Skipped Hospitals -> Pre-Alert',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final bridge = _FakeBridge();
      final vm = EmergencyViewModel(
        repository: HospitalRepository(bridge: bridge),
        osrmService: _FakeOsrmService(),
        locationService: LocationService(bridge: bridge),
        voiceService: VoiceService(bridge: bridge),
        platformBridge: bridge,
      );

      await tester.runAsync(() => vm.initialize());
      await tester.pumpWidget(GoldenHourApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Persistent emergency dial buttons are visible
      expect(find.text('Call 108'), findsOneWidget);
      expect(find.text('Call 112'), findsOneWidget);

      // Toggle Unconscious / Critical Patient
      await tester.tap(find.text('Unconscious / Critical Patient'));
      await tester.pump();
      expect(vm.isCritical, isTrue);

      // Tap Head Injury card to jump to Results
      final headCard = find.text('Head Injury');
      await tester.ensureVisible(headCard);
      await tester.pumpAndSettle();
      await tester.tap(headCard);
      await tester.pumpAndSettle();

      // Verify Skipped Nearer Hospitals section & scroll to Top 3 Equipped Hospitals
      expect(find.text('Skipped Nearer Hospitals'), findsOneWidget);
      final topHeading = find.text('Top 3 Equipped Hospitals');
      await tester.scrollUntilVisible(
        topHeading,
        300.0,
        scrollable: find.byType(Scrollable).first,
      );
      expect(topHeading, findsOneWidget);

      // Scroll to Pre-Alert button on top hospital card and open Detail + Pre-Alert
      final preAlertBtn = find.text('Pre-Alert').first;
      await tester.scrollUntilVisible(
        preAlertBtn,
        300.0,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(preAlertBtn);
      await tester.pumpAndSettle();
      await tester.tap(preAlertBtn);
      await tester.pumpAndSettle();

      expect(find.text('Send Nurse / Paramedic Pre-Alert'), findsOneWidget);
      expect(
        find.textContaining('Head Injury, 28M, critical, ETA'),
        findsOneWidget,
      );
      expect(find.text('Send via WhatsApp'), findsOneWidget);
      expect(find.text('Send via SMS'), findsOneWidget);
    },
  );

  testWidgets('Language toggle switches UI to Tamil', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final bridge = _FakeBridge();
    final vm = EmergencyViewModel(
      repository: HospitalRepository(bridge: bridge),
      osrmService: _FakeOsrmService(),
      locationService: LocationService(bridge: bridge),
      voiceService: VoiceService(bridge: bridge),
      platformBridge: bridge,
    );

    await tester.runAsync(() => vm.initialize());
    await tester.pumpWidget(GoldenHourApp(viewModel: vm));
    await tester.pumpAndSettle();

    await tester.tap(find.text('தமிழ்'));
    await tester.pump();

    expect(find.text('108 அழை'), findsOneWidget);
    expect(find.text('112 அழை'), findsOneWidget);
    expect(find.text('தலை காயம்'), findsOneWidget);
  });
}
