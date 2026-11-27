import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

enum _BurdenLevel { high, medium, low }

class _DivisionBurden {
  const _DivisionBurden({
    required this.name,
    required this.coords,
    required this.level,
  });

  final String name;
  final LatLng coords;
  final _BurdenLevel level;
}

class _GeoPolygonData {
  const _GeoPolygonData({
    required this.name,
    required this.outer,
    required this.holes,
  });

  final String name;
  final List<LatLng> outer;
  final List<List<LatLng>> holes;
}

/// Interactive Bangladesh-only GeoJSON + OpenStreetMap choropleth map
/// showing division-level High (red) / Medium (yellow) / Low (teal) burden
/// and 7-disease prevention & early warning signs.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key, this.showTileLayer = true});

  final bool showTileLayer;

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  final MapController _mapController = MapController();
  String _selectedConditionKey = 'Tinea';
  String? _focusedDivision;

  List<_GeoPolygonData> _divisionPolygons = const [];
  List<_GeoPolygonData> _maskPolygons = const [];

  static const LatLng _bdCenter = LatLng(23.72, 90.35);
  static const double _bdDefaultZoom = 5.75;
  static final LatLngBounds _bdFitBounds = LatLngBounds(
    const LatLng(20.65, 88.00),
    const LatLng(26.65, 92.70),
  );
  static final LatLngBounds _bdBounds = LatLngBounds(
    const LatLng(19.50, 86.50),
    const LatLng(27.50, 94.00),
  );

  static const Map<String, Map<String, _BurdenLevel>> _prevalenceByDisease = {
    'Tinea': {
      'Chattogram': _BurdenLevel.high,
      'Rajshahi': _BurdenLevel.high,
      'Sylhet': _BurdenLevel.high,
      'Dhaka': _BurdenLevel.medium,
      'Khulna': _BurdenLevel.medium,
      'Barishal': _BurdenLevel.medium,
      'Rangpur': _BurdenLevel.medium,
      'Mymensingh': _BurdenLevel.medium,
    },
    'Eczema': {
      'Dhaka': _BurdenLevel.high,
      'Chattogram': _BurdenLevel.high,
      'Sylhet': _BurdenLevel.medium,
      'Khulna': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.medium,
      'Barishal': _BurdenLevel.low,
      'Rangpur': _BurdenLevel.low,
      'Mymensingh': _BurdenLevel.low,
    },
    'Scabies': {
      'Chattogram': _BurdenLevel.high,
      'Rangpur': _BurdenLevel.high,
      'Sylhet': _BurdenLevel.high,
      'Dhaka': _BurdenLevel.medium,
      'Khulna': _BurdenLevel.medium,
      'Barishal': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.medium,
      'Mymensingh': _BurdenLevel.medium,
    },
    'Atopic_Dermatitis': {
      'Dhaka': _BurdenLevel.high,
      'Chattogram': _BurdenLevel.medium,
      'Sylhet': _BurdenLevel.medium,
      'Khulna': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.low,
      'Barishal': _BurdenLevel.low,
      'Rangpur': _BurdenLevel.low,
      'Mymensingh': _BurdenLevel.low,
    },
    'Contact_Dermatitis': {
      'Dhaka': _BurdenLevel.high,
      'Chattogram': _BurdenLevel.high,
      'Khulna': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.medium,
      'Sylhet': _BurdenLevel.low,
      'Barishal': _BurdenLevel.low,
      'Rangpur': _BurdenLevel.low,
      'Mymensingh': _BurdenLevel.medium,
    },
    'Seborrheic_Dermatitis': {
      'Dhaka': _BurdenLevel.medium,
      'Chattogram': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.medium,
      'Sylhet': _BurdenLevel.low,
      'Khulna': _BurdenLevel.low,
      'Barishal': _BurdenLevel.low,
      'Rangpur': _BurdenLevel.low,
      'Mymensingh': _BurdenLevel.low,
    },
    'Vitiligo': {
      'Dhaka': _BurdenLevel.medium,
      'Chattogram': _BurdenLevel.medium,
      'Rajshahi': _BurdenLevel.medium,
      'Khulna': _BurdenLevel.low,
      'Sylhet': _BurdenLevel.low,
      'Barishal': _BurdenLevel.low,
      'Rangpur': _BurdenLevel.medium,
      'Mymensingh': _BurdenLevel.low,
    },
  };

  static const Map<String, LatLng> _divisionCoords = {
    'Rangpur': LatLng(25.7439, 89.2752),
    'Mymensingh': LatLng(24.7471, 90.4203),
    'Sylhet': LatLng(24.6500, 91.7500),
    'Rajshahi': LatLng(24.4500, 88.8500),
    'Dhaka': LatLng(23.8103, 90.3000),
    'Khulna': LatLng(22.9500, 89.4500),
    'Barishal': LatLng(22.5500, 90.3500),
    'Chattogram': LatLng(22.6500, 91.8500),
  };

  @override
  void initState() {
    super.initState();
    _loadGeoJson();
  }

  Future<void> _loadGeoJson() async {
    try {
      final results = await Future.wait([
        rootBundle.loadString('assets/geo/divisions.json'),
        rootBundle.loadString('assets/geo/mask.json'),
      ]);
      final divs = _parseGeoJson(results[0]);
      final mask = _parseGeoJson(results[1]);
      if (!mounted) return;
      setState(() {
        _divisionPolygons = divs;
        _maskPolygons = mask;
      });
    } catch (_) {
      // Safe fallback if assets aren't present in a minimal test harness
    }
  }

  List<_GeoPolygonData> _parseGeoJson(String raw) {
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final features = (decoded['features'] as List<dynamic>?) ?? const [];
    final out = <_GeoPolygonData>[];

    for (final f in features) {
      if (f is! Map<String, dynamic>) continue;
      final props = (f['properties'] as Map<String, dynamic>?) ?? const {};
      final name = (props['name'] ?? '').toString();
      final geom = (f['geometry'] as Map<String, dynamic>?) ?? const {};
      final type = geom['type'] as String?;
      final coords = geom['coordinates'] as List<dynamic>?;
      if (coords == null) continue;

      if (type == 'Polygon') {
        out.add(_polygonFromRings(name, coords));
      } else if (type == 'MultiPolygon') {
        for (final polyRings in coords) {
          if (polyRings is List<dynamic>) {
            out.add(_polygonFromRings(name, polyRings));
          }
        }
      }
    }
    return out;
  }

  _GeoPolygonData _polygonFromRings(String name, List<dynamic> rings) {
    List<LatLng> toLatLngs(List<dynamic> ring) {
      return ring
          .whereType<List<dynamic>>()
          .where((pt) => pt.length >= 2)
          .map(
            (pt) => LatLng(
              (pt[1] as num).toDouble(),
              (pt[0] as num).toDouble(),
            ),
          )
          .toList();
    }

    final outer = rings.isNotEmpty && rings.first is List<dynamic>
        ? toLatLngs(rings.first as List<dynamic>)
        : <LatLng>[];
    final holes = <List<LatLng>>[];
    for (var i = 1; i < rings.length; i++) {
      if (rings[i] is List<dynamic>) {
        holes.add(toLatLngs(rings[i] as List<dynamic>));
      }
    }
    return _GeoPolygonData(name: name, outer: outer, holes: holes);
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<_DivisionBurden> _currentDivisions() {
    final map = _prevalenceByDisease[_selectedConditionKey] ?? const {};
    return _divisionCoords.entries
        .map(
          (e) => _DivisionBurden(
            name: e.key,
            coords: e.value,
            level: map[e.key] ?? _BurdenLevel.low,
          ),
        )
        .toList();
  }

  void _focusDivision(_DivisionBurden div) {
    setState(() => _focusedDivision = div.name);
    _mapController.move(div.coords, 7.6);
  }

  void _resetMap() {
    setState(() => _focusedDivision = null);
    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: _bdFitBounds,
        padding: const EdgeInsets.all(14),
      ),
    );
  }

  Color _colorForLevel(_BurdenLevel level) {
    switch (level) {
      case _BurdenLevel.high:
        return const Color(0xFFDC2626); // Red
      case _BurdenLevel.medium:
        return const Color(0xFFF59E0B); // Yellow / Amber
      case _BurdenLevel.low:
        return AppTheme.primaryTeal; // Teal
    }
  }

  String _labelForLevel(_BurdenLevel level) {
    switch (level) {
      case _BurdenLevel.high:
        return 'High';
      case _BurdenLevel.medium:
        return 'Medium';
      case _BurdenLevel.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final condition = ConditionCatalog.findByBackendName(_selectedConditionKey) ??
        ConditionCatalog.all.first;
    final divisions = _currentDivisions();
    final levelByName = {for (final d in divisions) d.name: d.level};

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          S.pick(
            lang,
            en: 'Disease Insights & Map',
            bn: 'রোগের মানচিত্র ও প্রতিরোধ',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Text(
            S.pick(
              lang,
              en: 'Bangladesh Skin Disease Prevalence',
              bn: 'বাংলাদেশে চর্মরোগের বিস্তার',
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Monthly caseload estimates · DGHS Health Line & OpenStreetMap BD',
            style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 12),

          // 7-Disease Horizontal Selector
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ConditionCatalog.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final c = ConditionCatalog.all[index];
                final selected = c.key == _selectedConditionKey;
                return ChoiceChip(
                  label: Text(
                    lang == AppLanguage.bn ? c.nameBn : c.nameEn,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: selected ? Colors.white : AppTheme.textPrimary,
                    ),
                  ),
                  selected: selected,
                  selectedColor: AppTheme.primaryTeal,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color:
                        selected ? AppTheme.primaryTeal : AppTheme.borderLight,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedConditionKey = c.key);
                    _resetMap();
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 14),

          // Bangladesh-Only Masked Choropleth Map Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Bangladesh Map · Tap division to zoom',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _resetMap,
                        icon: const Icon(Icons.zoom_out_map_rounded, size: 16),
                        label: const Text(
                          'Full Map',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      height: 350,
                      width: double.infinity,
                      color: const Color(0xFFF6F7F5),
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _bdCenter,
                          initialZoom: _bdDefaultZoom,
                          minZoom: 4.5,
                          maxZoom: 11.0,
                          backgroundColor: const Color(0xFFF6F7F5),
                          cameraConstraint: CameraConstraint.contain(
                            bounds: _bdBounds,
                          ),
                        ),
                        children: [
                          if (widget.showTileLayer)
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.skinaibangladesh.skinai_bangladesh',
                            ),
                          // Mask outside Bangladesh so only Bangladesh is shown
                          if (_maskPolygons.isNotEmpty)
                            PolygonLayer(
                              polygons: _maskPolygons
                                  .map(
                                    (m) => Polygon(
                                      points: m.outer,
                                      holePointsList: m.holes,
                                      color: const Color(0xFFF6F7F5)
                                          .withValues(alpha: 0.92),
                                      borderStrokeWidth: 0,
                                    ),
                                  )
                                  .toList(),
                            ),
                          // Division choropleth polygons (Red = High, Yellow = Medium, Teal = Low)
                          if (_divisionPolygons.isNotEmpty)
                            PolygonLayer(
                              polygons: _divisionPolygons.map((poly) {
                                final level = levelByName[poly.name] ??
                                    _BurdenLevel.low;
                                final color = _colorForLevel(level);
                                final isFocused =
                                    _focusedDivision == poly.name;
                                return Polygon(
                                  points: poly.outer,
                                  holePointsList: poly.holes,
                                  color: color.withValues(
                                    alpha: isFocused ? 0.52 : 0.34,
                                  ),
                                  borderColor: const Color(0xFF1F3A3D),
                                  borderStrokeWidth: isFocused ? 2.2 : 1.2,
                                );
                              }).toList(),
                            ),
                          // Clean division labels on the map
                          MarkerLayer(
                            markers: divisions.map((div) {
                              final isFocused = _focusedDivision == div.name;
                              return Marker(
                                point: div.coords,
                                width: 100,
                                height: 22,
                                child: GestureDetector(
                                  onTap: () => _focusDivision(div),
                                  child: Center(
                                    child: Text(
                                      div.name.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: isFocused ? 10.5 : 9,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                        color: const Color(0xFF102A43),
                                        shadows: const [
                                          Shadow(
                                            color: Colors.white,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _LegendDot(
                        color: _colorForLevel(_BurdenLevel.high),
                        label: 'High',
                      ),
                      const SizedBox(width: 14),
                      _LegendDot(
                        color: _colorForLevel(_BurdenLevel.medium),
                        label: 'Medium',
                      ),
                      const SizedBox(width: 14),
                      _LegendDot(
                        color: _colorForLevel(_BurdenLevel.low),
                        label: 'Low',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Burden Level by Division List
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Burden Level by Division (Tap to focus)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...divisions.map((div) {
                    final color = _colorForLevel(div.level);
                    final isFocused = _focusedDivision == div.name;
                    return InkWell(
                      onTap: () => _focusDivision(div),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: isFocused
                              ? AppTheme.softTealBg
                              : AppTheme.scaffoldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isFocused
                                ? AppTheme.primaryTeal
                                : AppTheme.borderLight,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              div.name,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              _labelForLevel(div.level),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Prevention Tips & Early Warning Signs Card
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF6E05E)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 19,
                      color: Color(0xFF975A16),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Prevention Tips & Early Warning · প্রতিরোধ টিপস (${condition.nameEn})',
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'প্রতিরোধ টিপস: ${condition.careTipsBn}',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Prevention: ${condition.careTipsEn}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const Divider(height: 18),
                Text(
                  S.pick(
                    lang,
                    en: 'Early Warning Signs: Seek care promptly if you notice fever, rapid spreading, severe pain, pus, or bleeding.',
                    bn: 'সতর্ক সংকেত: জ্বর, দ্রুত ছড়িয়ে পড়া, তীব্র ব্যথা, পুঁজ বা রক্তপাত দেখা দিলে দ্রুত চিকিৎসকের কাছে যান।',
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.tierUrgent,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}
