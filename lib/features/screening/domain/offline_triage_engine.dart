import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:skinai_bangladesh/features/screening/domain/screening_models.dart';

/// Pure-Dart port of BD-SkinNet preprocessing and 3-signal triage rules
/// so offline screening produces the same severity tiers and bilingual guidance.
class OfflineTriageEngine {
  const OfflineTriageEngine._();

  static const int imageSize = 224;
  static const List<double> mean = [0.485, 0.456, 0.406];
  static const List<double> std = [0.229, 0.224, 0.225];

  static const double confTier3 = 0.40;
  static const double confTier2 = 0.60;

  static const List<String> defaultClassNames = [
    'Atopic_Dermatitis',
    'Contact_Dermatitis',
    'Eczema',
    'Normal',
    'Scabies',
    'Seborrheic_Dermatitis',
    'Tinea',
    'Vitiligo',
  ];

  static const Map<String, String> diseaseBengali = {
    'Atopic_Dermatitis': 'অ্যাটোপিক ডার্মাটাইটিস',
    'Contact_Dermatitis': 'কন্টাক্ট ডার্মাটাইটিস',
    'Eczema': 'একজিমা',
    'Normal': 'স্বাভাবিক ত্বক',
    'Scabies': 'খোস-পাঁচড়া',
    'Seborrheic_Dermatitis': 'সেবোরিক ডার্মাটাইটিস',
    'Tinea': 'দাদ (টিনিয়া)',
    'Vitiligo': 'শ্বেতী রোগ',
  };

  static const Map<String, int> baseDiseaseTier = {
    'Atopic_Dermatitis': 2,
    'Contact_Dermatitis': 1,
    'Eczema': 2,
    'Normal': 0,
    'Scabies': 2,
    'Seborrheic_Dermatitis': 1,
    'Tinea': 1,
    'Vitiligo': 2,
  };

  static const Map<int, ({String urgencyLabel, String actionEn, String actionBn, String facility})>
      tierActions = {
    0: (
      urgencyLabel: 'HEALTHY',
      actionEn: 'No treatment needed. Your skin appears normal and healthy.',
      actionBn: 'আপনার ত্বক স্বাভাবিক দেখাচ্ছে। কোনো চিকিৎসার প্রয়োজন নেই।',
      facility: 'None',
    ),
    1: (
      urgencyLabel: 'NON-URGENT',
      actionEn: 'Consult local pharmacist within 3-5 days',
      actionBn: '৩-৫ দিনের মধ্যে নিকটস্থ ফার্মাসিস্টের সাথে পরামর্শ করুন',
      facility: 'Local Pharmacy',
    ),
    2: (
      urgencyLabel: 'ROUTINE',
      actionEn: 'Visit Upazila Health Complex within 48 hours',
      actionBn: '৪৮ ঘণ্টার মধ্যে উপজেলা স্বাস্থ্য কমপ্লেক্সে যান',
      facility: 'Upazila Health Complex',
    ),
    3: (
      urgencyLabel: 'URGENT',
      actionEn: 'Seek emergency care TODAY at District Hospital',
      actionBn: 'আজই জেলা হাসপাতালে জরুরি চিকিৎসা নিন — জরুরি চিকিৎসা প্রয়োজন',
      facility: 'District Hospital',
    ),
  };

  /// Decodes raw image bytes, resizes to 224x224, and normalizes into NCHW Float32List.
  static Float32List preprocessImageToNchw(Uint8List imageBytes) {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw const FormatException('Unable to decode image bytes.');
    }

    final resized = img.copyResize(
      decoded,
      width: imageSize,
      height: imageSize,
      interpolation: img.Interpolation.linear,
    );

    const planeSize = imageSize * imageSize;
    final tensor = Float32List(3 * planeSize);

    for (var y = 0; y < imageSize; y++) {
      for (var x = 0; x < imageSize; x++) {
        final pixel = resized.getPixel(x, y);
        final r = pixel.r / 255.0;
        final g = pixel.g / 255.0;
        final b = pixel.b / 255.0;

        final idx = y * imageSize + x;
        tensor[idx] = (r - mean[0]) / std[0];
        tensor[planeSize + idx] = (g - mean[1]) / std[1];
        tensor[2 * planeSize + idx] = (b - mean[2]) / std[2];
      }
    }
    return tensor;
  }

  static List<double> softmax(List<double> logits) {
    if (logits.isEmpty) return const [];
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((v) => math.exp(v - maxLogit)).toList();
    final sum = exps.fold<double>(0.0, (a, b) => a + b);
    if (sum == 0) {
      return List<double>.filled(logits.length, 1.0 / logits.length);
    }
    return exps.map((e) => e / sum).toList();
  }

  static ScreeningResult buildResultFromLogits({
    required List<double> logits,
    required List<String> redFlags,
    required String district,
    List<String> labels = defaultClassNames,
    DateTime? now,
  }) {
    final probs = softmax(logits);
    var bestIdx = 0;
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > probs[bestIdx]) {
        bestIdx = i;
      }
    }

    final diseaseClass =
        bestIdx < labels.length ? labels[bestIdx] : defaultClassNames[bestIdx];
    final confidence = probs.isEmpty ? 0.0 : probs[bestIdx];

    return buildResult(
      diseaseClass: diseaseClass,
      confidence: confidence,
      redFlags: redFlags,
      district: district,
      now: now,
    );
  }

  static ScreeningResult buildResult({
    required String diseaseClass,
    required double confidence,
    required List<String> redFlags,
    required String district,
    DateTime? now,
  }) {
    final created = now ?? DateTime.now();
    final reasons = <TierReason>[];

    int tier;
    if (diseaseClass == 'Normal' && confidence >= confTier2) {
      tier = 0;
      final pct = '${(confidence * 100).round()}%';
      reasons.add(
        TierReason(
          signal: 'healthy',
          en: 'Normal skin detected with $pct confidence — no referral needed.',
          bn: '$pct নিশ্চয়তায় স্বাভাবিক ত্বক দেখা যাচ্ছে — রেফারেলের প্রয়োজন নেই।',
        ),
      );
    } else {
      tier = baseDiseaseTier[diseaseClass] ?? 1;
      if (diseaseClass == 'Normal') {
        tier = 1;
      }

      final displayName = diseaseClass.replaceAll('_', ' ');
      reasons.add(
        TierReason(
          signal: 'class',
          en: '$displayName baseline care level is tier $tier.',
          bn: '$displayName-এর প্রাথমিক ধাপ হলো টিয়ার $tier।',
        ),
      );

      if (confidence < confTier3) {
        tier = 3;
        reasons.add(
          const TierReason(
            signal: 'confidence',
            en: 'Confidence is below 40%, so urgent clinical evaluation is recommended.',
            bn: 'নিশ্চয়তা ৪০%-এর কম হওয়ায় দ্রুত চিকিৎসকের পরামর্শ নেওয়া উচিত।',
          ),
        );
      } else if (confidence < confTier2) {
        if (tier < 2) tier = 2;
        reasons.add(
          const TierReason(
            signal: 'confidence',
            en: 'Moderate confidence — routine clinical confirmation is advised.',
            bn: 'মাঝারি নিশ্চয়তা — চিকিৎসকের মাধ্যমে নিশ্চিত হওয়া ভালো।',
          ),
        );
      }

      if (redFlags.isNotEmpty) {
        tier = math.min(tier + 1, 3);
        reasons.add(
          TierReason(
            signal: 'red_flags',
            en: 'Warning signs reported (${redFlags.join(', ')}) escalated urgency.',
            bn: 'সতর্ক লক্ষণ থাকায় জরুরি মাত্রা বাড়ানো হয়েছে।',
          ),
        );
      }
    }

    final action = tierActions[tier] ?? tierActions[1]!;

    return ScreeningResult(
      localId: 'offline_${created.microsecondsSinceEpoch}',
      caseId: null,
      disease: diseaseClass,
      diseaseBn: diseaseBengali[diseaseClass] ?? diseaseClass,
      confidence: confidence,
      tier: tier,
      urgencyLabel: action.urgencyLabel,
      actionEn: action.actionEn,
      actionBn: action.actionBn,
      facility: action.facility,
      reasons: reasons,
      createdAt: created,
      redFlags: redFlags,
      district: district,
      consentGiven: false,
    );
  }
}
