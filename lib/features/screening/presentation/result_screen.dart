import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/status_badge.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';
import 'package:skinai_bangladesh/features/screening/data/clinical_report_pdf.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_history_store.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';
import 'package:url_launcher/url_launcher.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, this.overrideResult});

  final ScreeningResult? overrideResult;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  static const _channel = MethodChannel('com.skinaibangladesh/offline_ai');
  bool _checkingDoctor = false;
  bool _generatingPdf = false;

  Future<void> _downloadClinicalPdf(
    ScreeningResult result,
    PatientIntakeInfo patientInfo,
    Uint8List? imageBytes,
  ) async {
    if (_generatingPdf) return;
    setState(() => _generatingPdf = true);
    final lang = ref.read(languageProvider);

    try {
      if (kIsWeb) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.pick(
                lang,
                en: 'PDF report download is available in the mobile app.',
                bn: 'পিডিএফ রিপোর্ট ডাউনলোড মোবাইল অ্যাপে উপলব্ধ।',
              ),
            ),
          ),
        );
        return;
      }

      final pdfBytes = await ClinicalReportPdfGenerator.generate(
        result: result,
        patientInfo: patientInfo,
        imageBytes: imageBytes,
      );
      final dir = await getApplicationDocumentsDirectory();
      final safeId = result.localId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
      final file = File('${dir.path}/SkinAI_Clinical_Report_$safeId.pdf');
      await file.writeAsBytes(pdfBytes, flush: true);

      if (Platform.isIOS) {
        await _channel.invokeMethod('openPdf', {'filePath': file.path});
      } else {
        await launchUrl(
          Uri.file(file.path),
          mode: LaunchMode.externalApplication,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.pick(
                lang,
                en: 'Saved clinical report PDF: ${file.path.split('/').last}',
                bn: 'ক্লিনিক্যাল রিপোর্ট পিডিএফ সংরক্ষিত হয়েছে।',
              ),
            ),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S.pick(
              lang,
              en: 'Unable to generate PDF report right now.',
              bn: 'এই মুহূর্তে পিডিএফ রিপোর্ট তৈরি করা যায়নি।',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _generatingPdf = false);
    }
  }

  Future<void> _refreshDoctorStatus(ScreeningResult result) async {
    if (result.caseId == null || _checkingDoctor) return;
    setState(() => _checkingDoctor = true);
    final lang = ref.read(languageProvider);

    try {
      final status = await ref
          .read(screeningRepositoryProvider)
          .getCaseStatus(result.caseId!);
      await ref
          .read(screeningHistoryProvider.notifier)
          .updateDoctorReview(result.localId, status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status.isReviewed
                ? S.pick(
                    lang,
                    en: 'Doctor review received!',
                    bn: 'চিকিৎসকের পর্যালোচনা পাওয়া গেছে!',
                  )
                : S.pick(
                    lang,
                    en: 'Still pending doctor review.',
                    bn: 'এখনো চিকিৎসকের পর্যালোচনার অপেক্ষায় আছে।',
                  ),
          ),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang == AppLanguage.bn ? e.messageBn : e.messageEn),
        ),
      );
    } finally {
      if (mounted) setState(() => _checkingDoctor = false);
    }
  }

  String _confidenceBand(double confidence, AppLanguage lang) {
    if (confidence >= 0.70) {
      return S.pick(lang, en: 'High', bn: 'উচ্চ');
    }
    if (confidence >= 0.40) {
      return S.pick(lang, en: 'Moderate', bn: 'মাঝারি');
    }
    return S.pick(lang, en: 'Low', bn: 'কম');
  }

  IconData _iconForSignal(String signal) {
    switch (signal) {
      case 'class':
      case 'healthy':
        return Icons.verified_user_outlined;
      case 'confidence':
        return Icons.bar_chart_rounded;
      case 'red_flags':
        return Icons.warning_amber_rounded;
      default:
        return Icons.info_outline_rounded;
    }
  }

  Color _colorForSignal(String signal) {
    switch (signal) {
      case 'red_flags':
        return AppTheme.tierRoutine;
      default:
        return AppTheme.primaryTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final history = ref.watch(screeningHistoryProvider);
    final controllerResult = ref.watch(screeningControllerProvider).result;

    // Prefer latest version from history store (so doctor review updates reflect live).
    final base = widget.overrideResult ?? controllerResult;
    final result = base == null
        ? null
        : history.firstWhere(
            (e) => e.localId == base.localId,
            orElse: () => base,
          );

    if (result == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(S.pick(lang, en: 'Result', bn: 'ফলাফল')),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: () => context.go('/home'),
            child: Text(S.pick(lang, en: 'Go Home', bn: 'হোমে ফিরুন')),
          ),
        ),
      );
    }

    final tierColor = AppTheme.colorForTier(result.tier);
    final pct = (result.confidence * 100).toStringAsFixed(1);
    final conditionInfo = ConditionCatalog.findByBackendName(result.disease);

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: AppTheme.primaryTeal),
        title: Text(
          S.pick(lang, en: 'Screening Result', bn: 'স্ক্রিনিং ফলাফল'),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: () => context.push('/how-it-works'),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppTheme.softTealBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.question_mark_rounded,
                  size: 18,
                  color: AppTheme.primaryTeal,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Main Prediction Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StatusBadge(
                              label:
                                  '${result.urgencyLabel} · Tier ${result.tier}',
                              color: tierColor,
                              icon: result.tier >= 3
                                  ? Icons.warning_amber_rounded
                                  : Icons.verified_outlined,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              lang == AppLanguage.bn
                                  ? result.diseaseBn
                                  : result.displayDiseaseEn,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lang == AppLanguage.bn
                                  ? result.displayDiseaseEn
                                  : result.diseaseBn,
                              style: const TextStyle(
                                fontSize: 14.5,
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 102,
                        height: 102,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 102,
                              height: 102,
                              child: CircularProgressIndicator(
                                value: result.confidence.clamp(0.0, 1.0),
                                strokeWidth: 7,
                                backgroundColor: AppTheme.borderLight,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  S.pick(
                                    lang,
                                    en: 'Confidence',
                                    bn: 'নিশ্চয়তা',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  '$pct%',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primaryTeal,
                                  ),
                                ),
                                Text(
                                  _confidenceBand(result.confidence, lang),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: result.confidence.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppTheme.borderLight,
                      color: tierColor,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppTheme.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppTheme.softTealBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.shield_outlined,
                            size: 18,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            S.pick(
                              lang,
                              en: 'This result is AI-generated and not a medical diagnosis. Please consult a qualified doctor for confirmation.',
                              bn: 'এটি এআই-ভিত্তিক প্রাথমিক ফলাফল এবং ডাক্তারের চূড়ান্ত চিকিৎসা নয়। নিশ্চিত হতে চিকিৎসকের পরামর্শ নিন।',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.35,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Recommended Next Steps
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: () => context.push('/hospitals'),
                    borderRadius: BorderRadius.circular(12),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: tierColor.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.local_hospital_rounded,
                            color: tierColor,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.pick(
                                  lang,
                                  en: 'Recommended Next Step',
                                  bn: 'পরবর্তী করণীয়',
                                ),
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryTeal,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                lang == AppLanguage.bn
                                    ? result.actionBn
                                    : result.actionEn,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: tierColor,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppTheme.primaryTeal,
                        ),
                      ],
                    ),
                  ),
                  if (result.facility.isNotEmpty &&
                      result.facility != 'None') ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: tierColor.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.location_on_outlined,
                              size: 18,
                              color: tierColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.pick(
                                    lang,
                                    en: 'Suggested Facility',
                                    bn: 'প্রস্তাবিত কেন্দ্র',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                                Text(
                                  result.facility,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => context.push('/hospitals'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                              side: BorderSide(
                                color: tierColor.withValues(alpha: 0.45),
                              ),
                              foregroundColor: tierColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(Icons.near_me_outlined, size: 15),
                            label: Text(
                              S.pick(
                                lang,
                                en: 'Get Directions',
                                bn: 'দিকনির্দেশনা',
                              ),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (result.reasons.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: const BoxDecoration(
                            color: AppTheme.softTealBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 16,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          S.pick(
                            lang,
                            en: 'Why this triage level?',
                            bn: 'কেন এই স্তর নির্ধারণ করা হয়েছে?',
                          ),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ...result.reasons.map(
                      (r) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.scaffoldBg,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _iconForSignal(r.signal),
                              size: 18,
                              color: _colorForSignal(r.signal),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                lang == AppLanguage.bn ? r.bn : r.en,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.35,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Doctor Review Card (when user consented & backend returned case_id)
          if (result.caseId != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: const BoxDecoration(
                            color: AppTheme.softTealBg,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.medical_services_outlined,
                            size: 19,
                            color: AppTheme.primaryTeal,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                S.pick(
                                  lang,
                                  en: 'Doctor Review Status',
                                  bn: 'চিকিৎসকের পর্যালোচনা',
                                ),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primaryTeal,
                                ),
                              ),
                              Text(
                                'Case ID: ${result.caseId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        StatusBadge(
                          label: result.doctorReview?.status.toUpperCase() ??
                              'PENDING',
                          color: result.doctorReview?.isReviewed == true
                              ? AppTheme.tierHealthy
                              : AppTheme.primaryTeal,
                        ),
                      ],
                    ),
                    if (result.doctorReview?.isReviewed == true) ...[
                      const SizedBox(height: 10),
                      if (result.doctorReview!.drDisease != null)
                        Text(
                          '${S.pick(lang, en: "Doctor Assessment:", bn: "চিকিৎসকের মতামত:")} ${result.doctorReview!.drDisease!.replaceAll('_', ' ')}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      if ((result.doctorReview!.drNote ?? '').isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(result.doctorReview!.drNote!),
                      ],
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _checkingDoctor
                          ? null
                          : () => _refreshDoctorStatus(result),
                      icon: _checkingDoctor
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.medical_services_outlined, size: 18),
                      label: Text(
                        S.pick(
                          lang,
                          en: 'Check Doctor Review',
                          bn: 'চিকিৎসকের আপডেট দেখুন',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          // Educational Summary (for the predicted condition)
          if (conditionInfo != null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: AppTheme.softTealBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.menu_book_outlined,
                        size: 18,
                        color: AppTheme.primaryTeal,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.pick(
                              lang,
                              en: 'About This Condition',
                              bn: 'এই অবস্থা সম্পর্কে সাধারণ তথ্য',
                            ),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primaryTeal,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            lang == AppLanguage.bn
                                ? conditionInfo.summaryBn
                                : conditionInfo.summaryEn,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.4,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (conditionInfo.imageAsset != null &&
                        conditionInfo.imageAsset!.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      ClipOval(
                        child: Image.asset(
                          conditionInfo.imageAsset!,
                          width: 68,
                          height: 68,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8F7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTheme.softTealBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    size: 17,
                    color: AppTheme.primaryTeal,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    S.pick(
                      lang,
                      en: 'This app is for screening support only and does not replace professional medical advice.',
                      bn: 'এই অ্যাপটি শুধুমাত্র প্রাথমিক স্ক্রিনিং সহায়তার জন্য এবং পেশাদার চিকিৎসা পরামর্শের বিকল্প নয়।',
                    ),
                    style: const TextStyle(
                      fontSize: 12,
                      height: 1.35,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _generatingPdf
                ? null
                : () {
                    final s = ref.read(screeningControllerProvider);
                    _downloadClinicalPdf(
                      result,
                      s.patientInfo,
                      s.selectedImageBytes,
                    );
                  },
            icon: _generatingPdf
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.picture_as_pdf_outlined, size: 20),
            label: Text(
              S.pick(
                lang,
                en: 'Download Doctor Report (PDF)',
                bn: 'ডাক্তারের জন্য রিপোর্ট ডাউনলোড (PDF)',
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              ref.read(screeningControllerProvider.notifier).resetFlow();
              context.go('/home');
            },
            child: Text(
              S.pick(lang, en: 'Back to Home', bn: 'হোমে ফিরে যান'),
            ),
          ),
        ],
      ),
    );
  }
}
