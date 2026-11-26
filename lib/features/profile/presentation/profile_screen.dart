import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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

          // Upcoming Features
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Upcoming Features',
                      bn: 'আসন্ন সুবিধাসমূহ',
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
