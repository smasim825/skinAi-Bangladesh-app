import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/onboarding/data/onboarding_preferences.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _checking = true;
  HealthStatus? _health;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    setState(() {
      _checking = true;
      _errorMsg = null;
    });

    final lang = ref.read(languageProvider);

    try {
      final health = await ref.read(screeningRepositoryProvider).checkHealth();
      if (!mounted) return;
      setState(() {
        _health = health;
        _checking = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      await _navigateNext();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _errorMsg = lang == AppLanguage.bn ? e.messageBn : e.messageEn;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _errorMsg = S.pick(
          lang,
          en: 'Unable to reach SkinAI cloud server.',
          bn: 'SkinAI ক্লাউড সার্ভারের সাথে সংযোগ করা যাচ্ছে না।',
        );
      });
    }
  }

  Future<void> _navigateNext() async {
    final completed = await ref.read(onboardingCompletedProvider.future);
    if (!mounted) return;
    if (completed) {
      context.go('/home');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0A5C5B),
              AppTheme.primaryTeal,
              AppTheme.primaryBlue,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  width: 100,
                  height: 100,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logo_icon.png',
                    fit: BoxFit.contain,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'SkinAI Bangladesh',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  S.pick(
                    lang,
                    en: 'AI-Assisted Skin Condition Screening',
                    bn: 'এআই-সহায়তায় চর্মরোগের প্রাথমিক স্ক্রিনিং',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                if (_checking) ...[
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.8,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    S.pick(
                      lang,
                      en: 'Checking cloud AI server...',
                      bn: 'ক্লাউড এআই সার্ভার যাচাই করা হচ্ছে...',
                    ),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                ] else if (_health != null) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        _health!.modelLoaded
                            ? S.pick(
                                lang,
                                en: 'Cloud AI model ready',
                                bn: 'ক্লাউড এআই মডেল প্রস্তুত',
                              )
                            : S.pick(
                                lang,
                                en: 'Connected (AI model warming up)',
                                bn: 'সংযুক্ত (এআই মডেল প্রস্তুত হচ্ছে)',
                              ),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ] else if (_errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _errorMsg!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _initApp,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white),
                                  minimumSize: const Size.fromHeight(42),
                                ),
                                child: Text(
                                  S.pick(lang, en: 'Retry', bn: 'আবার চেষ্টা'),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: _navigateNext,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppTheme.primaryTeal,
                                  minimumSize: const Size.fromHeight(42),
                                ),
                                child: Text(
                                  S.pick(
                                    lang,
                                    en: 'Continue',
                                    bn: 'এগিয়ে যান',
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 36),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
