import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../../models/household.dart';
import '../../models/neighborhood.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/locale_provider.dart';
import '../../widgets/readyblock_theme.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final MapController _mapController = MapController();
  bool _hasFittedBounds = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fitToBoundary(List<LatLng> boundaryPoints) {
    if (_hasFittedBounds || boundaryPoints.length < 3) return;
    _hasFittedBounds = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(boundaryPoints),
          padding: const EdgeInsets.all(32),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final neighborhood = context.watch<NeighborhoodProvider>().current;
    final households =
        context.watch<HouseholdProvider>().neighborhoodHouseholds;
    final currentHousehold = context.watch<HouseholdProvider>().current;
    final locale = context.watch<LocaleProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Compute center from boundary if centroid is unavailable
    LatLng center;
    if (neighborhood?.centroidLat != null && neighborhood?.centroidLng != null) {
      center = LatLng(neighborhood!.centroidLat!, neighborhood.centroidLng!);
    } else {
      center = const LatLng(35.5951, -82.5515);
    }

    // Build boundary polygon points
    final boundaryPoints = neighborhood?.boundary
            .map((b) => LatLng(b['lat']!, b['lng']!))
            .toList() ??
        [];

    // Collect rally points
    final rallyPoints = <({String name, String? description, double lat, double lng, List supplies})>[];
    if (neighborhood?.primaryRallyPoint != null) {
      final rp = neighborhood!.primaryRallyPoint!;
      rallyPoints.add((
        name: rp.name,
        description: rp.description,
        lat: rp.lat,
        lng: rp.lng,
        supplies: rp.supplies,
      ));
    }
    if (neighborhood?.backupRallyPoint != null) {
      final rp = neighborhood!.backupRallyPoint!;
      rallyPoints.add((
        name: rp.name,
        description: rp.description,
        lat: rp.lat,
        lng: rp.lng,
        supplies: rp.supplies,
      ));
    }

    // Fit map to boundary once data loads
    if (boundaryPoints.length >= 3) {
      _fitToBoundary(boundaryPoints);
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // -- Map Header --
            _MapHeader(
              name: neighborhood?.name ?? 'Map',
              isDark: isDark,
            ),
            // -- Map --
            Expanded(
              flex: 5,
              child: _MapView(
                mapController: _mapController,
                center: center,
                boundaryPoints: boundaryPoints,
                rallyPoints: rallyPoints,
                households: households,
                currentHousehold: currentHousehold,
                isDark: isDark,
              ),
            ),
            // -- Bottom panel --
            Expanded(
              flex: 4,
              child: _BottomPanel(
                tabController: _tabController,
                neighborhood: neighborhood,
                households: households,
                rallyPoints: rallyPoints,
                isDark: isDark,
                locale: locale,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MAP HEADER
// ---------------------------------------------------------------------------
class _MapHeader extends StatelessWidget {
  final String name;
  final bool isDark;

  const _MapHeader({required this.name, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isDark
            ? ReadyBlockColors.stormSurface
            : ReadyBlockColors.blockTeal,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Text(
            name,
            style: GoogleFonts.dmSerifDisplay(
              fontSize: 20,
              color: Colors.white,
            ),
          ),
          const Spacer(),
          Icon(
            Icons.location_on_rounded,
            color: Colors.white.withValues(alpha: 0.7),
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MAP VIEW
// ---------------------------------------------------------------------------
class _MapView extends StatelessWidget {
  final MapController mapController;
  final LatLng center;
  final List<LatLng> boundaryPoints;
  final List<({String name, String? description, double lat, double lng, List supplies})>
      rallyPoints;
  final List<Household> households;
  final Household? currentHousehold;
  final bool isDark;

  const _MapView({
    required this.mapController,
    required this.center,
    required this.boundaryPoints,
    required this.rallyPoints,
    required this.households,
    required this.currentHousehold,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(initialCenter: center, initialZoom: 15),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.readyblock.app',
        ),
        // Boundary polygon
        if (boundaryPoints.length >= 3)
          PolygonLayer(
            polygons: [
              Polygon(
                points: boundaryPoints,
                color: ReadyBlockColors.blockTeal.withValues(alpha: 0.08),
                borderColor: ReadyBlockColors.blockTeal.withValues(alpha: 0.6),
                borderStrokeWidth: 2.5,
              ),
            ],
          ),
        // Rally point markers
        MarkerLayer(
          markers: [
            ...rallyPoints.map((rp) => Marker(
                  point: LatLng(rp.lat, rp.lng),
                  width: 36,
                  height: 36,
                  child: _RallyPointMarker(name: rp.name),
                )),
            // Current user household
            if (currentHousehold != null &&
                currentHousehold!.lat != null &&
                currentHousehold!.lng != null)
              Marker(
                point: LatLng(currentHousehold!.lat!, currentHousehold!.lng!),
                width: 20,
                height: 20,
                child: Container(
                  decoration: BoxDecoration(
                    color: ReadyBlockColors.amber500,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: ReadyBlockColors.amber500
                            .withValues(alpha: 0.4),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            // Other households
            ...households
                .where((h) => h.lat != null && h.lng != null)
                .where((h) =>
                    currentHousehold == null || h.id != currentHousehold!.id)
                .map((h) => Marker(
                      point: LatLng(h.lat!, h.lng!),
                      width: 16,
                      height: 16,
                      child: Container(
                        decoration: BoxDecoration(
                          color: ReadyBlockColors.signalTeal,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: ReadyBlockColors.signalTeal
                                  .withValues(alpha: 0.3),
                              blurRadius: 4,
                              offset: const Offset(0, 1),
                            ),
                          ],
                        ),
                      ),
                    )),
          ],
        ),
      ],
    );
  }
}

class _RallyPointMarker extends StatelessWidget {
  final String name;
  const _RallyPointMarker({required this.name});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: name,
      child: CustomPaint(
        size: const Size(36, 36),
        painter: _TrianglePainter(),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ReadyBlockColors.coral
      ..style = PaintingStyle.fill;
    final shadow = Paint()
      ..color = ReadyBlockColors.coral.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

    final path = ui.Path()
      ..moveTo(size.width / 2, 4)
      ..lineTo(size.width - 6, size.height - 6)
      ..lineTo(6, size.height - 6)
      ..close();

    canvas.drawPath(path, shadow);
    canvas.drawPath(path, paint);

    // White border
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// BOTTOM PANEL
// ---------------------------------------------------------------------------
class _BottomPanel extends StatelessWidget {
  final TabController tabController;
  final Neighborhood? neighborhood;
  final List<Household> households;
  final List<({String name, String? description, double lat, double lng, List supplies})>
      rallyPoints;
  final bool isDark;
  final LocaleProvider locale;

  const _BottomPanel({
    required this.tabController,
    required this.neighborhood,
    required this.households,
    required this.rallyPoints,
    required this.isDark,
    required this.locale,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isDark
        ? ReadyBlockColors.signalTeal.withValues(alpha: 0.12)
        : ReadyBlockColors.blockTeal.withValues(alpha: 0.08);
    final cardBg = isDark ? ReadyBlockColors.teal900.withValues(alpha: 0.4) : Colors.white;
    final tealColor = isDark ? ReadyBlockColors.signalTeal : ReadyBlockColors.blockTeal;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: tealColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          // Tab bar
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: isDark
                  ? ReadyBlockColors.teal900.withValues(alpha: 0.5)
                  : ReadyBlockColors.blockTeal.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              controller: tabController,
              indicator: BoxDecoration(
                color: isDark ? ReadyBlockColors.stormSurface : Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                  ),
                ],
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorPadding: const EdgeInsets.all(3),
              dividerColor: Colors.transparent,
              labelColor: tealColor,
              unselectedLabelColor: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.45),
              labelStyle: GoogleFonts.dmSans(
                  fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle:
                  GoogleFonts.dmSans(fontSize: 13, fontWeight: FontWeight.w400),
              tabs: [Tab(text: locale.t('map.households')), Tab(text: locale.t('map.rallyPoints'))],
            ),
          ),
          const SizedBox(height: 16),
          // Tab content — switches based on selected tab
          AnimatedBuilder(
            animation: tabController,
            builder: (context, _) {
              if (tabController.index == 1) {
                // ── Rally Points tab ──
                return Column(
                  children: [
                    if (rallyPoints.isNotEmpty)
                      ...rallyPoints.map((rp) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: ReadyBlockColors.coral
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(Icons.location_on_rounded,
                                      size: 18, color: ReadyBlockColors.coral),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rp.name,
                                        style: GoogleFonts.dmSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      if (rp.description != null)
                                        Text(
                                          rp.description!,
                                          style: GoogleFonts.dmSans(
                                            fontSize: 12,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.5),
                                          ),
                                        ),
                                      if (rp.supplies.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 4,
                                          children: rp.supplies
                                              .map<Widget>((s) => Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: tealColor
                                                          .withValues(
                                                              alpha: 0.08),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                    ),
                                                    child: Text(
                                                      s.name,
                                                      style:
                                                          GoogleFonts.dmSans(
                                                        fontSize: 11,
                                                        color: tealColor,
                                                      ),
                                                    ),
                                                  ))
                                              .toList(),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ))
                    else
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          locale.t('map.noRallyPoints'),
                          style: GoogleFonts.dmSans(
                            fontSize: 13,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                  ],
                );
              }
              // ── Households tab (default) ──
              return Column(
                children: [
                  // Stats row
                  Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '${households.length}',
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 28,
                                  height: 1,
                                  color: tealColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                locale.t('map.households'),
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: borderColor,
                        ),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '${neighborhood?.preparednessScore.round() ?? 0}%',
                                style: GoogleFonts.dmSerifDisplay(
                                  fontSize: 28,
                                  height: 1,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                locale.t('map.readiness'),
                                style: GoogleFonts.dmSans(
                                  fontSize: 12,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Legend
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendDot(
                          color: ReadyBlockColors.amber500,
                          label: locale.t('map.you')),
                      const SizedBox(width: 20),
                      _LegendDot(
                          color: ReadyBlockColors.signalTeal,
                          label: locale.t('map.neighbor')),
                      const SizedBox(width: 20),
                      _LegendTriangle(label: locale.t('map.rallyPoint')),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: color.withValues(alpha: 0.3), blurRadius: 3),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

class _LegendTriangle extends StatelessWidget {
  final String label;
  const _LegendTriangle({required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          size: const Size(12, 12),
          painter: _SmallTrianglePainter(),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.dmSans(
            fontSize: 12,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

class _SmallTrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ReadyBlockColors.coral
      ..style = PaintingStyle.fill;
    final path = ui.Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
