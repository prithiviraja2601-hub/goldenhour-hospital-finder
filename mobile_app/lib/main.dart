import 'package:material_ui/material_ui.dart';

import 'data/repositories/hospital_repository.dart';
import 'data/services/location_service.dart';
import 'data/services/osrm_service.dart';
import 'data/services/platform_bridge.dart';
import 'data/services/voice_service.dart';
import 'ui/core/i18n.dart';
import 'ui/core/theme.dart';
import 'ui/core/widgets/emergency_header.dart';
import 'ui/features/admin/views/admin_screen.dart';
import 'ui/features/results/views/results_screen.dart';
import 'ui/features/triage/views/triage_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final bridge = PlatformBridge();
  final viewModel = EmergencyViewModel(
    repository: HospitalRepository(bridge: bridge),
    osrmService: OsrmService(),
    locationService: LocationService(bridge: bridge),
    voiceService: VoiceService(bridge: bridge),
    platformBridge: bridge,
  )..initialize();

  runApp(GoldenHourApp(viewModel: viewModel));
}

class GoldenHourApp extends StatelessWidget {
  const GoldenHourApp({super.key, required this.viewModel});

  final EmergencyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'GoldenHour Hospital Finder',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: viewModel.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: _MainShell(viewModel: viewModel),
        );
      },
    );
  }
}

class _MainShell extends StatelessWidget {
  const _MainShell({required this.viewModel});

  final EmergencyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final lang = viewModel.lang;
    final tabIndex = viewModel.currentTab.index;

    return Scaffold(
      body: Column(
        children: [
          EmergencyHeader(
            lang: lang,
            darkMode: viewModel.darkMode,
            isOffline: viewModel.isOffline,
            onToggleLang: viewModel.toggleLang,
            onToggleDark: viewModel.toggleDarkMode,
            onCall108: () => viewModel.launchExternalUrl('tel:108'),
            onCall112: () => viewModel.launchExternalUrl('tel:112'),
          ),
          Expanded(
            child: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : switch (viewModel.currentTab) {
                    AppTab.triage => TriageScreen(viewModel: viewModel),
                    AppTab.results => ResultsScreen(viewModel: viewModel),
                    AppTab.admin => AdminScreen(viewModel: viewModel),
                  },
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Text(
              AppStrings.get('footerDisclaimer', lang),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (index) =>
            viewModel.setTab(AppTab.values[index]),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.medical_services_outlined),
            selectedIcon: const Icon(Icons.medical_services),
            label: AppStrings.get('triageTab', lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.location_on_outlined),
            selectedIcon: const Icon(Icons.location_on),
            label: AppStrings.get('resultsTab', lang),
          ),
          NavigationDestination(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            selectedIcon: const Icon(Icons.admin_panel_settings),
            label: AppStrings.get('adminTab', lang),
          ),
        ],
      ),
    );
  }
}
