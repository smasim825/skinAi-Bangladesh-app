import 'package:flutter_test/flutter_test.dart';
import 'package:skinai_bangladesh/features/screening/data/clinical_report_pdf.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

void main() {
  test('ClinicalReportPdfGenerator produces valid PDF bytes', () async {
    final result = ScreeningResult(
      localId: 'test_123',
      caseId: 'case-abc',
      disease: 'Tinea',
      diseaseBn: 'দাদ (টিনিয়া)',
      confidence: 0.82,
      tier: 2,
      urgencyLabel: 'ROUTINE',
      actionEn: 'Visit Upazila Health Complex within 48 hours',
      actionBn: '৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে যান',
      facility: 'Upazila Health Complex',
      reasons: const [
        TierReason(
          signal: 'class',
          en: 'Tinea baseline care level is tier 1.',
          bn: 'প্রাথমিক স্তর ১।',
        ),
      ],
      createdAt: DateTime(2026, 11, 27, 15, 55),
      redFlags: const ['spreading'],
      district: 'Dhaka',
      consentGiven: true,
    );

    final bytes = await ClinicalReportPdfGenerator.generate(result: result);
    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
