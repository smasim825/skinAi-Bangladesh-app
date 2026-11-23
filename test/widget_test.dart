import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('HomeScreen renders primary CTA and quick actions',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    expect(find.text('SkinAI Bangladesh'), findsOneWidget);
    expect(find.text('Start Skin Screening'), findsOneWidget);
    expect(find.text('How It Works'), findsOneWidget);
    expect(find.text('Nearby Hospitals'), findsOneWidget);
    expect(find.text('Health Info'), findsOneWidget);
    expect(find.text('About SkinAI'), findsOneWidget);

    expect(AppTheme.colorForTier(0), AppTheme.tierHealthy);
    expect(S.pick(AppLanguage.bn, en: 'Home', bn: 'হোম'), 'হোম');
  });
}
