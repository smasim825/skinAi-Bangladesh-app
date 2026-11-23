import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';
import 'package:skinai_bangladesh/core/widgets/status_badge.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_history_store.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final history = ref.watch(screeningHistoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SkinAI Bangladesh'),
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(languageProvider.notifier).toggle(),
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(lang == AppLanguage.en ? 'বাংলা' : 'EN'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Hero Screening Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.primaryTeal, AppTheme.primaryBlue],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.pick(
                    lang,
                    en: 'Welcome to SkinAI',
                    bn: 'SkinAI বাংলাদেশে স্বাগতম',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  S.pick(
                    lang,
                    en: 'Check a Skin Condition in Seconds',
                    bn: 'কয়েক সেকেন্ডে ত্বকের অবস্থা পরীক্ষা করুন',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  S.pick(
                    lang,
                    en: 'Upload or capture a clear photo for cloud AI screening across 7 common skin conditions.',
                    bn: '৭টি সাধারণ চর্মরোগের প্রাথমিক ক্লাউড এআই স্ক্রিনিংয়ের জন্য একটি পরিষ্কার ছবি দিন।',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: () => context.push('/screen/capture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryTeal,
                  ),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: Text(
                    S.pick(
                      lang,
                      en: 'Start Skin Screening',
                      bn: 'স্কিন স্ক্রিনিং শুরু করুন',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          MedicalDisclaimerBanner(lang: lang, compact: true),
          const SizedBox(height: 22),

          // Quick Access Grid
          Text(
            S.pick(lang, en: 'Quick Access', bn: 'দ্রুত সেবা'),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              _QuickActionCard(
                icon: Icons.help_outline_rounded,
                color: AppTheme.primaryTeal,
                title: S.pick(lang, en: 'How It Works', bn: 'কীভাবে কাজ করে'),
                subtitle: S.pick(
                  lang,
                  en: '3-step AI triage',
                  bn: '৩ ধাপে এআই স্ক্রিনিং',
                ),
                onTap: () => context.push('/how-it-works'),
              ),
              _QuickActionCard(
                icon: Icons.local_hospital_outlined,
                color: const Color(0xFFC53030),
                title: S.pick(
                  lang,
                  en: 'Nearby Hospitals',
                  bn: 'নিকটস্থ হাসপাতাল',
                ),
                subtitle: S.pick(
                  lang,
                  en: 'Find care centers',
                  bn: 'স্বাস্থ্যকেন্দ্র খুঁজুন',
                ),
                onTap: () => context.go('/hospitals'),
              ),
              _QuickActionCard(
                icon: Icons.menu_book_rounded,
                color: AppTheme.primaryBlue,
                title: S.pick(
                  lang,
                  en: 'Health Info',
                  bn: 'স্বাস্থ্য তথ্য',
                ),
                subtitle: S.pick(
                  lang,
                  en: '7 skin conditions',
                  bn: '৭টি চর্মরোগ পরিচিতি',
                ),
                onTap: () => context.push('/health-info'),
              ),
              _QuickActionCard(
                icon: Icons.info_outline_rounded,
                color: const Color(0xFF4A5568),
                title: S.pick(
                  lang,
                  en: 'About SkinAI',
                  bn: 'SkinAI সম্পর্কে',
                ),
                subtitle: S.pick(
                  lang,
                  en: 'Model & privacy',
                  bn: 'মডেল ও গোপনীয়তা',
                ),
                onTap: () => context.push('/about'),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Screenings Preview
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                S.pick(
                  lang,
                  en: 'Recent Screenings',
                  bn: 'সাম্প্রতিক স্ক্রিনিং',
                ),
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (history.isNotEmpty)
                TextButton(
                  onPressed: () => context.go('/history'),
                  child: Text(S.pick(lang, en: 'See all', bn: 'সব দেখুন')),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppTheme.textSecondary,
                      size: 28,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        S.pick(
                          lang,
                          en: 'No screenings yet. Tap "Start Skin Screening" above to begin.',
                          bn: 'এখনো কোনো স্ক্রিনিং হয়নি। শুরু করতে উপরের বোতামে ট্যাপ করুন।',
                        ),
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            ...history.take(3).map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        title: Text(
                          lang == AppLanguage.bn
                              ? item.diseaseBn
                              : item.displayDiseaseEn,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          DateFormat('dd MMM yyyy, hh:mm a')
                              .format(item.createdAt.toLocal()),
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        trailing: StatusBadge(
                          label: item.urgencyLabel,
                          color: AppTheme.colorForTier(item.tier),
                        ),
                        onTap: () =>
                            context.push('/history/${item.localId}', extra: item),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
