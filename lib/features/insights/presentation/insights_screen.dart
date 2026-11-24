import 'package:flutter/material.dart';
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

/// Interactive Bangladesh-only OpenStreetMap + 7-Disease Prevalence & Prevention
/// screen matching the website's "Insights" tab.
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

  static const LatLng _bdCenter = LatLng(23.75, 90.35);
  static const double _bdDefaultZoom = 6.5;
  static final LatLngBounds _bdBounds = LatLngBounds(
    const LatLng(20.55, 88.00),
    const LatLng(26.70, 92.75),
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
    'Sylhet': LatLng(24.8949, 91.8687),
    'Rajshahi': LatLng(24.3745, 88.6042),
    'Dhaka': LatLng(23.8103, 90.4125),
    'Khulna': LatLng(22.8456, 89.5403),
    'Barishal': LatLng(22.7010, 90.3535),
    'Chattogram': LatLng(22.3569, 91.7832),
  };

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
    _mapController.move(div.coords, 8.6);
  }

  void _resetMap() {
    setState(() => _focusedDivision = null);
    _mapController.move(_bdCenter, _bdDefaultZoom);
  }

  Color _colorForLevel(_BurdenLevel level) {
    switch (level) {
      case _BurdenLevel.high:
        return const Color(0xFFB42318);
      case _BurdenLevel.medium:
        return const Color(0xFFD97706);
      case _BurdenLevel.low:
        return AppTheme.primaryTeal;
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

          // Interactive Bangladesh-only Map Card (OpenStreetMap API)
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
                        icon: const Icon(Icons.home_outlined, size: 16),
                        label: const Text(
                          'Full BD',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      height: 270,
                      width: double.infinity,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _bdCenter,
                          initialZoom: _bdDefaultZoom,
                          minZoom: 6.0,
                          maxZoom: 12.0,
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
                          MarkerLayer(
                            markers: divisions.map((div) {
                              final color = _colorForLevel(div.level);
                              final isFocused = _focusedDivision == div.name;
                              return Marker(
                                point: div.coords,
                                width: 140,
                                height: 32,
                                child: GestureDetector(
                                  onTap: () => _focusDivision(div),
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isFocused
                                            ? AppTheme.textPrimary
                                            : Colors.white
                                                .withValues(alpha: 0.94),
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: color,
                                          width: isFocused ? 2.0 : 1.3,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.14),
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Flexible(
                                            child: Text(
                                              div.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: isFocused
                                                    ? Colors.white
                                                    : AppTheme.textPrimary,
                                              ),
                                            ),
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
                          label: 'High'),
                      const SizedBox(width: 14),
                      _LegendDot(
                          color: _colorForLevel(_BurdenLevel.medium),
                          label: 'Medium'),
                      const SizedBox(width: 14),
                      _LegendDot(
                          color: _colorForLevel(_BurdenLevel.low), label: 'Low'),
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
