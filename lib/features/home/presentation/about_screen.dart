import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/config/app_config.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.pick(lang, en: 'About SkinAI', bn: 'SkinAI সম্পর্কে')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SkinAI Bangladesh',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.pick(
                      lang,
                      en: 'SkinAI Bangladesh is an AI-assisted dermatological triage platform designed for accessible preliminary screening across Bangladesh.',
                      bn: 'SkinAI Bangladesh হলো বাংলাদেশের মানুষের জন্য সহজলভ্য প্রাথমিক চর্মরোগ স্ক্রিনিং ও ট্রায়াজ প্ল্যাটফর্ম।',
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                    label: S.pick(lang, en: 'Cloud AI Model', bn: 'ক্লাউড এআই মডেল'),
                    value: 'BD-SkinNet (Swin + CBAM, Server-side)',
                  ),
                  _InfoRow(
                    label: S.pick(lang, en: 'Backend Endpoint', bn: 'ব্যাকএন্ড সার্ভার'),
                    value: AppConfig.apiBaseUrl,
                  ),
                  _InfoRow(
                    label: S.pick(lang, en: 'On-device Weights', bn: 'ডিভাইসে মডেল'),
                    value: S.pick(
                      lang,
                      en: 'None (100% cloud inference)',
                      bn: 'নেই (১০০% ক্লাউড ইনফারেন্স)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          MedicalDisclaimerBanner(lang: lang),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
