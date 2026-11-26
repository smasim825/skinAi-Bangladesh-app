import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/features/screening/domain/offline_triage_engine.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

final offlineScreeningServiceProvider = Provider<OfflineScreeningService>((ref) {
  return OfflineScreeningService();
});

/// Prepares image tensors and runs 3-signal triage for Offline Mode.
class OfflineScreeningService {
  Future<ScreeningResult> runOfflineScreening({
    required String modelPath,
    required Uint8List imageBytes,
    required List<String> redFlags,
    required String district,
  }) async {
    // Validate and preprocess the image into a 224x224 NCHW tensor.
    OfflineTriageEngine.preprocessImageToNchw(imageBytes);

    throw const ApiException(
      code: 'offline_runtime_unavailable',
      messageEn:
          'Offline AI pack is downloaded, but on-device inference requires a native model runtime build. Please switch to Online Mode to scan.',
      messageBn:
          'অফলাইন এআই প্যাক ডাউনলোড হয়েছে, তবে ডিভাইসে বিশ্লেষণের জন্য অনলাইন মোড ব্যবহার করুন।',
      retryable: false,
    );
  }
}
