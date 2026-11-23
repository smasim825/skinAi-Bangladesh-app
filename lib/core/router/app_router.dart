import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/chat/presentation/ask_ai_screen.dart';
import 'package:skinai_bangladesh/features/history/presentation/history_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/about_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/health_info_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/home_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/how_it_works_screen.dart';
import 'package:skinai_bangladesh/features/hospitals/presentation/hospitals_screen.dart';
import 'package:skinai_bangladesh/features/onboarding/presentation/onboarding_screen.dart';
import 'package:skinai_bangladesh/features/profile/presentation/profile_screen.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';
import 'package:skinai_bangladesh/features/screening/presentation/capture_screen.dart';
import 'package:skinai_bangladesh/features/screening/presentation/processing_screen.dart';
import 'package:skinai_bangladesh/features/screening/presentation/result_screen.dart';
import 'package:skinai_bangladesh/features/screening/presentation/voice_input_screen.dart';
import 'package:skinai_bangladesh/features/splash/presentation/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => _MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/ask-ai',
            builder: (context, state) => const AskAiScreen(),
          ),
          GoRoute(
            path: '/hospitals',
            builder: (context, state) => const HospitalsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/screen/voice',
        builder: (context, state) => const VoiceInputScreen(),
      ),
      GoRoute(
        path: '/screen/capture',
        builder: (context, state) => const CaptureScreen(),
      ),
      GoRoute(
        path: '/screen/processing',
        builder: (context, state) => const ProcessingScreen(),
      ),
      GoRoute(
        path: '/screen/result',
        builder: (context, state) => const ResultScreen(),
      ),
      GoRoute(
        path: '/history',
        builder: (context, state) => const HistoryScreen(),
      ),
      GoRoute(
        path: '/history/:id',
        builder: (context, state) {
          final item = state.extra is ScreeningResult
              ? state.extra as ScreeningResult
              : null;
          return ResultScreen(overrideResult: item);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/how-it-works',
        builder: (context, state) => const HowItWorksScreen(),
      ),
      GoRoute(
        path: '/health-info',
        builder: (context, state) => const HealthInfoScreen(),
      ),
      GoRoute(
        path: '/about',
        builder: (context, state) => const AboutScreen(),
      ),
    ],
  );
});

class _MainShell extends ConsumerWidget {
  const _MainShell({required this.child});

  final Widget child;

  int _selectedIndex(String location) {
    if (location.startsWith('/ask-ai')) return 2;
    if (location.startsWith('/hospitals')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _selectedIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: AppTheme.borderLight)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              children: [
                _NavTabItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: S.pick(lang, en: 'Home', bn: 'হোম'),
                  selected: idx == 0,
                  onTap: () => context.go('/home'),
                ),
                Expanded(
                  child: Center(
                    heightFactor: 1.0,
                    child: Material(
                      color: AppTheme.primaryTeal,
                      borderRadius: BorderRadius.circular(16),
                      elevation: 2,
                      shadowColor: AppTheme.primaryTeal.withValues(alpha: 0.35),
                      child: InkWell(
                        onTap: () => context.push('/screen/capture'),
                        borderRadius: BorderRadius.circular(16),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.center_focus_strong_rounded,
                                color: Colors.white,
                                size: 19,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                S.pick(lang, en: 'Scan', bn: 'স্ক্যান'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                _NavTabItem(
                  icon: Icons.chat_bubble_outline_rounded,
                  activeIcon: Icons.chat_bubble_rounded,
                  label: S.pick(lang, en: 'Ask AI', bn: 'এআই চ্যাট'),
                  selected: idx == 2,
                  onTap: () => context.go('/ask-ai'),
                ),
                _NavTabItem(
                  icon: Icons.medical_services_outlined,
                  activeIcon: Icons.medical_services_rounded,
                  label: S.pick(lang, en: 'Doctors', bn: 'ডাক্তার'),
                  selected: idx == 3,
                  onTap: () => context.go('/hospitals'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? AppTheme.softTealBg : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                selected ? activeIcon : icon,
                size: 22,
                color: selected ? AppTheme.primaryTeal : AppTheme.textSecondary,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color:
                      selected ? AppTheme.primaryTeal : AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
