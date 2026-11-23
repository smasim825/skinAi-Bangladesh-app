import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/app.dart';
import 'package:skinai_bangladesh/core/widgets/mobile_preview_wrapper.dart';

void main() {
  runMobilePreview(
    app: const ProviderScope(
      child: SkinAiApp(),
    ),
  );
}
