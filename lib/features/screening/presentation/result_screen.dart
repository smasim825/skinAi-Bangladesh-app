import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/network/api_exception.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';
import 'package:skinai_bangladesh/core/widgets/status_badge.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_history_store.dart';
import 'package:skinai_bangladesh/features/screening/data/screening_repository.dart';
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen({super.key, this.overrideResult});

  final ScreeningResult? overrideResult;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  bool _checkingDoctor = false;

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
        title: Text(
          S.pick(lang, en: 'Screening Result', bn: 'স্ক্রিনিং ফলাফল'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Main Prediction Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      StatusBadge(
                        label: '${result.urgencyLabel} · Tier ${result.tier}',
                        color: tierColor,
                        icon: result.tier >= 3
                            ? Icons.warning_amber_rounded
                            : Icons.verified_outlined,
                      ),
                      Text(
                        '${S.pick(lang, en: "Confidence", bn: "নিশ্চয়তা")}: $pct%',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: result.confidence.clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: AppTheme.borderLight,
                      color: tierColor,
                    ),
                  ),
                  if (result.isLowConfidence) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5F5),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFEB2B2)),
                      ),
                      child: Text(
                        S.pick(
                          lang,
                          en: 'Low model confidence (< 40%). Please consult a healthcare professional for an accurate evaluation.',
                          bn: 'মডেলের নিশ্চয়তা কম (< ৪০%)। সঠিক মূল্যায়নের জন্য অনুগ্রহ করে চিকিৎসকের পরামর্শ নিন।',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppTheme.tierUrgent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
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
                  Text(
                    S.pick(
                      lang,
                      en: 'Recommended Next Step',
                      bn: 'পরবর্তী করণীয়',
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lang == AppLanguage.bn ? result.actionBn : result.actionEn,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: tierColor,
                      height: 1.4,
                    ),
                  ),
                  if (result.facility.isNotEmpty &&
                      result.facility != 'None') ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(Icons.local_hospital_outlined,
                            size: 18, color: AppTheme.textSecondary),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${S.pick(lang, en: "Suggested Facility:", bn: "প্রস্তাবিত কেন্দ্র:")} ${result.facility}',
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (result.reasons.isNotEmpty) ...[
                    const Divider(height: 22),
                    Text(
                      S.pick(
                        lang,
                        en: 'Why this triage level?',
                        bn: 'কেন এই স্তর নির্ধারণ করা হয়েছে?',
                      ),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...result.reasons.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Expanded(
                              child: Text(
                                lang == AppLanguage.bn ? r.bn : r.en,
                                style: const TextStyle(
                                  fontSize: 13,
                                  height: 1.4,
                                  color: AppTheme.textSecondary,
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
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          S.pick(
                            lang,
                            en: 'Doctor Review Status',
                            bn: 'চিকিৎসকের পর্যালোচনা',
                          ),
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        StatusBadge(
                          label: result.doctorReview?.status.toUpperCase() ??
                              'PENDING',
                          color: result.doctorReview?.isReviewed == true
                              ? AppTheme.tierHealthy
                              : AppTheme.primaryBlue,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Case ID: ${result.caseId}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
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
                          : const Icon(Icons.sync_rounded, size: 18),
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
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      lang == AppLanguage.bn
                          ? conditionInfo.summaryBn
                          : conditionInfo.summaryEn,
                      style: const TextStyle(
                        fontSize: 13.5,
                        height: 1.45,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
          ],

          MedicalDisclaimerBanner(lang: lang),
          const SizedBox(height: 16),

          if (result.tier >= 2) ...[
            ElevatedButton.icon(
              onPressed: () => context.go('/hospitals'),
              icon: const Icon(Icons.local_hospital_rounded),
              label: Text(
                S.pick(
                  lang,
                  en: 'Find Nearby Hospitals',
                  bn: 'নিকটস্থ হাসপাতাল খুঁজুন',
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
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
