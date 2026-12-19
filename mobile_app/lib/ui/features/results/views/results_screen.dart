import 'package:material_ui/material_ui.dart';

import '../../../../data/services/osrm_service.dart';
import '../../../../domain/models/hospital_match.dart';
import '../../../core/i18n.dart';
import '../../../core/theme.dart';
import '../../hospital_detail/views/hospital_detail_screen.dart';
import '../../triage/view_models/triage_view_model.dart';
import 'hospital_map_widget.dart';

// Re-export convenience so imports stay clean
export '../../triage/view_models/triage_view_model.dart';

class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.viewModel});

  final EmergencyViewModel viewModel;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen> {
  bool _showAll = false;
  List<MapCoordinate>? _routePolyline;
  String? _lastTopHospitalId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _maybeLoadRoute();
  }

  @override
  void didUpdateWidget(covariant ResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    _maybeLoadRoute();
  }

  void _maybeLoadRoute() {
    final top = widget.viewModel.matchingResult.activeList.firstOrNull;
    if (top == null) return;
    if (_lastTopHospitalId == top.hospital.id && _routePolyline != null) return;
    _lastTopHospitalId = top.hospital.id;
    widget.viewModel.fetchRoutePolyline(top.hospital).then((coords) {
      if (mounted) {
        setState(() => _routePolyline = coords);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    final lang = vm.lang;
    final rule = vm.activeRule;
    final result = vm.matchingResult;
    final activeList = result.activeList;
    final displayed = _showAll ? activeList : activeList.take(3).toList();
    final injuryLabel =
        rule == null ? '' : (lang == 'ta' ? rule.labelTa : rule.labelEn);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      children: [
        // Top Triage Summary Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.origin.label.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        injuryLabel,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          color: EmergencyColors.red,
                        ),
                      ),
                    ),
                    if (vm.isCritical)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: EmergencyColors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          AppStrings.get('conditionCritical', lang),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => vm.toggleCritical(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(56, 48),
                          backgroundColor: vm.isCritical
                              ? EmergencyColors.red
                              : null,
                          foregroundColor: vm.isCritical ? Colors.white : null,
                        ),
                        child: Text(
                          vm.isCritical
                              ? AppStrings.get('conditionCritical', lang)
                              : AppStrings.get('unconsciousCritical', lang),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: () => vm.setTab(AppTab.triage),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(56, 48),
                      ),
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: Text(AppStrings.get('backToTriage', lang)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),

        // OSRM Fallback or Loading Notice
        if (vm.routingLoading)
          _StatusBanner(
            icon: Icons.schedule,
            text: lang == 'ta'
                ? 'சாலை பயண நேரம் கணக்கிடப்படுகிறது (OSRM)...'
                : 'Calculating real-time road ETAs via OSRM...',
          )
        else if (vm.osrmFallback)
          _StatusBanner(
            icon: Icons.warning_amber_rounded,
            text: AppStrings.get('osrmFallbackNotice', lang),
          ),

        if (result.isPartialFallback)
          _StatusBanner(
            icon: Icons.shield_outlined,
            text: AppStrings.get('partialMatchWarning', lang),
          ),

        // Skipped Nearer Hospitals Section
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: EmergencyColors.amber.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: EmergencyColors.amber, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.shield_outlined, color: EmergencyColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.get('skippedTitle', lang),
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 15.5,
                        color: EmergencyColors.amber,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (result.skippedNearer.isEmpty)
                Text(
                  AppStrings.get('skippedNone', lang),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                )
              else ...[
                Text(
                  AppStrings.get('skippedSubtitle', lang),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                ...result.skippedNearer.take(4).map((item) {
                  final missing = item.missingMustHave
                      .map((k) => getFacilityLabel(k, lang))
                      .join(', ');
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Theme.of(context).dividerColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item.hospital.name,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              '${item.distanceKm} km (${item.etaMinutes} min)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${AppStrings.get('missingLabel', lang)} $missing',
                          style: const TextStyle(
                            color: EmergencyColors.red,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),

        // Interactive Map
        HospitalMapWidget(
          lang: lang,
          origin: vm.origin,
          displayedMatches: displayed,
          skippedNearer: result.skippedNearer,
          isPartialFallback: result.isPartialFallback,
          isOffline: vm.isOffline,
          routePolyline: _routePolyline,
          onSelectHospital: (item) => _openDetail(context, item),
        ),
        const SizedBox(height: 14),

        Text(
          AppStrings.get(
            result.isPartialFallback ? 'partialMatchTitle' : 'topMatchesTitle',
            lang,
          ),
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),

        ...displayed.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return _HospitalResultCard(
            lang: lang,
            rank: idx + 1,
            item: item,
            isPartial: result.isPartialFallback,
            origin: vm.origin,
            onNavigate: () {
              final url =
                  'https://www.google.com/maps/dir/?api=1&origin=${vm.origin.lat},${vm.origin.lng}'
                  '&destination=${item.hospital.lat},${item.hospital.lng}&travelmode=driving';
              vm.launchExternalUrl(url);
            },
            onCall: () => vm.launchExternalUrl('tel:${item.hospital.phone}'),
            onPreAlert: () => _openDetail(context, item),
          );
        }),

        if (activeList.length > 3)
          OutlinedButton.icon(
            onPressed: () => setState(() => _showAll = !_showAll),
            icon: Icon(_showAll ? Icons.expand_less : Icons.expand_more),
            label: Text(
              _showAll
                  ? (lang == 'ta' ? 'முதல் 3 மட்டும்' : 'Show top 3 only')
                  : (lang == 'ta'
                      ? 'அனைத்து ${activeList.length} மருத்துவமனைகளையும் காட்டு'
                      : 'Show all ${activeList.length} matching hospitals'),
            ),
          ),
      ],
    );
  }

  void _openDetail(BuildContext context, HospitalMatch item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HospitalDetailScreen(
          viewModel: widget.viewModel,
          hospitalItem: item,
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: EmergencyColors.amber.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EmergencyColors.amber),
      ),
      child: Row(
        children: [
          Icon(icon, color: EmergencyColors.amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: EmergencyColors.amber,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HospitalResultCard extends StatelessWidget {
  const _HospitalResultCard({
    required this.lang,
    required this.rank,
    required this.item,
    required this.isPartial,
    required this.origin,
    required this.onNavigate,
    required this.onCall,
    required this.onPreAlert,
  });

  final String lang;
  final int rank;
  final HospitalMatch item;
  final bool isPartial;
  final OriginLocation origin;
  final VoidCallback onNavigate;
  final VoidCallback onCall;
  final VoidCallback onPreAlert;

  @override
  Widget build(BuildContext context) {
    final h = item.hospital;
    final accentColor =
        isPartial ? EmergencyColors.amber : EmergencyColors.emerald;
    final verifiedText = item.verifiedDays == 0
        ? AppStrings.get('verifiedToday', lang)
        : item.verifiedDays == 1
            ? AppStrings.get('verifiedOneDayAgo', lang)
            : (lang == 'ta'
                ? '${item.verifiedDays} நாட்களுக்கு முன் சரிபார்க்கப்பட்டது'
                : 'Verified ${item.verifiedDays} days ago');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isPartial
              ? EmergencyColors.amber
              : (rank == 1
                  ? EmergencyColors.emerald
                  : Theme.of(context).dividerColor),
          width: 2,
        ),
      ),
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '#$rank'
                          '${isPartial ? ' • ${AppStrings.get('partialMatchBadge', lang)}' : ''}'
                          ' • ${item.facilityMatchPercent}% match',
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        h.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        h.address,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.etaMinutes} min',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                      ),
                    ),
                    Text(
                      '${item.distanceKm} km',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                    Text(
                      AppStrings.get(
                        item.routingSource == RoutingSource.osrm
                            ? 'etaRoad'
                            : 'etaEstimate',
                        lang,
                      ),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _BadgeChip(label: h.type.toUpperCase()),
                if (h.traumaLevel > 0)
                  _BadgeChip(
                    label: 'Trauma L${h.traumaLevel}',
                    color: EmergencyColors.emerald,
                  ),
                _BadgeChip(
                  label:
                      '${h.icuBedsFree} ${AppStrings.get('icuBedsFree', lang)}',
                  color: EmergencyColors.emerald,
                ),
                _BadgeChip(label: verifiedText),
                _BadgeChip(
                  label: AppStrings.get('demoDataBadge', lang),
                  color: EmergencyColors.amber,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              AppStrings.get('demoIntegrationNote', lang),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ...item.matchedMustHave.map(
                  (k) => _FacilityTag(
                    label: getFacilityLabel(k, lang),
                    matched: true,
                  ),
                ),
                ...item.matchedGoodToHave.take(3).map(
                  (k) => _FacilityTag(
                    label: getFacilityLabel(k, lang),
                    matched: true,
                  ),
                ),
                ...item.missingMustHave.map(
                  (k) => _FacilityTag(
                    label:
                        '${AppStrings.get('missingLabel', lang)} ${getFacilityLabel(k, lang)}',
                    matched: false,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onNavigate,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EmergencyColors.emerald,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.navigation, size: 18),
                    label: Text(AppStrings.get('navigateBtn', lang)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onCall,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EmergencyColors.blue,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.call, size: 18),
                    label: Text(AppStrings.get('callBtn', lang)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onPreAlert,
                style: ElevatedButton.styleFrom(
                  backgroundColor: EmergencyColors.red,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.send, size: 18),
                label: Text(AppStrings.get('preAlertBtn', lang)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgeChip extends StatelessWidget {
  const _BadgeChip({required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FacilityTag extends StatelessWidget {
  const _FacilityTag({required this.label, required this.matched});

  final String label;
  final bool matched;

  @override
  Widget build(BuildContext context) {
    final color = matched ? EmergencyColors.emerald : EmergencyColors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            matched ? Icons.check_circle : Icons.warning_amber_rounded,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
