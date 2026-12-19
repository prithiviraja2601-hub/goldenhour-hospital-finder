import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../data/services/osrm_service.dart';
import '../../../../domain/models/hospital_match.dart';
import '../../../core/i18n.dart';
import '../../../core/theme.dart';

/// Pure-Flutter OpenStreetMap tile + interactive pin & route map with offline grid fallback.
class HospitalMapWidget extends StatefulWidget {
  const HospitalMapWidget({
    super.key,
    required this.lang,
    required this.origin,
    required this.displayedMatches,
    required this.skippedNearer,
    required this.isPartialFallback,
    required this.isOffline,
    required this.routePolyline,
    required this.onSelectHospital,
  });

  final String lang;
  final OriginLocation origin;
  final List<HospitalMatch> displayedMatches;
  final List<HospitalMatch> skippedNearer;
  final bool isPartialFallback;
  final bool isOffline;
  final List<MapCoordinate>? routePolyline;
  final void Function(HospitalMatch item) onSelectHospital;

  @override
  State<HospitalMapWidget> createState() => _HospitalMapWidgetState();
}

class _HospitalMapWidgetState extends State<HospitalMapWidget> {
  double _zoom = 12.2;
  HospitalMatch? _selectedSkipped;

  @override
  Widget build(BuildContext context) {
    final centerLat = widget.origin.lat;
    final centerLng = widget.origin.lng;
    final tileZoom = _zoom.round().clamp(11, 14);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 270,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Theme.of(context).dividerColor, width: 2),
            color: const Color(0xFFE2E8F0),
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;

              Offset project(double lat, double lng) {
                final worldSize = 256.0 * math.pow(2, _zoom);
                final cPx = _latLngToWorldPixel(centerLat, centerLng, worldSize);
                final pPx = _latLngToWorldPixel(lat, lng, worldSize);
                return Offset(
                  width / 2 + (pPx.dx - cPx.dx),
                  height / 2 + (pPx.dy - cPx.dy),
                );
              }

              final topMatch = widget.displayedMatches.firstOrNull;
              final routeOffsets = widget.routePolyline != null &&
                      widget.routePolyline!.length > 1
                  ? widget.routePolyline!
                      .map((c) => project(c.lat, c.lng))
                      .toList()
                  : (topMatch != null
                      ? [
                          project(widget.origin.lat, widget.origin.lng),
                          project(topMatch.hospital.lat, topMatch.hospital.lng),
                        ]
                      : <Offset>[]);

              final centerTile = _latLngToTile(centerLat, centerLng, tileZoom);

              return Stack(
                children: [
                  // OSM slippy tiles background (or clean offline grid)
                  if (!widget.isOffline)
                    Positioned.fill(
                      child: _OsmTileBackground(
                        centerLat: centerLat,
                        centerLng: centerLng,
                        zoom: tileZoom,
                        centerTileX: centerTile.x,
                        centerTileY: centerTile.y,
                        project: project,
                      ),
                    )
                  else
                    Positioned.fill(
                      child: CustomPaint(painter: _OfflineGridPainter()),
                    ),

                  // Route line overlay
                  if (routeOffsets.length >= 2)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _RoutePainter(
                          points: routeOffsets,
                          color: widget.isPartialFallback
                              ? EmergencyColors.amber
                              : EmergencyColors.emerald,
                          dashed: widget.routePolyline == null,
                        ),
                      ),
                    ),

                  // Skipped nearer hospital markers
                  ...widget.skippedNearer.map((item) {
                    final pos = project(item.hospital.lat, item.hospital.lng);
                    if (pos.dx < -20 ||
                        pos.dx > width + 20 ||
                        pos.dy < -20 ||
                        pos.dy > height + 20) {
                      return const SizedBox.shrink();
                    }
                    return Positioned(
                      left: pos.dx - 13,
                      top: pos.dy - 13,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedSkipped = item),
                        child: const _MapPin(
                          label: '✕',
                          bgColor: Color(0xFF64748B),
                          borderColor: Color(0xFFFCA5A5),
                          size: 26,
                        ),
                      ),
                    );
                  }),

                  // Matched hospital markers
                  ...widget.displayedMatches.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final item = entry.value;
                    final pos = project(item.hospital.lat, item.hospital.lng);
                    if (pos.dx < -20 ||
                        pos.dx > width + 20 ||
                        pos.dy < -20 ||
                        pos.dy > height + 20) {
                      return const SizedBox.shrink();
                    }
                    return Positioned(
                      left: pos.dx - 16,
                      top: pos.dy - 16,
                      child: GestureDetector(
                        onTap: () => widget.onSelectHospital(item),
                        child: _MapPin(
                          label: '${idx + 1}',
                          bgColor: widget.isPartialFallback
                              ? EmergencyColors.amber
                              : EmergencyColors.emerald,
                          borderColor: Colors.white,
                          size: 32,
                        ),
                      ),
                    );
                  }),

                  // Patient crash location marker
                  Builder(
                    builder: (_) {
                      final pos = project(centerLat, centerLng);
                      return Positioned(
                        left: pos.dx - 17,
                        top: pos.dy - 17,
                        child: const _MapPin(
                          label: '+',
                          bgColor: EmergencyColors.red,
                          borderColor: Color(0xFFFEF08A),
                          size: 34,
                        ),
                      );
                    },
                  ),

                  // Zoom controls
                  Positioned(
                    right: 10,
                    top: 10,
                    child: Column(
                      children: [
                        _ZoomButton(
                          icon: Icons.add,
                          onTap: () => setState(
                            () => _zoom = (_zoom + 0.8).clamp(10.5, 15.0),
                          ),
                        ),
                        const SizedBox(height: 6),
                        _ZoomButton(
                          icon: Icons.remove,
                          onTap: () => setState(
                            () => _zoom = (_zoom - 0.8).clamp(10.5, 15.0),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Attribution
                  Positioned(
                    left: 8,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '© OpenStreetMap',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (_selectedSkipped != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: EmergencyColors.amber.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: EmergencyColors.amber),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedSkipped!.hospital.name}: '
                    '${AppStrings.get('missingLabel', widget.lang)} '
                    '${_selectedSkipped!.missingMustHave.map((k) => getFacilityLabel(k, widget.lang)).join(', ')}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _selectedSkipped = null),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

Offset _latLngToWorldPixel(double lat, double lng, double worldSize) {
  final x = (lng + 180.0) / 360.0 * worldSize;
  final sinLat = math.sin(lat * math.pi / 180.0);
  final y = (0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi)) *
      worldSize;
  return Offset(x, y);
}

({int x, int y}) _latLngToTile(double lat, double lng, int zoom) {
  final n = math.pow(2, zoom).toDouble();
  final x = ((lng + 180.0) / 360.0 * n).floor();
  final latRad = lat * math.pi / 180.0;
  final y = ((1.0 - math.log(math.tan(latRad) + 1 / math.cos(latRad)) / math.pi) /
          2.0 *
          n)
      .floor();
  return (x: x, y: y);
}

({double lat, double lng}) _tileToLatLng(int x, int y, int zoom) {
  final n = math.pow(2, zoom).toDouble();
  final lng = x / n * 360.0 - 180.0;
  final nLat = math.pi - 2.0 * math.pi * y / n;
  final lat = 180.0 / math.pi * math.atan(0.5 * (math.exp(nLat) - math.exp(-nLat)));
  return (lat: lat, lng: lng);
}

class _OsmTileBackground extends StatelessWidget {
  const _OsmTileBackground({
    required this.centerLat,
    required this.centerLng,
    required this.zoom,
    required this.centerTileX,
    required this.centerTileY,
    required this.project,
  });

  final double centerLat;
  final double centerLng;
  final int zoom;
  final int centerTileX;
  final int centerTileY;
  final Offset Function(double lat, double lng) project;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[];
    for (var dx = -2; dx <= 2; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        final tx = centerTileX + dx;
        final ty = centerTileY + dy;
        final topLeft = _tileToLatLng(tx, ty, zoom);
        final bottomRight = _tileToLatLng(tx + 1, ty + 1, zoom);
        final tl = project(topLeft.lat, topLeft.lng);
        final br = project(bottomRight.lat, bottomRight.lng);

        tiles.add(
          Positioned(
            left: tl.dx,
            top: tl.dy,
            width: (br.dx - tl.dx).abs() + 1,
            height: (br.dy - tl.dy).abs() + 1,
            child: Image.network(
              'https://tile.openstreetmap.org/$zoom/$tx/$ty.png',
              fit: BoxFit.cover,
              headers: const {'User-Agent': 'GoldenHourHospitalFinder/1.0'},
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: Color(0xFFE2E8F0)),
            ),
          ),
        );
      }
    }
    return Stack(children: tiles);
  }
}

class _OfflineGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 28) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RoutePainter extends CustomPainter {
  const _RoutePainter({
    required this.points,
    required this.color,
    required this.dashed,
  });

  final List<Offset> points;
  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    if (!dashed) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    } else {
      for (var i = 0; i < points.length - 1; i++) {
        final p1 = points[i];
        final p2 = points[i + 1];
        final dist = (p2 - p1).distance;
        const dashLen = 10.0;
        const gapLen = 8.0;
        double d = 0;
        while (d < dist) {
          final start = Offset.lerp(p1, p2, d / dist)!;
          final end = Offset.lerp(p1, p2, math.min(1.0, (d + dashLen) / dist))!;
          canvas.drawLine(start, end, paint);
          d += dashLen + gapLen;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}

class _MapPin extends StatelessWidget {
  const _MapPin({
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.size,
  });

  final String label;
  final Color bgColor;
  final Color borderColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: size * 0.42,
        ),
      ),
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, color: Colors.black87, size: 20),
        ),
      ),
    );
  }
}
