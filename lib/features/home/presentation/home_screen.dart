import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/connectivity_service.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final isOnline = ref.watch(connectivityStreamProvider).valueOrNull ?? true;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Custom Top Bar matching mockup: Logo | Online/Offline pill | বাং/EN | Profile
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppTheme.softTealBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: AppTheme.primaryTeal.withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Icon(
                    Icons.health_and_safety_rounded,
                    color: AppTheme.primaryTeal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SkinAI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          height: 1.05,
                        ),
                      ),
                      Text(
                        'BANGLADESH',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.1,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                    ],
                  ),
                ),
                // Online / Offline Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isOnline
                        ? AppTheme.softTealBg
                        : const Color(0xFFFDECEA),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isOnline
                          ? AppTheme.primaryTeal.withValues(alpha: 0.3)
                          : const Color(0xFFF5C2C7),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                        size: 13,
                        color: isOnline
                            ? AppTheme.primaryTeal
                            : AppTheme.tierUrgent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isOnline
                            ? S.pick(lang, en: 'Online', bn: 'অনলাইন')
                            : S.pick(lang, en: 'Offline', bn: 'অফলাইন'),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: isOnline
                              ? AppTheme.primaryTeal
                              : AppTheme.tierUrgent,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                // বাং / EN Toggle Pill
                InkWell(
                  onTap: () => ref.read(languageProvider.notifier).toggle(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Text(
                      'বাং / EN',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                // Profile Button
                InkWell(
                  onTap: () => context.push('/profile'),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 19,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Hero Card: AI Skin Screening with Scan Frame Graphic
            GestureDetector(
              onTap: () => context.push('/screen/capture'),
              child: Container(
                height: 148,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFF0FDF9),
                      Color(0xFFCCFBF1),
                      Color(0xFF0E7C6B),
                    ],
                  ),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            S.pick(
                              lang,
                              en: 'AI Skin\nScreening',
                              bn: 'এআই ত্বক\nস্ক্রিনিং',
                            ),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            S.pick(
                              lang,
                              en: 'Cloud BD-SkinNet · 7 conditions',
                              bn: 'ক্লাউড BD-SkinNet · ৭টি চর্মরোগ',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryTealDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.center_focus_strong_rounded,
                        size: 46,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Primary CTA: Start Skin Screening
            ElevatedButton.icon(
              onPressed: () => context.push('/screen/capture'),
              icon: const Icon(Icons.camera_alt_rounded, size: 20),
              label: Text(
                S.pick(
                  lang,
                  en: 'Start Skin Screening',
                  bn: 'স্কিন স্ক্রিনিং শুরু করুন',
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Secondary Soft Mint CTA: Speak Symptoms
            ElevatedButton.icon(
              onPressed: () => context.push('/screen/voice'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.softTealBg,
                foregroundColor: AppTheme.primaryTealDark,
                side: BorderSide(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.22),
                ),
              ),
              icon: const Icon(Icons.mic_rounded, size: 20),
              label: Text(
                S.pick(
                  lang,
                  en: 'Speak Symptoms',
                  bn: 'উপসর্গ বলুন (ভয়েস)',
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 Feature Grid matching mockup
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                _FeatureTile(
                  icon: Icons.mic_none_rounded,
                  trailingIcon: Icons.graphic_eq_rounded,
                  title: S.pick(lang, en: 'Voice Input', bn: 'ভয়েস ইনপুট'),
                  onTap: () => context.push('/screen/voice'),
                ),
                _FeatureTile(
                  icon: Icons.assignment_outlined,
                  title:
                      S.pick(lang, en: 'Doctor Referral', bn: 'ডাক্তার রেফারেল'),
                  onTap: () => context.push('/history'),
                ),
                _FeatureTile(
                  icon: Icons.insights_rounded,
                  title: S.pick(lang, en: 'Health Insights', bn: 'স্বাস্থ্য তথ্য'),
                  onTap: () => context.push('/health-info'),
                ),
                _FeatureTile(
                  icon: Icons.cloud_off_outlined,
                  title: S.pick(lang, en: 'Offline Support', bn: 'অফলাইন সহায়তা'),
                  onTap: () => context.push('/how-it-works'),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Common Skin Conditions Horizontal Carousel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  S.pick(
                    lang,
                    en: 'Common Skin Conditions',
                    bn: 'সাধারণ চর্মরোগসমূহ',
                  ),
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/health-info'),
                  child: Text(
                    S.pick(lang, en: 'Swipe >', bn: 'সব দেখুন >'),
                    style: const TextStyle(
                      color: AppTheme.primaryTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: ConditionCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final c = ConditionCatalog.all[index];
                  return InkWell(
                    onTap: () => context.push('/health-info'),
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: 128,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppTheme.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppTheme.softTealBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.biotech_outlined,
                              size: 18,
                              color: AppTheme.primaryTeal,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                lang == AppLanguage.bn ? c.nameBn : c.nameEn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              Text(
                                lang == AppLanguage.bn ? c.nameEn : c.nameBn,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
            MedicalDisclaimerBanner(lang: lang, compact: true),
          ],
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingIcon,
  });

  final IconData icon;
  final IconData? trailingIcon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: AppTheme.softTealBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: AppTheme.primaryTeal, size: 19),
                  ),
                  if (trailingIcon != null) ...[
                    const SizedBox(width: 8),
                    Icon(
                      trailingIcon,
                      color: AppTheme.primaryTeal.withValues(alpha: 0.65),
                      size: 22,
                    ),
                  ],
                ],
              ),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
