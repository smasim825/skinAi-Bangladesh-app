import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/constants/app_constants.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/hospitals/data/hospital_repository.dart';
import 'package:skinai_bangladesh/features/hospitals/domain/hospital_model.dart';
import 'package:url_launcher/url_launcher.dart';

class HospitalsScreen extends ConsumerStatefulWidget {
  const HospitalsScreen({super.key});

  @override
  ConsumerState<HospitalsScreen> createState() => _HospitalsScreenState();
}

class _HospitalsScreenState extends ConsumerState<HospitalsScreen> {
  String _selectedDistrict = 'Dhaka';
  bool _loading = false;
  List<HospitalInfo> _hospitals = const [];

  @override
  void initState() {
    super.initState();
    final repo = ref.read(hospitalRepositoryProvider);
    _hospitals = repo.getInstantHospitals(_selectedDistrict);
    if (!repo.hasCached(_selectedDistrict)) {
      _fetchHospitals();
    }
  }

  Future<void> _fetchHospitals({bool forceRefresh = false}) async {
    final repo = ref.read(hospitalRepositoryProvider);
    setState(() {
      _hospitals = repo.getInstantHospitals(_selectedDistrict);
      _loading = true;
    });
    final list = await repo.findByDistrict(
      _selectedDistrict,
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;
    setState(() {
      _hospitals = list;
      _loading = false;
    });
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.pick(
            lang,
            en: 'Nearby Hospitals',
            bn: 'নিকটস্থ হাসপাতাল',
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: DropdownButtonFormField<String>(
              initialValue: _selectedDistrict,
              decoration: InputDecoration(
                labelText: S.pick(
                  lang,
                  en: 'Select District',
                  bn: 'জেলা নির্বাচন করুন',
                ),
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
              items: AppConstants.bangladeshDistricts
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedDistrict = val);
                  _fetchHospitals();
                }
              },
            ),
          ),
          if (_loading)
            const LinearProgressIndicator(
              minHeight: 2.5,
              color: AppTheme.primaryTeal,
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _fetchHospitals(forceRefresh: true),
              child: ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      itemCount: _hospitals.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final h = _hospitals[index];
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.local_hospital_rounded,
                                      color: AppTheme.tierUrgent,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            h.name,
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            '${h.address} · ${h.distanceKm} km',
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: AppTheme.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _openUrl(h.googleMapsUrl),
                                        icon: const Icon(
                                          Icons.directions_outlined,
                                          size: 18,
                                        ),
                                        label: Text(
                                          S.pick(
                                            lang,
                                            en: 'Directions',
                                            bn: 'দিকনির্দেশনা',
                                          ),
                                        ),
                                      ),
                                    ),
                                    if ((h.phone ?? '').isNotEmpty) ...[
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          onPressed: () =>
                                              _openUrl('tel:${h.phone}'),
                                          icon: const Icon(
                                            Icons.call_outlined,
                                            size: 18,
                                          ),
                                          label: Text(
                                            S.pick(lang, en: 'Call', bn: 'কল'),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
