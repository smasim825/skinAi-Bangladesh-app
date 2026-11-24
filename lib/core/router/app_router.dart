import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/widgets/animated_floating_bottom_nav.dart';
import 'package:skinai_bangladesh/features/chat/presentation/ask_ai_screen.dart';
import 'package:skinai_bangladesh/features/history/presentation/history_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/about_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/health_info_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/home_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/how_it_works_screen.dart';
import 'package:skinai_bangladesh/features/hospitals/presentation/hospitals_screen.dart';
import 'package:skinai_bangladesh/features/insights/presentation/insights_screen.dart';
import 'package:skinai_bangladesh/features/more/presentation/more_screen.dart';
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
            path: '/screen/capture',
            builder: (context, state) => const CaptureScreen(),
          ),
          GoRoute(
            path: '/ask-ai',
            builder: (context, state) => const AskAiScreen(),
          ),
          GoRoute(
            path: '/insights',
            builder: (context, state) => const InsightsScreen(),
          ),
          GoRoute(
            path: '/more',
            builder: (context, state) => const MoreScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/hospitals',
        builder: (context, state) => const HospitalsScreen(),
      ),
      GoRoute(
        path: '/screen/voice',
        builder: (context, state) => const VoiceInputScreen(),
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
    if (location.startsWith('/screen/capture')) return 1;
    if (location.startsWith('/ask-ai')) return 2;
    if (location.startsWith('/insights')) return 3;
    if (location.startsWith('/more')) return 4;
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final location = GoRouterState.of(context).matchedLocation;
    final idx = _selectedIndex(location);

    final destinations = [
      FloatingNavDestination(
        label: S.pick(lang, en: 'Home', bn: 'হোম'),
        icon: Icons.home_rounded,
      ),
      FloatingNavDestination(
        label: S.pick(lang, en: 'Scan', bn: 'স্ক্যান'),
        icon: Icons.center_focus_strong_rounded,
      ),
      FloatingNavDestination(
        label: S.pick(lang, en: 'Ask AI', bn: 'এআই চ্যাট'),
        icon: Icons.chat_bubble_rounded,
      ),
      FloatingNavDestination(
        label: S.pick(lang, en: 'Insights', bn: 'মানচিত্র'),
        icon: Icons.map_outlined,
      ),
      FloatingNavDestination(
        label: S.pick(lang, en: 'More', bn: 'আরও'),
        icon: Icons.more_horiz_rounded,
      ),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 76),
              child: child,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedFloatingBottomNav(
              currentIndex: idx,
              destinations: destinations,
              onSelected: (index) {
                switch (index) {
                  case 0:
                    context.go('/home');
                    break;
                  case 1:
                    context.go('/screen/capture');
                    break;
                  case 2:
                    context.go('/ask-ai');
                    break;
                  case 3:
                    context.go('/insights');
                    break;
                  case 4:
                    context.go('/more');
                    break;
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
