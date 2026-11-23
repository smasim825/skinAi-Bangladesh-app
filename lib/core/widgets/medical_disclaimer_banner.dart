import 'package:flutter/material.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class MedicalDisclaimerBanner extends StatelessWidget {
  const MedicalDisclaimerBanner({
    super.key,
    required this.lang,
    this.compact = false,
  });

  final AppLanguage lang;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFF6E05E)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF975A16),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              S.pick(
                lang,
                en: 'Preliminary AI screening only — not a medical diagnosis. Always consult a qualified doctor or health worker for clinical decisions.',
                bn: 'এটি শুধুমাত্র প্রাথমিক এআই স্ক্রিনিং — চূড়ান্ত চিকিৎসা নির্ণয় নয়। যেকোনো চিকিৎসা সিদ্ধান্তের জন্য অবশ্যই নিবন্ধিত চিকিৎসকের পরামর্শ নিন।',
              ),
              style: TextStyle(
                fontSize: compact ? 12 : 13,
                height: 1.4,
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
