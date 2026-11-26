import 'dart:typed_data';

import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/features/screening/domain/offline_triage_engine.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

final offlineScreeningServiceProvider = Provider<OfflineScreeningService>((ref) {
  return OfflineScreeningService();
});

/// Runs BD-SkinNet ONNX inference locally on-device when Offline Mode is active.
class OfflineScreeningService {
  Future<ScreeningResult> runOfflineScreening({
    required String modelPath,
    required Uint8List imageBytes,
    required List<String> redFlags,
    required String district,
  }) async {
    OrtSession? session;
    OrtValue? inputTensor;
    Map<String, OrtValue>? outputs;

    try {
      final ort = OnnxRuntime();
      session = await ort.createSession(modelPath);

      final nchw = OfflineTriageEngine.preprocessImageToNchw(imageBytes);
      inputTensor = await OrtValue.fromList(
        nchw,
        [1, 3, OfflineTriageEngine.imageSize, OfflineTriageEngine.imageSize],
      );

      final inputName =
          session.inputNames.isNotEmpty ? session.inputNames.first : 'pixel_values';
      outputs = await session.run({inputName: inputTensor});

      final outputName =
          session.outputNames.isNotEmpty ? session.outputNames.first : outputs.keys.first;
      final outputVal = outputs[outputName];
      if (outputVal == null) {
        throw const ApiException(
          code: 'offline_inference_error',
          messageEn: 'Offline analysis returned an empty result.',
          messageBn: 'অফলাইন বিশ্লেষণে কোনো ফলাফল পাওয়া যায়নি।',
          retryable: false,
        );
      }

      final rawList = await outputVal.asList();
      final logits = _flattenDoubles(rawList);

      return OfflineTriageEngine.buildResultFromLogits(
        logits: logits,
        redFlags: redFlags,
        district: district,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        code: 'offline_inference_error',
        messageEn:
            'Could not run offline analysis on this photo. Try again or switch to Online Mode.',
        messageBn:
            'এই ছবিতে অফলাইন বিশ্লেষণ চালানো যায়নি। আবার চেষ্টা করুন অথবা অনলাইন মোডে যান।',
        retryable: true,
      );
    } finally {
      if (outputs != null) {
        for (final value in outputs.values) {
          await value.dispose();
        }
      }
      await inputTensor?.dispose();
      await session?.close();
    }
  }

  List<double> _flattenDoubles(List<dynamic> list) {
    final out = <double>[];
    void visit(dynamic item) {
      if (item is num) {
        out.add(item.toDouble());
      } else if (item is List) {
        for (final child in item) {
          visit(child);
        }
      }
    }

    visit(list);
    return out;
  }
}
