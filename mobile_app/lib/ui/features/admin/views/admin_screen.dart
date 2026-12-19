import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/hospital.dart';
import '../../../core/i18n.dart';
import '../../../core/theme.dart';
import '../../triage/view_models/triage_view_model.dart';

const String _demoAdminPin = '1080';

const List<String> _toggleableServices = [
  'open_24x7',
  'ct',
  'mri',
  'xray',
  'ecg',
  'blood_bank',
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

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.viewModel});

  final EmergencyViewModel viewModel;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  bool _unlocked = false;
  final TextEditingController _pinCtrl = TextEditingController();
  String _pinError = '';

  String? _selectedId;
  Hospital? _draft;
  late TextEditingController _icuCtrl;
  late TextEditingController _ventCtrl;
  late TextEditingController _specCtrl;
  late TextEditingController _verifiedCtrl;

  @override
  void initState() {
    super.initState();
    _icuCtrl = TextEditingController();
    _ventCtrl = TextEditingController();
    _specCtrl = TextEditingController();
    _verifiedCtrl = TextEditingController();
    _syncHospital(widget.viewModel.hospitals.firstOrNull?.id);
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    _icuCtrl.dispose();
    _ventCtrl.dispose();
    _specCtrl.dispose();
    _verifiedCtrl.dispose();
    super.dispose();
  }

  void _syncHospital(String? id) {
    final hospitals = widget.viewModel.hospitals;
    if (hospitals.isEmpty) return;
    final found = hospitals.firstWhere(
      (h) => h.id == id,
      orElse: () => hospitals.first,
    );
    _selectedId = found.id;
    _draft = found;
    _icuCtrl.text = found.icuBedsFree.toString();
    _ventCtrl.text = found.ventilatorsFree.toString();
    _specCtrl.text = found.specialistOnCall;
    _verifiedCtrl.text = found.verifiedOn;
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final lang = vm.lang;

    if (!_unlocked) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.lock, color: EmergencyColors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          AppStrings.get('adminLoginTitle', lang),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(AppStrings.get('adminLoginSub', lang)),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _pinCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.get('adminPinLabel', lang),
                      helperText: AppStrings.get('adminPinHint', lang),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  if (_pinError.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      _pinError,
                      style: const TextStyle(
                        color: EmergencyColors.red,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (_pinCtrl.text.trim() == _demoAdminPin) {
                        setState(() {
                          _unlocked = true;
                          _pinError = '';
                          _syncHospital(_selectedId);
                        });
                      } else {
                        setState(() {
                          _pinError = AppStrings.get('adminWrongPin', lang);
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EmergencyColors.red,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.lock_open),
                    label: Text(AppStrings.get('adminUnlock', lang)),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final draft = _draft;
    if (draft == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.get('adminLoginTitle', lang),
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        AppStrings.get('demoIntegrationNote', lang),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await vm.resetDemoHospitals();
                    if (!context.mounted) return;
                    setState(() => _syncHospital(_selectedId));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppStrings.get('adminResetConfirm', lang),
                        ),
                      ),
                    );
                  },
                  child: Text(AppStrings.get('adminResetBtn', lang)),
                ),
                IconButton(
                  onPressed: () => setState(() => _unlocked = false),
                  icon: const Icon(Icons.lock),
                  tooltip: AppStrings.get('adminLogout', lang),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _selectedId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: AppStrings.get('adminSelectHospital', lang),
                    border: const OutlineInputBorder(),
                  ),
                  items: vm.hospitals
                      .map(
                        (h) => DropdownMenuItem(
                          value: h.id,
                          child: Text(
                            '${h.name} (${h.type})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _syncHospital(v)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _icuCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppStrings.get('icuBedsFree', lang),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _ventCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: AppStrings.get('ventilatorsFree', lang),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        initialValue: draft.traumaLevel,
                        decoration: const InputDecoration(
                          labelText: 'Trauma Level',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text('0 (None)')),
                          DropdownMenuItem(value: 1, child: Text('Level 1')),
                          DropdownMenuItem(value: 2, child: Text('Level 2')),
                          DropdownMenuItem(value: 3, child: Text('Level 3')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _draft = draft.copyWith(traumaLevel: v));
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: draft.erLoad,
                        decoration: InputDecoration(
                          labelText: AppStrings.get('erLoadLabel', lang),
                          border: const OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'low', child: Text('Low')),
                          DropdownMenuItem(value: 'medium', child: Text('Medium')),
                          DropdownMenuItem(value: 'high', child: Text('High')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setState(() => _draft = draft.copyWith(erLoad: v));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _specCtrl,
                  decoration: InputDecoration(
                    labelText: AppStrings.get('specialistOnCall', lang),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _verifiedCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Verified Date (YYYY-MM-DD)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () {
                        final today =
                            DateTime.now().toIso8601String().substring(0, 10);
                        setState(() {
                          _verifiedCtrl.text = today;
                          _draft = draft.copyWith(
                            verifiedOn: today,
                            verified: true,
                          );
                        });
                      },
                      child: Text(AppStrings.get('adminMarkVerified', lang)),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _toggleableServices.map((key) {
                    final isOn = draft.checkFacility(key);
                    return FilterChip(
                      selected: isOn,
                      label: Text(getFacilityLabel(key, lang)),
                      onSelected: (val) {
                        setState(() {
                          _draft = draft.withToggle(key, val);
                        });
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () async {
                    final updated = draft.copyWith(
                      icuBedsFree: int.tryParse(_icuCtrl.text) ?? draft.icuBedsFree,
                      ventilatorsFree:
                          int.tryParse(_ventCtrl.text) ?? draft.ventilatorsFree,
                      specialistOnCall: _specCtrl.text.trim(),
                      verifiedOn: _verifiedCtrl.text.trim(),
                      updatedAt: DateTime.now().toIso8601String(),
                    );
                    await vm.updateHospital(updated);
                    if (!context.mounted) return;
                    setState(() => _draft = updated);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppStrings.get('adminSavedMsg', lang)),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: EmergencyColors.emerald,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.save),
                  label: Text(AppStrings.get('adminSaveBtn', lang)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
