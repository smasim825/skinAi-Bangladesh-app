import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:skinai_bangladesh/features/screening/domain/offline_triage_engine.dart';

void main() {
  group('OfflineTriageEngine', () {
    test('preprocessImageToNchw produces 3x224x224 Float32List', () {
      final sample = img.Image(width: 64, height: 64);
      img.fill(sample, color: img.ColorRgb8(120, 80, 60));
      final jpgBytes = Uint8List.fromList(img.encodeJpg(sample));

      final tensor = OfflineTriageEngine.preprocessImageToNchw(jpgBytes);
      expect(tensor.length, 3 * 224 * 224);
    });

    test('softmax probabilities sum to 1.0', () {
      final probs = OfflineTriageEngine.softmax([1.0, 2.0, 3.0, 0.5]);
      final sum = probs.fold<double>(0.0, (a, b) => a + b);
      expect(sum, closeTo(1.0, 1e-6));
      expect(probs[2], greaterThan(probs[1]));
    });

    test('Normal skin with >= 60% confidence returns tier 0 HEALTHY', () {
      final result = OfflineTriageEngine.buildResult(
        diseaseClass: 'Normal',
        confidence: 0.85,
        redFlags: const [],
        district: 'Dhaka',
      );
      expect(result.tier, 0);
      expect(result.urgencyLabel, 'HEALTHY');
      expect(result.caseId, isNull);
    });

    test('Red flags escalate baseline tier by 1 up to tier 3', () {
      final result = OfflineTriageEngine.buildResult(
        diseaseClass: 'Eczema',
        confidence: 0.90,
        redFlags: const ['fever'],
        district: 'Sylhet',
      );
      expect(result.tier, 3);
      expect(result.urgencyLabel, 'URGENT');
    });
  });
}
