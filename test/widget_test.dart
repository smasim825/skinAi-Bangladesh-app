import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/chat/presentation/ask_ai_screen.dart';
import 'package:skinai_bangladesh/features/home/presentation/home_screen.dart';
import 'package:skinai_bangladesh/features/insights/presentation/insights_screen.dart';
import 'package:skinai_bangladesh/features/more/presentation/more_screen.dart';
import 'package:skinai_bangladesh/features/screening/presentation/capture_screen.dart';
import 'package:skinai_bangladesh/features/screening/presentation/voice_input_screen.dart';

void main() {
  testWidgets('HomeScreen renders mockup layout and CTAs', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    expect(find.byType(Image), findsAtLeastNWidgets(2));
    expect(find.text('Start Skin Screening'), findsOneWidget);
    expect(find.text('Explore Skin Guide'), findsOneWidget);
    expect(find.text('Voice Input'), findsOneWidget);
    expect(find.text('Doctor Referral'), findsOneWidget);
    expect(find.text('Health Insights'), findsOneWidget);
    expect(find.text('Offline Support'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Common Skin Conditions'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Common Skin Conditions'), findsOneWidget);

    expect(AppTheme.colorForTier(0), AppTheme.tierHealthy);
    expect(S.pick(AppLanguage.bn, en: 'Home', bn: 'হোম'), 'হোম');
  });

  testWidgets('VoiceInputScreen renders Step 1 of 3 UI', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: VoiceInputScreen(),
        ),
      ),
    );

    expect(find.text('Step 1 of 3: Voice Input'), findsOneWidget);
    expect(find.text('Tap to Speak'), findsOneWidget);
    expect(find.text('Bengali (বাংলা)'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Next: Photo & Details'), findsOneWidget);
  });

  testWidgets('AskAiScreen renders bilingual welcome and quick prompts',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AskAiScreen(),
        ),
      ),
    );

    expect(find.text('Ask AI (বাংলা/EN)'), findsOneWidget);
    expect(find.text('চিকিৎসা করণীয় কী?'), findsOneWidget);
    expect(find.text('What is Tinea?'), findsOneWidget);
  });

  testWidgets('CaptureScreen renders 3-step wizard matching website',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: CaptureScreen(),
        ),
      ),
    );

    expect(find.text('Patient Data'), findsOneWidget);
    expect(find.text('Skin Photo'), findsOneWidget);
    expect(find.text('Continue to Patient Data'), findsOneWidget);
  });

  testWidgets('MoreScreen renders DocTime, Phase 2, and Impact tabs',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MoreScreen(),
        ),
      ),
    );

    expect(find.text('DocTime'), findsOneWidget);
    expect(find.text('Phase 2'), findsOneWidget);
    expect(find.text('Impact'), findsOneWidget);
  });

  testWidgets('InsightsScreen renders Bangladesh prevalence map and prevention',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: InsightsScreen(showTileLayer: false),
        ),
      ),
    );

    expect(find.text('Bangladesh Skin Disease Prevalence'), findsOneWidget);
    expect(find.text('CHATTOGRAM'), findsOneWidget);
  });
}
