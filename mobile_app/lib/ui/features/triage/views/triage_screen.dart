import 'package:material_ui/material_ui.dart';

import '../../../../data/services/location_service.dart';
import '../../../../domain/models/hospital_match.dart';
import '../../../core/i18n.dart';
import '../../../core/theme.dart';
import '../view_models/triage_view_model.dart';

const List<String> _injuryOrder = [
  'head',
  'spine',
  'severe_bleeding',
  'chest_abdomen',
  'fracture',
  'burns',
  'cardiac',
  'child',
  'pregnancy',
  'multiple_injuries',
];

const Map<String, IconData> _injuryIcons = {
  'head': Icons.psychology,
  'spine': Icons.accessibility_new,
  'severe_bleeding': Icons.bloodtype,
  'chest_abdomen': Icons.medical_services,
  'fracture': Icons.healing,
  'burns': Icons.local_fire_department,
  'cardiac': Icons.monitor_heart,
  'child': Icons.child_care,
  'pregnancy': Icons.pregnant_woman,
  'multiple_injuries': Icons.warning_amber_rounded,
};

class TriageScreen extends StatelessWidget {
  const TriageScreen({super.key, required this.viewModel});

  final EmergencyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final lang = viewModel.lang;
    final rules = viewModel.ruleset;
    if (rules == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final gpsLabel = switch (viewModel.gpsStatus) {
      GpsStatus.detecting => AppStrings.get('detectingGps', lang),
      GpsStatus.gps => AppStrings.get('gpsActive', lang),
      GpsStatus.demo => AppStrings.get('demoLocation', lang),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        // Location Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Icon(Icons.location_on, color: EmergencyColors.red, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gpsLabel.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        viewModel.origin.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: () => _openLocationSheet(context),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(56, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  child: Text(AppStrings.get('changeLocation', lang)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Voice Input Button
        SizedBox(
          height: 60,
          child: OutlinedButton.icon(
            onPressed: () => _handleVoiceTap(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: EmergencyColors.blue,
              side: const BorderSide(color: EmergencyColors.blue, width: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.mic, size: 24),
            label: Text(
              AppStrings.get('voicePrompt', lang),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ),
        ),
        if (viewModel.lastVoiceTranscript != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EmergencyColors.amber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: EmergencyColors.amber),
            ),
            child: Text(
              '"${viewModel.lastVoiceTranscript}"',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
        const SizedBox(height: 12),

        // Unconscious / Critical Toggle
        InkWell(
          onTap: () => viewModel.toggleCritical(),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: viewModel.isCritical
                  ? EmergencyColors.red
                  : Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: viewModel.isCritical
                    ? EmergencyColors.redDark
                    : Theme.of(context).dividerColor,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get('unconsciousCritical', lang),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: viewModel.isCritical ? Colors.white : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppStrings.get('unconsciousSub', lang),
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: viewModel.isCritical
                              ? Colors.white.withValues(alpha: 0.92)
                              : Theme.of(context).textTheme.bodySmall?.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: viewModel.isCritical,
                  onChanged: (v) => viewModel.toggleCritical(v),
                  activeThumbColor: Colors.white,
                  activeTrackColor: Colors.white.withValues(alpha: 0.4),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Injury Grid Header
        Text(
          AppStrings.get('selectInjury', lang),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.48,
          ),
          itemCount: _injuryOrder.length,
          itemBuilder: (context, index) {
            final injuryId = _injuryOrder[index];
            final rule = rules.injuries[injuryId];
            if (rule == null) return const SizedBox.shrink();
            final isSelected = viewModel.selectedInjuryId == injuryId;
            final label = lang == 'ta' ? rule.labelTa : rule.labelEn;
            final icon = _injuryIcons[injuryId] ?? Icons.medical_information;

            return InkWell(
              onTap: () => viewModel.selectInjuryAndShowResults(injuryId),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? EmergencyColors.red.withValues(alpha: 0.12)
                      : Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? EmergencyColors.red
                        : Theme.of(context).dividerColor,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? EmergencyColors.red
                            : EmergencyColors.red.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        icon,
                        color: isSelected ? Colors.white : EmergencyColors.red,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                        color: isSelected ? EmergencyColors.red : null,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        ElevatedButton.icon(
          onPressed: () =>
              viewModel.selectInjuryAndShowResults(viewModel.selectedInjuryId),
          style: ElevatedButton.styleFrom(
            backgroundColor: EmergencyColors.red,
            foregroundColor: Colors.white,
          ),
          icon: const Icon(Icons.search),
          label: Text(AppStrings.get('findHospitals', lang)),
        ),
      ],
    );
  }

  Future<void> _handleVoiceTap(BuildContext context) async {
    final transcript = await viewModel.runVoiceTriage();
    if (!context.mounted) return;
    if (transcript != null && transcript.isNotEmpty) return;

    // Fallback quick voice-command simulator when device speech service isn't available
    final controller = TextEditingController();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                viewModel.lang == 'ta'
                    ? 'குரல் / விரைவு உரை உள்ளீடு'
                    : 'Voice / Quick Triage Phrase',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: viewModel.lang == 'ta'
                      ? 'எ.கா: தலை காயம் மயக்கம்'
                      : 'e.g. "Head injury unconscious"',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.trim().isNotEmpty) {
                    viewModel.applyVoiceTranscript(controller.text.trim());
                  }
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: EmergencyColors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text(AppStrings.get('findHospitals', viewModel.lang)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openLocationSheet(BuildContext context) async {
    final latController =
        TextEditingController(text: viewModel.origin.lat.toString());
    final lngController =
        TextEditingController(text: viewModel.origin.lng.toString());
    final lang = viewModel.lang;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  AppStrings.get('changeLocation', lang),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(ctx);
                    viewModel.detectGps(forceExactGps: true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: EmergencyColors.blue,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.my_location),
                  label: Text(AppStrings.get('useMyGps', lang)),
                ),
                const SizedBox(height: 14),
                Text(
                  lang == 'ta'
                      ? 'சென்னை விபத்து முக்கிய இடங்கள் (மாதிரி):'
                      : 'Chennai Accident Hotspots (Demo):',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...chennaiHotspots.map(
                  (spot) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(ctx);
                        viewModel.setCustomOrigin(
                          OriginLocation(
                            id: spot.id,
                            label: lang == 'ta' ? spot.nameTa : spot.nameEn,
                            lat: spot.lat,
                            lng: spot.lng,
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                      ),
                      icon: const Icon(Icons.location_on, color: EmergencyColors.red),
                      label: Text(lang == 'ta' ? spot.nameTa : spot.nameEn),
                    ),
                  ),
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: latController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Lat',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                          signed: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Lng',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    final lat = double.tryParse(latController.text);
                    final lng = double.tryParse(lngController.text);
                    if (lat != null && lng != null) {
                      Navigator.pop(ctx);
                      viewModel.setCustomOrigin(
                        OriginLocation(
                          id: 'custom',
                          label:
                              'Custom (${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)})',
                          lat: lat,
                          lng: lng,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: EmergencyColors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: Text(lang == 'ta' ? 'இடத்தை அமை' : 'Set Custom Location'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
