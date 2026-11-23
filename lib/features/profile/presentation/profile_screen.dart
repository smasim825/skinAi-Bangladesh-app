import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/config/app_config.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _checkingHealth = false;
  String? _healthNote;

  Future<void> _checkServer() async {
    setState(() {
      _checkingHealth = true;
      _healthNote = null;
    });
    final lang = ref.read(languageProvider);
    try {
      final h = await ref.read(screeningRepositoryProvider).checkHealth();
      if (!mounted) return;
      setState(() {
        _healthNote = h.modelLoaded
            ? S.pick(
                lang,
                en: 'Connected — Cloud AI model loaded',
                bn: 'সংযুক্ত — ক্লাউড এআই মডেল চালু আছে',
              )
            : S.pick(
                lang,
                en: 'Connected — AI model warming up',
                bn: 'সংযুক্ত — এআই মডেল প্রস্তুত হচ্ছে',
              );
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _healthNote = S.pick(
          lang,
          en: 'Unable to reach cloud server right now',
          bn: 'এই মুহূর্তে ক্লাউড সার্ভারের সাথে সংযোগ হচ্ছে না',
        );
      });
    } finally {
      if (mounted) setState(() => _checkingHealth = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.pick(lang, en: 'Profile & Settings', bn: 'প্রোফাইল ও সেটিংস')),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Language Switch
          Card(
            child: ListTile(
              leading: const Icon(Icons.translate_rounded,
                  color: AppTheme.primaryTeal),
              title: Text(
                S.pick(lang, en: 'App Language', bn: 'অ্যাপের ভাষা'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                lang == AppLanguage.en ? 'English' : 'বাংলা (Bengali)',
              ),
              trailing: Switch(
                value: lang == AppLanguage.bn,
                activeThumbColor: AppTheme.primaryTeal,
                onChanged: (_) => ref.read(languageProvider.notifier).toggle(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Cloud Backend Status
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Cloud AI Backend',
                      bn: 'ক্লাউড এআই সার্ভার',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    AppConfig.apiBaseUrl,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  if (_healthNote != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      _healthNote!,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _checkingHealth ? null : _checkServer,
                    icon: _checkingHealth
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.cloud_sync_outlined, size: 18),
                    label: Text(
                      S.pick(
                        lang,
                        en: 'Test Backend Connection',
                        bn: 'সার্ভার সংযোগ পরীক্ষা করুন',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Features Not Yet Exposed by Backend REST API
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Upcoming Integrations (Backend API Pending)',
                      bn: 'আসন্ন সুবিধাসমূহ (ব্যাকএন্ড এপিআই অপেক্ষমাণ)',
                    ),
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _UnavailableTile(
                    icon: Icons.picture_as_pdf_outlined,
                    title: S.pick(
                      lang,
                      en: 'PDF Referral Report',
                      bn: 'পিডিএফ রেফারেল রিপোর্ট',
                    ),
                  ),
                  _UnavailableTile(
                    icon: Icons.mic_none_rounded,
                    title: S.pick(
                      lang,
                      en: 'Bengali Voice Symptom Assistant',
                      bn: 'বাংলা ভয়েস লক্ষণ সহকারী',
                    ),
                  ),
                  _UnavailableTile(
                    icon: Icons.video_call_outlined,
                    title: S.pick(
                      lang,
                      en: 'Telemedicine (DocTime) Booking',
                      bn: 'টেলিমেডিসিন বুকিং',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          Card(
            child: ListTile(
              leading: const Icon(Icons.info_outline_rounded,
                  color: AppTheme.primaryBlue),
              title: Text(
                S.pick(lang, en: 'About SkinAI Bangladesh', bn: 'SkinAI সম্পর্কে'),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push('/about'),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnavailableTile extends StatelessWidget {
  const _UnavailableTile({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, size: 19, color: AppTheme.textSecondary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.scaffoldBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Text(
              'Unavailable',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
