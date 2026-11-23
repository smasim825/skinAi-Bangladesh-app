import 'package:flutter_test/flutter_test.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

void main() {
  group('ScreeningResult serialization', () {
    test('parses live /api/cases JSON and round-trips local storage JSON', () {
      final apiJson = <String, dynamic>{
        'case_id': 'abc-123',
        'disease': 'Eczema',
        'disease_bn': 'একজিমা',
        'confidence': 0.9584,
        'tier': 2,
        'urgency_label': 'ROUTINE',
        'action_en': 'Visit Upazila Health Complex within 48 hours',
        'action_bn': '৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে যান',
        'facility': 'Upazila Health Complex',
        'reasons': [
          {
            'signal': 'class',
            'en': 'Eczema usually needs routine care (tier 2).',
            'bn': 'Eczema সাধারণত নিয়মিত স্তরের চিকিৎসা চায় (স্তর 2)।',
          }
        ],
        'bytes_received': 38120,
      };

      final createdAt = DateTime.utc(2026, 11, 24, 10, 0);
      final model = ScreeningResult.fromApiJson(
        apiJson,
        localId: 'local_1',
        createdAt: createdAt,
        redFlags: const ['fever'],
        district: 'Dhaka',
        consentGiven: true,
      );

      expect(model.caseId, 'abc-123');
      expect(model.disease, 'Eczema');
      expect(model.confidence, closeTo(0.9584, 0.0001));
      expect(model.tier, 2);
      expect(model.isLowConfidence, isFalse);
      expect(model.reasons.length, 1);
      expect(model.reasons.first.signal, 'class');

      final restored = ScreeningResult.fromStorageJson(model.toStorageJson());
      expect(restored.localId, 'local_1');
      expect(restored.caseId, 'abc-123');
      expect(restored.redFlags, ['fever']);
      expect(restored.district, 'Dhaka');
      expect(restored.consentGiven, isTrue);
    });

    test('flags low confidence below 40%', () {
      final model = ScreeningResult.fromApiJson(
        {
          'disease': 'Tinea',
          'disease_bn': 'দাদ (টিনিয়া)',
          'confidence': 0.32,
          'tier': 3,
          'urgency_label': 'URGENT',
          'action_en': 'Seek emergency care TODAY',
          'action_bn': 'আজই জরুরি চিকিৎসা নিন',
          'facility': 'District Hospital',
          'reasons': [],
        },
        localId: 'local_2',
        createdAt: DateTime.now(),
        redFlags: const [],
        district: 'Sylhet',
        consentGiven: false,
      );

      expect(model.isLowConfidence, isTrue);
    });
  });

  group('HealthStatus', () {
    test('parses /health response', () {
      final health = HealthStatus.fromJson({
        'status': 'ok',
        'model_loaded': true,
        'uptime_sec': 1234,
      });

      expect(health.isHealthy, isTrue);
      expect(health.modelLoaded, isTrue);
      expect(health.uptimeSec, 1234);
    });
  });
}
