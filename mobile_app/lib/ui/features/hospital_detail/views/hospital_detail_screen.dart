import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/hospital_match.dart';
import '../../../core/i18n.dart';
import '../../../core/theme.dart';
import '../../triage/view_models/triage_view_model.dart';

const List<String> _allFacilityKeys = [
  'ct',
  'mri',
  'xray',
  'ecg',
  'blood_bank',
  'icu',
  'ot_24x7',
  'neurosurgery',
  'orthopedics',
  'cardiology',
  'cath_lab',
  'general_surgery',
  'burn_unit',
  'plastic_surgery',
  'pediatrics',
  'picu',
  'obstetrics',
  'nicu',
  'ambulance',
  'helipad',
  'female_doctor_available',
];

class HospitalDetailScreen extends StatefulWidget {
  const HospitalDetailScreen({
    super.key,
    required this.viewModel,
    required this.hospitalItem,
  });

  final EmergencyViewModel viewModel;
  final HospitalMatch hospitalItem;

  @override
  State<HospitalDetailScreen> createState() => _HospitalDetailScreenState();
}

class _HospitalDetailScreenState extends State<HospitalDetailScreen> {
  late TextEditingController _ageCtrl;
  late TextEditingController _etaCtrl;
  String _gender = 'M';
  late String _injuryId;
  late String _condition;

  @override
  void initState() {
    super.initState();
    _ageCtrl = TextEditingController(text: '28');
    _etaCtrl = TextEditingController(
      text: widget.hospitalItem.etaMinutes.toString(),
    );
    _injuryId = widget.viewModel.selectedInjuryId;
    _condition = widget.viewModel.isCritical ? 'critical' : 'stable';
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _etaCtrl.dispose();
    super.dispose();
  }

  String _buildPreAlertMessage(String lang) {
    final rule = widget.viewModel.ruleset?.injuries[_injuryId];
    final injuryText = rule == null
        ? 'Head Injury'
        : (lang == 'ta' ? rule.labelTa : rule.labelEn);
    final needsText = rule == null
        ? 'CT + neurosurgeon + ICU'
        : (lang == 'ta' ? rule.preAlertNeedsTa : rule.preAlertNeedsEn);
    final age = _ageCtrl.text.trim();
    final eta = _etaCtrl.text.trim().isEmpty ? '?' : _etaCtrl.text.trim();
    final agePart = age.isEmpty ? _gender : '$age$_gender';

    if (lang == 'ta') {
      final condTa = _condition == 'critical' ? 'ஆபத்தான நிலை' : 'சீரான நிலை';
      return '$injuryText, $agePart, $condTa, ETA $eta நிமிடம். தேவை: $needsText';
    }
    return '$injuryText, $agePart, $_condition, ETA $eta min. Needs $needsText';
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final lang = vm.lang;
    final h = widget.hospitalItem.hospital;
    final message = _buildPreAlertMessage(lang);
    final cleanPhone = h.phone.replaceAll(RegExp(r'[^0-9]'), '');

    return Scaffold(
      appBar: AppBar(
        backgroundColor:
            vm.darkMode ? EmergencyColors.redDeep : EmergencyColors.red,
        foregroundColor: Colors.white,
        title: Text(h.name, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
        children: [
          // Overview Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(h.address),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${widget.hospitalItem.etaMinutes} min',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: EmergencyColors.emerald,
                            ),
                          ),
                          Text(
                            '${widget.hospitalItem.distanceKm} km',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(label: Text('ICU: ${h.icuBedsFree}/${h.icuTotal}')),
                      Chip(label: Text('Ventilators: ${h.ventilatorsFree}')),
                      Chip(label: Text('OT: ${h.otCount}')),
                      Chip(label: Text('ER Load: ${h.erLoad}')),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.get('specialistOnCall', lang),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          h.specialistOnCall,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppStrings.get('demoIntegrationNote', lang)} • Verified: ${h.verifiedOn}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final url =
                                'https://www.google.com/maps/dir/?api=1&origin=${vm.origin.lat},${vm.origin.lng}'
                                '&destination=${h.lat},${h.lng}&travelmode=driving';
                            vm.launchExternalUrl(url);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: EmergencyColors.emerald,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.navigation),
                          label: Text(AppStrings.get('navigateBtn', lang)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => vm.launchExternalUrl('tel:${h.phone}'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: EmergencyColors.blue,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.call),
                          label: Text(AppStrings.get('callBtn', lang)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Pre-Alert Form
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: EmergencyColors.red, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.get('preAlertTitle', lang),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: EmergencyColors.red,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _ageCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppStrings.get('patientAge', lang),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _etaCtrl,
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: AppStrings.get('etaMinutesLabel', lang),
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.get('patientGender', lang),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'M', label: Text('M')),
                      ButtonSegment(value: 'F', label: Text('F')),
                      ButtonSegment(value: 'Other', label: Text('Other')),
                    ],
                    selected: {_gender},
                    onSelectionChanged: (s) =>
                        setState(() => _gender = s.first),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _injuryId,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('injuryType', lang),
                      border: const OutlineInputBorder(),
                    ),
                    items: (vm.ruleset?.injuries.values.toList() ?? [])
                        .map(
                          (r) => DropdownMenuItem(
                            value: r.id,
                            child: Text(lang == 'ta' ? r.labelTa : r.labelEn),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _injuryId = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.get('conditionLabel', lang),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'critical',
                        label: Text(AppStrings.get('conditionCritical', lang)),
                      ),
                      ButtonSegment(
                        value: 'stable',
                        label: Text(AppStrings.get('conditionStable', lang)),
                      ),
                    ],
                    selected: {_condition},
                    onSelectionChanged: (s) =>
                        setState(() => _condition = s.first),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppStrings.get('generatedMsgLabel', lang),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Text(
                      message,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      final url =
                          'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
                      vm.launchExternalUrl(url);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF16A34A),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.chat),
                    label: Text(AppStrings.get('sendWhatsapp', lang)),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final url =
                                'sms:${h.phone}?body=${Uri.encodeComponent(message)}';
                            vm.launchExternalUrl(url);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: EmergencyColors.blue,
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.sms),
                          label: Text(AppStrings.get('sendSms', lang)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: message));
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  AppStrings.get('copiedToast', lang),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy),
                          label: Text(AppStrings.get('copyMsg', lang)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Full Facility Checklist
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.get('facilitiesTitle', lang),
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allFacilityKeys.map((key) {
                      final hasIt = h.checkFacility(key);
                      final color = hasIt
                          ? EmergencyColors.emerald
                          : Colors.grey;
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: hasIt ? EmergencyColors.emerald : Colors.grey.shade400,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasIt ? Icons.check_circle : Icons.cancel_outlined,
                              color: color,
                              size: 16,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              getFacilityLabel(key, lang),
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                color: hasIt ? EmergencyColors.emerald : null,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
