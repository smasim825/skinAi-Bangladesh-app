import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

enum _BurdenLevel { high, medium, low }

class _DivisionBurden {
  const _DivisionBurden({
    required this.name,
    required this.normX,
    required this.normY,
    required this.level,
  });

  final String name;
  // Normalized coordinates (0..1) on the Bangladesh map canvas
  final double normX;
  final double normY;
  final _BurdenLevel level;
}

/// Interactive Bangladesh Skin Disease Prevalence Map + 7-Disease Prevention
/// & Early Warning Signs screen matching the website's "Insights" tab.
class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  final TransformationController _mapController = TransformationController();
  String _selectedConditionKey = 'Tinea';
  String? _focusedDivision;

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

  static const Map<String, (double, double)> _divisionPositions = {
    'Rangpur': (0.28, 0.16),
    'Mymensingh': (0.50, 0.30),
    'Sylhet': (0.78, 0.31),
    'Rajshahi': (0.23, 0.38),
    'Dhaka': (0.50, 0.49),
    'Khulna': (0.31, 0.67),
    'Barishal': (0.50, 0.72),
    'Chattogram': (0.76, 0.68),
  };

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  List<_DivisionBurden> _currentDivisions() {
    final map = _prevalenceByDisease[_selectedConditionKey] ?? const {};
    return _divisionPositions.entries
        .map(
          (e) => _DivisionBurden(
            name: e.key,
            normX: e.value.$1,
            normY: e.value.$2,
            level: map[e.key] ?? _BurdenLevel.low,
          ),
        )
        .toList();
  }

  void _focusDivision(_DivisionBurden div) {
    setState(() => _focusedDivision = div.name);
    const scale = 1.65;
    final dx = -(div.normX * 320 * (scale - 1));
    final dy = -(div.normY * 250 * (scale - 1));
    _mapController.value = Matrix4.identity()
      ..translateByDouble(dx, dy, 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  void _resetMap() {
    setState(() => _focusedDivision = null);
    _mapController.value = Matrix4.identity();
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
            'Monthly caseload estimates · DGHS Health Line & published literature',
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

          // Interactive Map Card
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
                          'Geographic Distribution · Tap division to zoom',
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
                    child: Container(
                      height: 250,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF4F4),
                        border: Border.all(color: AppTheme.borderLight),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: InteractiveViewer(
                        transformationController: _mapController,
                        minScale: 1.0,
                        maxScale: 3.0,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final w = constraints.maxWidth;
                            final h = constraints.maxHeight;
                            return Stack(
                              children: [
                                CustomPaint(
                                  size: Size(w, h),
                                  painter: _BangladeshMapPainter(),
                                ),
                                ...divisions.map((div) {
                                  final isFocused =
                                      _focusedDivision == div.name;
                                  final color = _colorForLevel(div.level);
                                  return Positioned(
                                    left: (div.normX * w) - 36,
                                    top: (div.normY * h) - 18,
                                    child: GestureDetector(
                                      onTap: () => _focusDivision(div),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 180),
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isFocused
                                                  ? AppTheme.textPrimary
                                                  : Colors.white
                                                      .withValues(alpha: 0.94),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: color,
                                                width: isFocused ? 1.8 : 1.2,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withValues(alpha: 0.08),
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
                                                Text(
                                                  div.name,
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w700,
                                                    color: isFocused
                                                        ? Colors.white
                                                        : AppTheme.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Legend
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

/// Draws a clean stylized Bangladesh map silhouette + grid lines.
class _BangladeshMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = AppTheme.primaryTeal.withValues(alpha: 0.08)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      canvas.drawLine(Offset(0, h * i / 6), Offset(w, h * i / 6), gridPaint);
      canvas.drawLine(Offset(w * i / 6, 0), Offset(w * i / 6, h), gridPaint);
    }

    // Stylized Bangladesh outline polygon
    final path = Path()
      ..moveTo(w * 0.22, h * 0.08)
      ..lineTo(w * 0.36, h * 0.12)
      ..lineTo(w * 0.44, h * 0.22)
      ..lineTo(w * 0.66, h * 0.24)
      ..lineTo(w * 0.88, h * 0.27)
      ..lineTo(w * 0.84, h * 0.40)
      ..lineTo(w * 0.68, h * 0.44)
      ..lineTo(w * 0.72, h * 0.56)
      ..lineTo(w * 0.86, h * 0.72)
      ..lineTo(w * 0.82, h * 0.90)
      ..lineTo(w * 0.70, h * 0.78)
      ..lineTo(w * 0.56, h * 0.82)
      ..lineTo(w * 0.44, h * 0.84)
      ..lineTo(w * 0.26, h * 0.80)
      ..lineTo(w * 0.22, h * 0.62)
      ..lineTo(w * 0.16, h * 0.44)
      ..lineTo(w * 0.18, h * 0.28)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = const Color(0xFFCCFBF1).withValues(alpha: 0.75),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.primaryTeal.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
