import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

/// Wraps the app in [DevicePreview] when running on Flutter Web (`flutter run -d chrome`),
/// while running natively with zero overhead on Android/iOS.
void runMobilePreview({
  required Widget app,
  bool enabledOnWebOnly = true,
  DeviceInfo? defaultDevice,
}) {
  WidgetsFlutterBinding.ensureInitialized();

  final bool shouldEnable = enabledOnWebOnly ? kIsWeb : true;

  runApp(
    DevicePreview(
      enabled: shouldEnable,
      defaultDevice: defaultDevice ?? Devices.android.samsungGalaxyS20,
      builder: (context) => app,
    ),
  );
}
