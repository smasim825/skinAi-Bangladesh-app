import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            // Top Bar: Logo | বাং/EN | Profile
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      'assets/images/logo_horizontal.png',
                      height: 36,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/logo_icon.png',
                            height: 32,
                            width: 32,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'SkinAI Bangladesh',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // বাং / EN Toggle Pill
                InkWell(
                  onTap: () => ref.read(languageProvider.notifier).toggle(),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Text(
                      'বাং / EN',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Profile Button
                InkWell(
                  onTap: () => context.push('/profile'),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceAlt,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      size: 20,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Hero Card with website hero_skin.jpg + scan reticle overlay
            GestureDetector(
              onTap: () => context.go('/screen/capture'),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  height: 156,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppTheme.borderLight),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/hero_skin.jpg',
                        fit: BoxFit.cover,
                        alignment: Alignment.centerRight,
                      ),
                      // Soft left-to-right gradient for crisp text contrast
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            stops: const [0.0, 0.45, 0.85, 1.0],
                            colors: [
                              const Color(0xFFF3F6F5),
                              const Color(0xFFF3F6F5).withValues(alpha: 0.92),
                              const Color(0xFFF3F6F5).withValues(alpha: 0.18),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppTheme.primaryTeal
                                            .withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Text(
                                      S.pick(
                                        lang,
                                        en: 'AI Screening & Triage',
                                        bn: 'এআই স্ক্রিনিং ও ট্রায়াজ',
                                      ),
                                      style: const TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryTeal,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text.rich(
                                    TextSpan(
                                      style: const TextStyle(
                                        fontSize: 18.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                        color: AppTheme.textPrimary,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: S.pick(
                                            lang,
                                            en: 'AI Skin Screening.\nFind the ',
                                            bn: 'এআই ত্বক স্ক্রিনিং।\nসঠিক ',
                                          ),
                                        ),
                                        TextSpan(
                                          text: S.pick(
                                            lang,
                                            en: 'Right Care',
                                            bn: 'চিকিৎসা নিন',
                                          ),
                                          style: const TextStyle(
                                            color: AppTheme.primaryTeal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    S.pick(
                                      lang,
                                      en: 'Early screening & guidance.',
                                      bn: 'প্রাথমিক স্ক্রিনিং ও পরামর্শ।',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Center(
                                child: Container(
                                  width: 76,
                                  height: 76,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      width: 1.8,
                                    ),
                                  ),
                                ),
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
            const SizedBox(height: 12),

            // Primary CTA: Start Skin Screening -> (activates Scan tab)
            ElevatedButton(
              onPressed: () => context.go('/screen/capture'),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Start Skin Screening',
                      bn: 'স্কিন স্ক্রিনিং শুরু করুন',
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 19),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Secondary CTA: Explore Skin Guide
            OutlinedButton.icon(
              onPressed: () => context.push('/health-info'),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.textPrimary,
                side: const BorderSide(color: AppTheme.borderLight),
              ),
              icon: const Icon(
                Icons.menu_book_rounded,
                size: 19,
                color: AppTheme.primaryTeal,
              ),
              label: Text(
                S.pick(
                  lang,
                  en: 'Explore Skin Guide',
                  bn: 'চর্মরোগ গাইড দেখুন',
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Trust Badges Row matching website hero
            Wrap(
              spacing: 14,
              runSpacing: 6,
              alignment: WrapAlignment.center,
              children: [
                _TrustBadge(
                  icon: Icons.check_circle_outline_rounded,
                  label: S.pick(lang, en: 'Works offline', bn: 'অফলাইন'),
                ),
                _TrustBadge(
                  icon: Icons.translate_rounded,
                  label: S.pick(lang, en: 'Bangla & English', bn: 'বাংলা ও ইংরেজি'),
                ),
                _TrustBadge(
                  icon: Icons.assignment_ind_outlined,
                  label: S.pick(lang, en: 'Doctor referral', bn: 'ডাক্তার রেফারেল'),
                ),
                _TrustBadge(
                  icon: Icons.verified_user_outlined,
                  label: S.pick(lang, en: 'Secure & Private', bn: 'নিরাপদ'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2x2 Feature Grid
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
                  title: S.pick(
                    lang,
                    en: 'Doctor Referral',
                    bn: 'ডাক্তার রেফারেল',
                  ),
                  onTap: () => context.push('/history'),
                ),
                _FeatureTile(
                  icon: Icons.insights_rounded,
                  title:
                      S.pick(lang, en: 'Health Insights', bn: 'স্বাস্থ্য তথ্য'),
                  onTap: () => context.push('/health-info'),
                ),
                _FeatureTile(
                  icon: Icons.cloud_off_outlined,
                  title:
                      S.pick(lang, en: 'Offline Support', bn: 'অফলাইন সহায়তা'),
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

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.primaryTeal),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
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
