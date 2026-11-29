import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/services/offline/offline_model_manager.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';
import 'package:skinai_bangladesh/core/widgets/micro_interactions.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            // Top Bar: Logo | বাং/EN | Offline Download
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset(
                      'assets/images/SkinAI Bangladesh Tech Logo.png',
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/images/app_logo.png',
                            height: 38,
                            width: 38,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'SkinAI Bangladesh',
                            style: TextStyle(
                              fontSize: 17,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderLight),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0A09090B),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.language_rounded,
                          size: 15,
                          color: AppTheme.primaryTeal,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'বাং / EN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Offline Mode & Settings Button
                Consumer(
                  builder: (context, ref, _) {
                    final offline = ref.watch(offlineModelProvider);
                    return Tooltip(
                      message: S.pick(
                        lang,
                        en: 'Offline Mode & Settings',
                        bn: 'অফলাইন মোড ও সেটিংস',
                      ),
                      child: InkWell(
                        onTap: () => context.push('/profile'),
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedDownloadRing(
                          isDownloading: offline.isDownloading,
                          isDownloaded: offline.isDownloaded,
                          progress: offline.downloadProgress,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Hero Card: Full-bleed hero_skin.jpg background + left-aligned copy & CTA (NO gradients)
            GestureDetector(
              onTap: () => context.go('/screen/capture'),
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFFEDF7F2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.borderLight),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0C09090B),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                    BoxShadow(
                      color: Color(0x0509090B),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 222,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        left: 16,
                        right: -16,
                        child: Image.asset(
                          'assets/images/hero_skin.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 11,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.softTealBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppTheme.primaryTeal
                                            .withValues(alpha: 0.22),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          S.pick(
                                            lang,
                                            en: 'AI Screening & Triage',
                                            bn: 'এআই স্ক্রিনিং ও ট্রায়াজ',
                                          ),
                                          style: const TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: AppTheme.primaryTeal,
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        const Icon(
                                          Icons.auto_awesome,
                                          size: 10,
                                          color: AppTheme.primaryTeal,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text.rich(
                                    TextSpan(
                                      style: const TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        height: 1.15,
                                        letterSpacing: -0.3,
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
                                            en: 'Right Guidance',
                                            bn: 'পরামর্শ নিন',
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
                                      en: 'Early screening & next steps\nfor healthier skin.',
                                      bn: 'প্রাথমিক স্ক্রিনিং ও সঠিক দিকনির্দেশনা।\nসুস্থ ত্বকের জন্য।',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w500,
                                      height: 1.3,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Primary CTA inside Hero Card
                                  SizedBox(
                                    height: 36,
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          context.go('/screen/capture'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppTheme.primaryTeal,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            S.pick(
                                              lang,
                                              en: 'Start Skin Screening',
                                              bn: 'স্ক্রিনিং শুরু করুন',
                                            ),
                                            style: const TextStyle(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 15,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(flex: 9),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Secondary CTA: Crisp white Explore Skin Guide bar with chevron
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A09090B),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => context.push('/health-info'),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 22,
                          color: AppTheme.primaryTeal,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            S.pick(
                              lang,
                              en: 'Explore Skin Guide',
                              bn: 'চর্মরোগ গাইড দেখুন',
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          size: 22,
                          color: AppTheme.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2x2 Feature Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _FeatureTile(
                  icon: Icons.mic_none_rounded,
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
                  onTap: () => context.push('/profile'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Banglalink AppLink SMS Quick-Access Card
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8F2),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFFF37021).withValues(alpha: 0.25),
                ),
                image: const DecorationImage(
                  image: AssetImage('assets/images/sectionBanglalink.png'),
                  fit: BoxFit.cover,
                  alignment: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/banglalink-removebg-preview.png',
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color:
                              const Color(0xFFFDE6D2).withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Powered by  ',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Image.asset(
                              'assets/images/applink-removebg-preview.png',
                              height: 15,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    S.pick(
                      lang,
                      en: 'Banglalink SMS · 21213',
                      bn: 'বাংলালিংক এসএমএস · ২১২১৩',
                    ),
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    S.pick(
                      lang,
                      en: 'Get skin advice via SMS · ৳1/day',
                      bn: 'এসএমএসে ত্বকের পরামর্শ নিন · ৳১/দিন',
                    ),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 98),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.96),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 1),
                            decoration: BoxDecoration(
                              color:
                                  AppTheme.primaryTeal.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(
                              Icons.forum_outlined,
                              color: AppTheme.primaryTeal,
                              size: 13,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              S.pick(
                                lang,
                                en: '1. Activate: "START skinai" → 21213\n'
                                    '2. Confirm: Reply "A" → 21213\n'
                                    '3. Ask AI: "skinai <question>"',
                                bn: '১. চালু: "START skinai" → ২১২১৩\n'
                                    '২. নিশ্চিত: "A" লিখুন → ২১২১৩\n'
                                    '৩. প্রশ্ন: "skinai <প্রশ্ন>"',
                              ),
                              style: const TextStyle(
                                fontSize: 9.5,
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w500,
                                height: 1.38,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final uri =
                                  Uri.parse('sms:21213?body=START%20skinai');
                              await launchUrl(uri);
                            },
                            icon: const Icon(Icons.bolt_rounded, size: 16),
                            label: Text(
                              S.pick(
                                lang,
                                en: '1. Activate',
                                bn: '১. চালু করুন',
                              ),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.94),
                              foregroundColor: const Color(0xFFE05D10),
                              side: BorderSide(
                                color: const Color(0xFFF37021)
                                    .withValues(alpha: 0.55),
                              ),
                              minimumSize: const Size(0, 40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: FilledButton.icon(
                            onPressed: () async {
                              final uri = Uri.parse('sms:21213?body=skinai%20');
                              await launchUrl(uri);
                            },
                            icon: const Icon(Icons.send_rounded, size: 15),
                            label: Text(
                              S.pick(
                                lang,
                                en: '2. Ask Question',
                                bn: '২. প্রশ্ন করুন',
                              ),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFF37021),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 40),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Common Skin Conditions Horizontal Carousel
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 3.5,
                      height: 18,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryTeal,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      S.pick(
                        lang,
                        en: 'Common Skin Conditions',
                        bn: 'সাধারণ চর্মরোগসমূহ',
                      ),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () => context.push('/health-info'),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        S.pick(lang, en: 'View All', bn: 'সব দেখুন'),
                        style: const TextStyle(
                          color: AppTheme.primaryTeal,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: AppTheme.primaryTeal,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.none,
                itemCount: ConditionCatalog.all.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final c = ConditionCatalog.all[index];
                  return InkWell(
                    onTap: () => context.push('/health-info'),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 146,
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.borderLight),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A09090B),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          c.imageAsset != null
                              ? Image.asset(
                                  c.imageAsset!,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  color: AppTheme.softTealBg,
                                  child: const Icon(
                                    Icons.biotech_outlined,
                                    size: 28,
                                    color: AppTheme.primaryTeal,
                                  ),
                                ),
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.94),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  lang == AppLanguage.bn ? c.nameBn : c.nameEn,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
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
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderLight),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0B09090B),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
          BoxShadow(
            color: Color(0x0409090B),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(
                    color: AppTheme.softTealBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: AppTheme.primaryTeal, size: 30),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.1,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppTheme.textSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
