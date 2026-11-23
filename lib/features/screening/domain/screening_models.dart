/// Backend health & model readiness response from `GET /health`.
class HealthStatus {
  const HealthStatus({
    required this.status,
    required this.modelLoaded,
    required this.uptimeSec,
  });

  final String status;
  final bool modelLoaded;
  final int uptimeSec;

  bool get isHealthy => status.toLowerCase() == 'ok';

  factory HealthStatus.fromJson(Map<String, dynamic> json) {
    return HealthStatus(
      status: (json['status'] as String?) ?? 'unknown',
      modelLoaded: (json['model_loaded'] as bool?) ?? false,
      uptimeSec: (json['uptime_sec'] as num?)?.toInt() ?? 0,
    );
  }
}

/// One plain-language explanation entry from `POST /api/cases`.
class TierReason {
  const TierReason({
    required this.signal,
    required this.en,
    required this.bn,
  });

  final String signal;
  final String en;
  final String bn;

  factory TierReason.fromJson(Map<String, dynamic> json) {
    return TierReason(
      signal: (json['signal'] as String?) ?? '',
      en: (json['en'] as String?) ?? '',
      bn: (json['bn'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'signal': signal,
        'en': en,
        'bn': bn,
      };
}

/// Clinician review status returned by `GET /api/cases/{case_id}`.
class DoctorReviewStatus {
  const DoctorReviewStatus({
    required this.caseId,
    required this.status,
    required this.aiTier,
    this.drDisease,
    this.drTier,
    this.drNote,
    this.drActionEn,
    this.drActionBn,
  });

  final String caseId;
  final String status; // "pending" | "confirmed" | "overridden"
  final int aiTier;
  final String? drDisease;
  final int? drTier;
  final String? drNote;
  final String? drActionEn;
  final String? drActionBn;

  bool get isReviewed => status != 'pending';

  factory DoctorReviewStatus.fromJson(Map<String, dynamic> json) {
    return DoctorReviewStatus(
      caseId: (json['case_id'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      aiTier: (json['ai_tier'] as num?)?.toInt() ?? 0,
      drDisease: json['dr_disease'] as String?,
      drTier: (json['dr_tier'] as num?)?.toInt(),
      drNote: json['dr_note'] as String?,
      drActionEn: json['dr_action_en'] as String?,
      drActionBn: json['dr_action_bn'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'case_id': caseId,
        'status': status,
        'ai_tier': aiTier,
        'dr_disease': drDisease,
        'dr_tier': drTier,
        'dr_note': drNote,
        'dr_action_en': drActionEn,
        'dr_action_bn': drActionBn,
      };
}

/// Screening result returned by `POST /api/cases` (plus local metadata).
///
/// Note: Raw skin images are never persisted in local history.
class ScreeningResult {
  const ScreeningResult({
    required this.localId,
    required this.createdAt,
    required this.disease,
    required this.diseaseBn,
    required this.confidence,
    required this.tier,
    required this.urgencyLabel,
    required this.actionEn,
    required this.actionBn,
    required this.facility,
    required this.reasons,
    required this.redFlags,
    required this.district,
    required this.consentGiven,
    this.caseId,
    this.bytesReceived,
    this.doctorReview,
  });

  final String localId;
  final DateTime createdAt;
  final String? caseId;
  final String disease;
  final String diseaseBn;
  final double confidence;
  final int tier;
  final String urgencyLabel;
  final String actionEn;
  final String actionBn;
  final String facility;
  final List<TierReason> reasons;
  final List<String> redFlags;
  final String district;
  final bool consentGiven;
  final int? bytesReceived;
  final DoctorReviewStatus? doctorReview;

  bool get isLowConfidence => confidence < 0.40;
  bool get isNormalSkin => disease.toLowerCase() == 'normal';

  String get displayDiseaseEn => disease.replaceAll('_', ' ');

  ScreeningResult copyWith({
    DoctorReviewStatus? doctorReview,
  }) {
    return ScreeningResult(
      localId: localId,
      createdAt: createdAt,
      caseId: caseId,
      disease: disease,
      diseaseBn: diseaseBn,
      confidence: confidence,
      tier: tier,
      urgencyLabel: urgencyLabel,
      actionEn: actionEn,
      actionBn: actionBn,
      facility: facility,
      reasons: reasons,
      redFlags: redFlags,
      district: district,
      consentGiven: consentGiven,
      bytesReceived: bytesReceived,
      doctorReview: doctorReview ?? this.doctorReview,
    );
  }

  factory ScreeningResult.fromApiJson(
    Map<String, dynamic> json, {
    required String localId,
    required DateTime createdAt,
    required List<String> redFlags,
    required String district,
    required bool consentGiven,
  }) {
    final rawReasons = (json['reasons'] as List<dynamic>?) ?? const [];
    return ScreeningResult(
      localId: localId,
      createdAt: createdAt,
      caseId: json['case_id'] as String?,
      disease: (json['disease'] as String?) ?? 'Unknown',
      diseaseBn: (json['disease_bn'] as String?) ?? 'অজানা',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      tier: (json['tier'] as num?)?.toInt() ?? 2,
      urgencyLabel: (json['urgency_label'] as String?) ?? 'ROUTINE',
      actionEn: (json['action_en'] as String?) ?? '',
      actionBn: (json['action_bn'] as String?) ?? '',
      facility: (json['facility'] as String?) ?? '',
      reasons: rawReasons
          .whereType<Map<String, dynamic>>()
          .map(TierReason.fromJson)
          .toList(),
      redFlags: redFlags,
      district: district,
      consentGiven: consentGiven,
      bytesReceived: (json['bytes_received'] as num?)?.toInt(),
    );
  }

  factory ScreeningResult.fromStorageJson(Map<String, dynamic> json) {
    final rawReasons = (json['reasons'] as List<dynamic>?) ?? const [];
    final rawFlags = (json['red_flags'] as List<dynamic>?) ?? const [];
    final drJson = json['doctor_review'] as Map<String, dynamic>?;
    return ScreeningResult(
      localId: (json['local_id'] as String?) ?? '',
      createdAt: DateTime.tryParse((json['created_at'] as String?) ?? '') ??
          DateTime.now(),
      caseId: json['case_id'] as String?,
      disease: (json['disease'] as String?) ?? 'Unknown',
      diseaseBn: (json['disease_bn'] as String?) ?? 'অজানা',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      tier: (json['tier'] as num?)?.toInt() ?? 2,
      urgencyLabel: (json['urgency_label'] as String?) ?? 'ROUTINE',
      actionEn: (json['action_en'] as String?) ?? '',
      actionBn: (json['action_bn'] as String?) ?? '',
      facility: (json['facility'] as String?) ?? '',
      reasons: rawReasons
          .whereType<Map<String, dynamic>>()
          .map(TierReason.fromJson)
          .toList(),
      redFlags: rawFlags.map((e) => e.toString()).toList(),
      district: (json['district'] as String?) ?? '',
      consentGiven: (json['consent_given'] as bool?) ?? false,
      bytesReceived: (json['bytes_received'] as num?)?.toInt(),
      doctorReview:
          drJson != null ? DoctorReviewStatus.fromJson(drJson) : null,
    );
  }

  Map<String, dynamic> toStorageJson() => {
        'local_id': localId,
        'created_at': createdAt.toUtc().toIso8601String(),
        'case_id': caseId,
        'disease': disease,
        'disease_bn': diseaseBn,
        'confidence': confidence,
        'tier': tier,
        'urgency_label': urgencyLabel,
        'action_en': actionEn,
        'action_bn': actionBn,
        'facility': facility,
        'reasons': reasons.map((r) => r.toJson()).toList(),
        'red_flags': redFlags,
        'district': district,
        'consent_given': consentGiven,
        'bytes_received': bytesReceived,
        'doctor_review': doctorReview?.toJson(),
      };
}
