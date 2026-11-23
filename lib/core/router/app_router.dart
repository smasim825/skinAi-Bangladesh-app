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
      bottomNavigationBar: NavigationBar(
        selectedIndex: idx,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.push('/screen/capture');
              break;
            case 2:
              context.go('/ask-ai');
              break;
            case 3:
              context.go('/hospitals');
              break;
          }
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: S.pick(lang, en: 'Home', bn: 'হোম'),
          ),
          NavigationDestination(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppTheme.softTealBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryTeal.withValues(alpha: 0.3),
                ),
              ),
              child: const Icon(
                Icons.qr_code_scanner_rounded,
                color: AppTheme.primaryTeal,
                size: 20,
              ),
            ),
            label: S.pick(lang, en: 'Scan', bn: 'স্ক্যান'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: S.pick(lang, en: 'Ask AI', bn: 'এআই চ্যাট'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.medical_services_outlined),
            selectedIcon: const Icon(Icons.medical_services_rounded),
            label: S.pick(lang, en: 'Doctors', bn: 'ডাক্তার'),
          ),
        ],
      ),
    );
  }
}
