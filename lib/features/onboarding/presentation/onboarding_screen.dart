import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/onboarding/data/onboarding_preferences.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  bool _consentAccepted = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await OnboardingPreferences.markCompleted();
    if (!mounted) return;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SkinAI Bangladesh'),
        actions: [
          TextButton.icon(
            onPressed: () => ref.read(languageProvider.notifier).toggle(),
            icon: const Icon(Icons.translate_rounded, size: 18),
            label: Text(lang == AppLanguage.en ? 'বাংলা' : 'English'),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _pageIndex = i),
                children: [
                  _WelcomeLanguageSlide(
                    lang: lang,
                    onSelectLanguage: (selected) => ref
                        .read(languageProvider.notifier)
                        .setLanguage(selected),
                  ),
                  _OnboardingSlide(
                    icon: Icons.cloud_upload_outlined,
                    title: S.pick(
                      lang,
                      en: 'How Cloud AI Screening Works',
                      bn: 'ক্লাউড এআই স্ক্রিনিং কীভাবে কাজ করে',
                    ),
                    body: S.pick(
                      lang,
                      en: '1. Take or choose a clear photo.\n2. Our cloud server analyzes 7 common skin conditions plus normal skin.\n3. You receive a triage urgency level and recommended next steps.',
                      bn: '১. পরিষ্কার ও আলোযুক্ত ছবি তুলুন বা নির্বাচন করুন।\n২. আমাদের ক্লাউড সার্ভার ৭টি সাধারণ চর্মরোগ ও স্বাভাবিক ত্বক বিশ্লেষণ করে।\n৩. আপনি জরুরি মাত্রা ও পরবর্তী করণীয় জানতে পারবেন।',
                    ),
                  ),
                  _ConsentSlide(
                    lang: lang,
                    consentAccepted: _consentAccepted,
                    onChanged: (val) =>
                        setState(() => _consentAccepted = val ?? false),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _pageIndex == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _pageIndex == index
                              ? AppTheme.primaryTeal
                              : AppTheme.borderLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (_pageIndex < 2)
                    ElevatedButton(
                      onPressed: () {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOut,
                        );
                      },
                      child: Text(S.pick(lang, en: 'Next', bn: 'পরবর্তী')),
                    )
                  else
                    ElevatedButton(
                      onPressed: _consentAccepted ? _finishOnboarding : null,
                      child: Text(
                        S.pick(
                          lang,
                          en: 'I Understand & Continue',
                          bn: 'আমি বুঝতে পেরেছি ও এগিয়ে যান',
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelcomeLanguageSlide extends StatelessWidget {
  const _WelcomeLanguageSlide({
    required this.lang,
    required this.onSelectLanguage,
  });

  final AppLanguage lang;
  final ValueChanged<AppLanguage> onSelectLanguage;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppTheme.softTealBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.medical_services_outlined,
              size: 44,
              color: AppTheme.primaryTeal,
            ),
          ),
          const SizedBox(height: 24),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              S.pick(
                lang,
                en: 'Easy Skin Check',
                bn: 'সহজ ত্বক পরীক্ষা',
              ),
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            S.pick(
              lang,
              en: 'Take a photo of your skin issue to get quick, initial advice. Your photo stays completely safe.',
              bn: 'আপনার ত্বকের সমস্যার ছবি তুলে সহজেই প্রাথমিক পরামর্শ নিন। আপনার ছবি সম্পূর্ণ নিরাপদ থাকবে।',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.55,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            S.pick(
              lang,
              en: 'Choose your preferred language',
              bn: 'আপনার পছন্দের ভাষা নির্বাচন করুন',
            ),
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _LangChoiceCard(
                  title: 'বাংলা',
                  subtitle: 'Bengali',
                  selected: lang == AppLanguage.bn,
                  onTap: () => onSelectLanguage(AppLanguage.bn),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _LangChoiceCard(
                  title: 'English',
                  subtitle: 'ইংরেজি',
                  selected: lang == AppLanguage.en,
                  onTap: () => onSelectLanguage(AppLanguage.en),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LangChoiceCard extends StatelessWidget {
  const _LangChoiceCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? AppTheme.softTealBg : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.primaryTeal : AppTheme.borderLight,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: selected ? AppTheme.primaryTeal : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: AppTheme.softTealBg,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Icon(icon, size: 46, color: AppTheme.primaryTeal),
          ),
          const SizedBox(height: 28),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.55,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentSlide extends StatelessWidget {
  const _ConsentSlide({
    required this.lang,
    required this.consentAccepted,
    required this.onChanged,
  });

  final AppLanguage lang;
  final bool consentAccepted;
  final ValueChanged<bool?> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Center(
            child: Icon(
              Icons.verified_user_outlined,
              size: 56,
              color: AppTheme.primaryTeal,
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                S.pick(
                  lang,
                  en: 'Medical Disclaimer & Privacy',
                  bn: 'চিকিৎসা সতর্কতা ও গোপনীয়তা',
                ),
                maxLines: 1,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _NoticeCard(
            icon: Icons.warning_amber_rounded,
            color: const Color(0xFFB7791F),
            title: S.pick(
              lang,
              en: 'Not a Medical Diagnosis',
              bn: 'চিকিৎসা নির্ণয় নয়',
            ),
            description: S.pick(
              lang,
              en: 'SkinAI provides preliminary AI-based screening information only. It cannot replace a qualified doctor. Seek urgent medical care if symptoms worsen.',
              bn: 'SkinAI শুধুমাত্র প্রাথমিক এআই স্ক্রিনিং তথ্য দেয়। এটি কখনোই চিকিৎসকের বিকল্প নয়। লক্ষণ খারাপ হলে দ্রুত হাসপাতালে যান।',
            ),
          ),
          const SizedBox(height: 12),
          _NoticeCard(
            icon: Icons.lock_outline_rounded,
            color: AppTheme.primaryTeal,
            title: S.pick(
              lang,
              en: 'Privacy & Image Handling',
              bn: 'গোপনীয়তা ও ছবির সুরক্ষা',
            ),
            description: S.pick(
              lang,
              en: 'Photos are sent securely over HTTPS to our cloud server for AI analysis. By default, images are not stored after inference unless you explicitly opt in for doctor review (7-day auto-delete, EXIF stripped). Raw images are never saved in your app history.',
              bn: 'ছবিগুলো HTTPS-এর মাধ্যমে নিরাপদে ক্লাউড সার্ভারে পাঠানো হয়। আপনি ডাক্তারের পর্যালোচনার জন্য সম্মতি না দিলে ছবি সংরক্ষণ করা হয় না। আপনার অ্যাপের হিস্ট্রিতে কোনো মূল ছবি সংরক্ষিত থাকে না।',
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: CheckboxListTile(
              value: consentAccepted,
              onChanged: onChanged,
              activeColor: AppTheme.primaryTeal,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                S.pick(
                  lang,
                  en: 'I understand that this is a preliminary screening tool (not a medical diagnosis) and consent to secure cloud image processing.',
                  bn: 'আমি বুঝতে পেরেছি এটি একটি প্রাথমিক স্ক্রিনিং টুল (চূড়ান্ত রোগ নির্ণয় নয়) এবং নিরাপদ ক্লাউড এআই বিশ্লেষণে সম্মতি দিচ্ছি।',
                ),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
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
    );
  }
}
