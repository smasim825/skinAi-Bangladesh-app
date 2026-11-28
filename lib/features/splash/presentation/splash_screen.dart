import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/smooth_entrance.dart';
import 'package:skinai_bangladesh/features/onboarding/data/onboarding_preferences.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

/// Splash screen featuring the multi-phase starting entrance animation adapted
/// from StudentOS:
/// 1. Icon scales & fades in at center (easeOutBack)
/// 2. Icon shifts left as "SkinAI Bangladesh" slides in from the left
/// 3. Combined emblem glides upward as status & cloud check fade in below
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late final Animation<double> _iconFadeAnim;
  late final Animation<double> _iconScaleAnim;
  late final Animation<double> _iconShiftToLeftAnim;
  late final Animation<double> _textFadeAnim;
  late final Animation<double> _textSlideInAnim;
  late final Animation<double> _logoShiftUpAnim;
  late final Animation<double> _statusFadeSlideAnim;

  bool _checking = true;
  HealthStatus? _health;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _iconFadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.00, 0.22, curve: Curves.easeOut),
    );
    _iconScaleAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.00, 0.32, curve: Curves.easeOutBack),
    );
    _iconShiftToLeftAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.30, 0.58, curve: Curves.easeInOutCubicEmphasized),
    );
    _textFadeAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.34, 0.56, curve: Curves.easeOut),
    );
    _textSlideInAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.30, 0.58, curve: Curves.easeOutCubic),
    );
    _logoShiftUpAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.64, 0.92, curve: Curves.easeInOutCubicEmphasized),
    );
    _statusFadeSlideAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.72, 1.00, curve: Curves.easeOutCubic),
    );

    _animController.forward();
    _initApp();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _initApp() async {
    setState(() {
      _checking = true;
      _errorMsg = null;
    });

    final lang = ref.read(languageProvider);

    try {
      final results = await Future.wait([
        ref.read(screeningRepositoryProvider).checkHealth(),
        Future<void>.delayed(const Duration(milliseconds: 2450)),
      ]);
      final health = results[0] as HealthStatus;
      if (!mounted) return;
      setState(() {
        _health = health;
        _checking = false;
      });
      await Future<void>.delayed(const Duration(milliseconds: 450));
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
          en: 'Unable to connect right now. Please check your internet connection.',
          bn: 'এই মুহূর্তে সংযোগ করা যাচ্ছে না। আপনার ইন্টারনেট সংযোগ দেখুন।',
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
              AppTheme.primaryTealDark,
              AppTheme.primaryTeal,
              Color(0xFF0A4D44),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: AnimatedBuilder(
              animation: _animController,
              builder: (context, _) {
                final iconOffsetX = -68.0 * _iconShiftToLeftAnim.value;
                final logoOffsetY = -28.0 * _logoShiftUpAnim.value;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    Transform.translate(
                      offset: Offset(0, logoOffsetY),
                      child: SizedBox(
                        height: 110,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Icon scales in at center then shifts left
                            Transform.translate(
                              offset: Offset(iconOffsetX, 0),
                              child: Opacity(
                                opacity: _iconFadeAnim.value.clamp(0.0, 1.0),
                                child: Transform.scale(
                                  scale: _iconScaleAnim.value,
                                  child: Container(
                                    width: 78,
                                    height: 78,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.18),
                                          blurRadius: 18,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.asset(
                                        'assets/images/app_logo.png',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            // Title slides in beside the icon
                            Transform.translate(
                              offset: Offset(
                                48.0 + (26.0 * (1 - _textSlideInAnim.value)),
                                0,
                              ),
                              child: Opacity(
                                opacity: _textFadeAnim.value.clamp(0.0, 1.0),
                                child: const Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SkinAI',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.5,
                                        height: 1.05,
                                      ),
                                    ),
                                    Text(
                                      'BANGLADESH',
                                      style: TextStyle(
                                        color: Color(0xFFB2DFDB),
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 2.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SmoothEntrance(
                      delay: const Duration(milliseconds: 900),
                      child: Text(
                        S.pick(
                          lang,
                          en: 'AI-Assisted Skin Condition Screening',
                          bn: 'এআই-সহায়তায় চর্মরোগের প্রাথমিক স্ক্রিনিং',
                        ),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Opacity(
                      opacity: _statusFadeSlideAnim.value.clamp(0.0, 1.0),
                      child: Transform.translate(
                        offset: Offset(
                          0,
                          18 * (1 - _statusFadeSlideAnim.value),
                        ),
                        child: _buildStatusSection(lang),
                      ),
                    ),
                    const SizedBox(height: 36),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusSection(AppLanguage lang) {
    if (_checking) {
      return Column(
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.6,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            S.pick(
              lang,
              en: 'Preparing SkinAI...',
              bn: 'SkinAI প্রস্তুত হচ্ছে...',
            ),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13,
            ),
          ),
        ],
      );
    }

    if (_health != null) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
          const SizedBox(width: 8),
          Text(
            _health!.modelLoaded
                ? S.pick(
                    lang,
                    en: 'SkinAI is ready',
                    bn: 'SkinAI প্রস্তুত',
                  )
                : S.pick(
                    lang,
                    en: 'Getting AI ready...',
                    bn: 'এআই প্রস্তুত হচ্ছে...',
                  ),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    if (_errorMsg != null) {
      return Container(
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
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _initApp,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      minimumSize: const Size.fromHeight(42),
                    ),
                    child: Text(S.pick(lang, en: 'Retry', bn: 'আবার চেষ্টা')),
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
                    child: Text(S.pick(lang, en: 'Continue', bn: 'এগিয়ে যান')),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
