import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

/// Generates a doctor-ready Clinical Screening & Referral PDF report
/// designed for easy review by clinicians at pharmacies, Upazila Health
/// Complexes, and District Hospitals.
class ClinicalReportPdfGenerator {
  const ClinicalReportPdfGenerator._();

  static String _cleanText(String raw, {bool keepBengali = true}) {
    var text = raw
        .replaceAll('\u2192', '->')
        .replaceAll('\u2014', '-')
        .replaceAll('\u2013', '-')
        .replaceAll('\u2022', '-');
    if (keepBengali) {
      text = text.replaceAll(RegExp(r'[^\x20-\x7E\u0980-\u09FF\n]'), '');
    } else {
      text = text.replaceAll(RegExp(r'[^\x20-\x7E\n]'), '');
    }
    return text.replaceAll(RegExp(r'\s{2,}'), ' ').trim();
  }

  static Future<pw.Font?> _loadFont(String assetPath) async {
    try {
      final data = await rootBundle.load(assetPath);
      return pw.Font.ttf(data);
    } catch (_) {
      return null;
    }
  }

  static Future<Uint8List> generate({
    required ScreeningResult result,
    PatientIntakeInfo? patientInfo,
    Uint8List? imageBytes,
  }) async {
    final bengaliRegular =
        await _loadFont('assets/fonts/HindSiliguri-Regular.ttf');
    final bengaliBold =
        await _loadFont('assets/fonts/HindSiliguri-Bold.ttf');
    final hasBengaliFont = bengaliRegular != null;

    final doc = pw.Document(
      title: 'SkinAI Bangladesh - Clinical Screening Report',
      author: 'SkinAI Bangladesh',
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        fontFallback: [
          if (bengaliRegular != null) bengaliRegular,
          if (bengaliBold != null) bengaliBold,
        ],
      ),
    );

    final teal = PdfColor.fromHex('#0E7C6B');
    final softTeal = PdfColor.fromHex('#ECFDF5');
    final border = PdfColor.fromHex('#D4D4D8');
    final muted = PdfColor.fromHex('#52525B');
    final tierColor = switch (result.tier) {
      0 => PdfColor.fromHex('#05603A'),
      1 => PdfColor.fromHex('#0E7C6B'),
      2 => PdfColor.fromHex('#8A5A00'),
      _ => PdfColor.fromHex('#B42318'),
    };
    final tierBg = switch (result.tier) {
      0 => PdfColor.fromHex('#ECFDF5'),
      1 => PdfColor.fromHex('#ECFDF5'),
      2 => PdfColor.fromHex('#FEF3C7'),
      _ => PdfColor.fromHex('#FEE2E2'),
    };

    final formattedDate =
        DateFormat('dd MMM yyyy, hh:mm a').format(result.createdAt);
    final pct = (result.confidence * 100).toStringAsFixed(1);
    final conditionInfo = ConditionCatalog.findByBackendName(result.disease);

    pw.MemoryImage? lesionImage;
    if (imageBytes != null && imageBytes.isNotEmpty) {
      try {
        lesionImage = pw.MemoryImage(imageBytes);
      } catch (_) {
        lesionImage = null;
      }
    }

    String clean(String raw) => _cleanText(raw, keepBengali: hasBengaliFont);

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            // Header Banner
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              decoration: pw.BoxDecoration(
                color: teal,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SKINAI BANGLADESH',
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 15,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Clinical Skin Screening & Triage Referral Report',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 9.5,
                        ),
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'Date: $formattedDate',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 9,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        'Report ID: ${result.caseId ?? result.localId}',
                        style: const pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 8.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // Patient & Presentation Summary + Lesion Photo
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: border),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'PATIENT PRESENTATION',
                          style: pw.TextStyle(
                            fontSize: 9,
                            fontWeight: pw.FontWeight.bold,
                            color: teal,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        if (patientInfo != null &&
                            clean(patientInfo.name).isNotEmpty)
                          _kvRow('Patient Name:', clean(patientInfo.name)),
                        if (patientInfo != null &&
                            clean(patientInfo.age).isNotEmpty)
                          _kvRow('Age:', clean(patientInfo.age)),
                        _kvRow('District / Location:', clean(result.district)),
                        if (patientInfo != null &&
                            clean(patientInfo.chiefComplaint).isNotEmpty)
                          _kvRow(
                            'Chief Complaint:',
                            clean(patientInfo.chiefComplaint),
                          ),
                        if (patientInfo != null &&
                            clean(patientInfo.symptoms).isNotEmpty)
                          _kvRow('Symptoms:', clean(patientInfo.symptoms)),
                        if (patientInfo != null &&
                            clean(patientInfo.affectedArea).isNotEmpty)
                          _kvRow(
                            'Affected Area:',
                            clean(patientInfo.affectedArea),
                          ),
                        if (patientInfo != null &&
                            clean(patientInfo.progression).isNotEmpty)
                          _kvRow(
                            'Spread / Progression:',
                            clean(patientInfo.progression),
                          ),
                        if (patientInfo != null &&
                            clean(patientInfo.duration).isNotEmpty)
                          _kvRow('Duration:', clean(patientInfo.duration)),
                        if (patientInfo != null &&
                            clean(patientInfo.previousTreatment).isNotEmpty)
                          _kvRow(
                            'Previous Treatment:',
                            clean(patientInfo.previousTreatment),
                          ),
                        if (patientInfo != null &&
                            clean(patientInfo.voiceNote).isNotEmpty)
                          _kvRow(
                            'Patient Description:',
                            clean(patientInfo.voiceNote),
                          ),
                        _kvRow(
                          'Reported Warning Signs:',
                          result.redFlags.isEmpty
                              ? 'None reported'
                              : result.redFlags.join(', '),
                        ),
                        _kvRow(
                          'Suggested Care Level:',
                          result.facility == 'None'
                              ? 'No referral required'
                              : result.facility,
                        ),
                      ],
                    ),
                  ),
                  if (lesionImage != null) ...[
                    pw.SizedBox(width: 10),
                    pw.Container(
                      width: 78,
                      height: 78,
                      decoration: pw.BoxDecoration(
                        border: pw.Border.all(color: border),
                        borderRadius: pw.BorderRadius.circular(6),
                      ),
                      child: pw.ClipRRect(
                        horizontalRadius: 6,
                        verticalRadius: 6,
                        child: pw.Image(lesionImage, fit: pw.BoxFit.cover),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // AI Preliminary Assessment & Triage Box
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: tierBg,
                border: pw.Border.all(color: tierColor, width: 1.2),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'AI PRELIMINARY ASSESSMENT',
                        style: pw.TextStyle(
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: tierColor,
                        ),
                      ),
                      pw.Container(
                        padding: const pw.EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: pw.BoxDecoration(
                          color: PdfColors.white,
                          borderRadius: pw.BorderRadius.circular(10),
                        ),
                        child: pw.Text(
                          '${result.urgencyLabel} - TIER ${result.tier}',
                          style: pw.TextStyle(
                            fontSize: 8.5,
                            fontWeight: pw.FontWeight.bold,
                            color: tierColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 5),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        result.displayDiseaseEn,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black,
                        ),
                      ),
                      pw.Text(
                        'Model Confidence: $pct%',
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: tierColor,
                        ),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Recommended Clinical Action: ${result.actionEn}',
                    style: pw.TextStyle(
                      fontSize: 9.5,
                      fontWeight: pw.FontWeight.bold,
                      color: tierColor,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // Triage Reasoning
            if (result.reasons.isNotEmpty) ...[
              pw.Container(
                padding: const pw.EdgeInsets.all(9),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: border),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'TRIAGE RATIONALE',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: teal,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    ...result.reasons.map(
                      (r) => pw.Padding(
                        padding: const pw.EdgeInsets.only(bottom: 2),
                        child: pw.Text(
                          '- ${clean(r.en)}',
                          style: const pw.TextStyle(fontSize: 9),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),
            ],

            // Clinical Reference Summary
            if (conditionInfo != null) ...[
              pw.Container(
                padding: const pw.EdgeInsets.all(9),
                decoration: pw.BoxDecoration(
                  color: softTeal,
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'CONDITION OVERVIEW (${conditionInfo.nameEn.toUpperCase()})',
                      style: pw.TextStyle(
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: teal,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      conditionInfo.summaryEn,
                      style: const pw.TextStyle(fontSize: 8.8),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      'General Care Note: ${conditionInfo.careTipsEn}',
                      style: pw.TextStyle(fontSize: 8.8, color: muted),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),
            ],

            // Doctor Prescription / Clinical Notes Box (Rx)
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: teal, width: 1),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Rx / CLINICIAN ASSESSMENT & PRESCRIPTION',
                        style: pw.TextStyle(
                          fontSize: 9.5,
                          fontWeight: pw.FontWeight.bold,
                          color: teal,
                        ),
                      ),
                      pw.Text(
                        'Confirmed Diagnosis: ________________________',
                        style: pw.TextStyle(fontSize: 8.5, color: muted),
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 12),
                  pw.Divider(color: border),
                  pw.SizedBox(height: 12),
                  pw.Divider(color: border),
                  pw.SizedBox(height: 12),
                  pw.Divider(color: border),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Follow-up Date: _______________',
                        style: pw.TextStyle(fontSize: 8.5, color: muted),
                      ),
                      pw.Text(
                        'Physician Signature & BMDC Reg.: ______________________',
                        style: pw.TextStyle(fontSize: 8.5, color: muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),

            // Disclaimer Footer
            pw.Text(
              'Disclaimer: Generated by SkinAI Bangladesh (BD-SkinNet). This report is an AI-assisted preliminary triage summary and is NOT a medical diagnosis. Clinical examination and prescription by a registered physician are required.',
              style: pw.TextStyle(fontSize: 8, color: muted),
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }

  static pw.Widget _kvRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 1.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 118,
            child: pw.Text(
              label,
              style: pw.TextStyle(
                fontSize: 8.8,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: const pw.TextStyle(fontSize: 8.8),
            ),
          ),
        ],
      ),
    );
  }
}
