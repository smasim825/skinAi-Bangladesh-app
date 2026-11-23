import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';

class HowItWorksScreen extends ConsumerWidget {
  const HowItWorksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    final steps = [
      (
        icon: Icons.camera_alt_outlined,
        title: S.pick(lang, en: '1. Capture a Clear Photo', bn: '১. পরিষ্কার ছবি তুলুন'),
        desc: S.pick(
          lang,
          en: 'Use natural lighting, focus on the affected skin area, avoid filters, and crop out personal identifiers.',
          bn: 'পর্যাপ্ত আলোতে আক্রান্ত স্থানের ফোকাসড ছবি তুলুন, কোনো ফিল্টার ব্যবহার করবেন না এবং ব্যক্তিগত তথ্য এড়িয়ে চলুন।',
        ),
      ),
      (
        icon: Icons.checklist_rounded,
        title: S.pick(lang, en: '2. Add Warning Signs (Optional)', bn: '২. সতর্ক লক্ষণ যোগ করুন (ঐচ্ছিক)'),
        desc: S.pick(
          lang,
          en: 'Report fever, rapid spreading, severe pain, or bleeding. These help our triage engine escalate urgent cases.',
          bn: 'জ্বর, দ্রুত ছড়িয়ে পড়া, তীব্র ব্যথা বা রক্তপাত থাকলে তা উল্লেখ করুন। এটি জরুরি অবস্থা নির্ধারণে সাহায্য করে।',
        ),
      ),
      (
        icon: Icons.cloud_done_outlined,
        title: S.pick(lang, en: '3. Cloud AI Analysis & Triage', bn: '৩. ক্লাউড এআই বিশ্লেষণ ও পরামর্শ'),
        desc: S.pick(
          lang,
          en: 'Our cloud BD-SkinNet model analyzes the image and returns the predicted condition, confidence, and recommended facility tier.',
          bn: 'আমাদের ক্লাউড BD-SkinNet মডেল ছবিটি বিশ্লেষণ করে সম্ভাব্য রোগ, নিশ্চয়তা এবং কোন স্বাস্থ্যকেন্দ্রে যাবেন তার নির্দেশনা দেয়।',
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(S.pick(lang, en: 'How It Works', bn: 'কীভাবে কাজ করে')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...steps.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.softTealBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(s.icon, color: AppTheme.primaryTeal),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              s.title,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              s.desc,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          MedicalDisclaimerBanner(lang: lang),
        ],
      ),
    );
  }
}
