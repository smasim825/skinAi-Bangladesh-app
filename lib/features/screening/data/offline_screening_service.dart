import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/features/screening/domain/offline_triage_engine.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

final offlineScreeningServiceProvider = Provider<OfflineScreeningService>((ref) {
  return OfflineScreeningService();
});

/// Runs on-device BD-SkinNet inference via a lightweight native platform channel
/// (Apple CoreML on iOS).
class OfflineScreeningService {
  static const _channel = MethodChannel('com.skinaibangladesh/offline_ai');

  Future<ScreeningResult> runOfflineScreening({
    required String modelPath,
    required Uint8List imageBytes,
    required List<String> redFlags,
    required String district,
  }) async {
    if (kIsWeb) {
      throw const ApiException(
        code: 'offline_unsupported',
        messageEn: 'Offline AI scanning is only available on mobile devices.',
        messageBn: 'অফলাইন এআই স্ক্যানিং শুধুমাত্র মোবাইল ডিভাইসে উপলব্ধ।',
        retryable: false,
      );
    }

    try {
      final nchw = await Isolate.run(
        () => OfflineTriageEngine.preprocessImageToNchw(imageBytes),
      );
      final rawLogits = await _channel.invokeMethod<List<dynamic>>(
        'runInference',
        <String, dynamic>{
          'modelPath': modelPath,
          'tensor': nchw,
        },
      );

      if (rawLogits == null || rawLogits.isEmpty) {
        throw const ApiException(
          code: 'offline_inference_error',
          messageEn: 'Offline analysis returned an empty result.',
          messageBn: 'অফলাইন বিশ্লেষণে কোনো ফলাফল পাওয়া যায়নি।',
          retryable: false,
        );
      }

      final logits = rawLogits.map((e) => (e as num).toDouble()).toList();
      return OfflineTriageEngine.buildResultFromLogits(
        logits: logits,
        redFlags: redFlags,
        district: district,
      );
    } on ApiException {
      rethrow;
    } on MissingPluginException {
      throw const ApiException(
        code: 'offline_runtime_unavailable',
        messageEn:
            'On-device inference runtime is not available on this platform yet. Please use Online Mode.',
        messageBn:
            'এই ডিভাইসে অফলাইন এআই রানটাইম এখনো চালু হয়নি। অনুগ্রহ করে অনলাইন মোড ব্যবহার করুন।',
        retryable: false,
      );
    } on PlatformException catch (e) {
      throw ApiException(
        code: e.code,
        messageEn: e.message ?? 'Offline analysis failed. Please try Online Mode.',
        messageBn: 'অফলাইন বিশ্লেষণ ব্যর্থ হয়েছে। অনুগ্রহ করে অনলাইন মোড ব্যবহার করুন।',
        retryable: true,
      );
    } catch (_) {
      throw const ApiException(
        code: 'offline_inference_error',
        messageEn:
            'Could not run offline analysis on this photo. Try again or switch to Online Mode.',
        messageBn:
            'এই ছবিতে অফলাইন বিশ্লেষণ চালানো যায়নি। আবার চেষ্টা করুন অথবা অনলাইন মোডে যান।',
        retryable: true,
      );
    }
  }
}
