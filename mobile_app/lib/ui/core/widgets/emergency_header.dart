import 'package:material_ui/material_ui.dart';

import '../i18n.dart';
import '../theme.dart';

class EmergencyHeader extends StatelessWidget {
  const EmergencyHeader({
    super.key,
    required this.lang,
    required this.darkMode,
    required this.isOffline,
    required this.onToggleLang,
    required this.onToggleDark,
    required this.onCall108,
    required this.onCall112,
  });

  final String lang;
  final bool darkMode;
  final bool isOffline;
  final VoidCallback onToggleLang;
  final VoidCallback onToggleDark;
  final VoidCallback onCall108;
  final VoidCallback onCall112;

  @override
  Widget build(BuildContext context) {
    final bgColor = darkMode ? EmergencyColors.redDeep : EmergencyColors.red;

    return Container(
      color: bgColor,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 12,
        right: 12,
        bottom: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.local_hospital, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.get('appName', lang)} ${AppStrings.get('appSubtitle', lang)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      AppStrings.get('tagline', lang),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              _HeaderPill(
                label: lang == 'en' ? 'தமிழ்' : 'EN',
                icon: Icons.translate,
                onTap: onToggleLang,
              ),
              const SizedBox(width: 6),
              _HeaderPill(
                label: AppStrings.get(darkMode ? 'dayMode' : 'nightMode', lang),
                icon: darkMode ? Icons.wb_sunny : Icons.nightlight_round,
                onTap: onToggleDark,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _EmergencyDialButton(
                  label: AppStrings.get('call108', lang),
                  isSecondary: false,
                  onTap: onCall108,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _EmergencyDialButton(
                  label: AppStrings.get('call112', lang),
                  isSecondary: true,
                  onTap: onCall112,
                ),
              ),
            ],
          ),
          if (isOffline) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: Color(0xFF111827), size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      AppStrings.get('offlineBanner', lang),
                      style: const TextStyle(
                        color: Color(0xFF111827),
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  const _HeaderPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 14),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmergencyDialButton extends StatelessWidget {
  const _EmergencyDialButton({
    required this.label,
    required this.isSecondary,
    required this.onTap,
  });

  final String label;
  final bool isSecondary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ElevatedButton.icon(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: isSecondary ? const Color(0xFFFEE2E2) : Colors.white,
          foregroundColor: EmergencyColors.redDark,
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: const Icon(Icons.phone_in_talk, size: 20),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
      ),
    );
  }
}
