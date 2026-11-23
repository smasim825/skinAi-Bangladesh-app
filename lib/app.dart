import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/router/app_router.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class SkinAiApp extends ConsumerWidget {
  const SkinAiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'SkinAI Bangladesh',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: router,
    );
  }
}
