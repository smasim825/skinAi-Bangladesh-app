import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class HealthInfoScreen extends ConsumerWidget {
  const HealthInfoScreen({super.key});

  IconData _iconForCondition(String key) {
    switch (key) {
      case 'Atopic_Dermatitis':
        return Icons.shield_outlined;
      case 'Contact_Dermatitis':
        return Icons.back_hand_outlined;
      case 'Eczema':
        return Icons.water_drop_outlined;
      case 'Scabies':
        return Icons.bug_report_outlined;
      case 'Seborrheic_Dermatitis':
        return Icons.spa_outlined;
      case 'Tinea':
        return Icons.donut_large_rounded;
      case 'Vitiligo':
        return Icons.face_retouching_natural_outlined;
      default:
        return Icons.medical_information_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: AppTheme.primaryTeal),
        title: Text(
          S.pick(
            lang,
            en: 'Skin Conditions Guide',
            bn: 'চর্মরোগ পরিচিতি',
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(
            height: 1,
            thickness: 1,
            color: AppTheme.primaryTeal.withValues(alpha: 0.3),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8F7),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppTheme.primaryTeal,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    S.pick(
                      lang,
                      en: 'Preliminary AI screening only — not a medical diagnosis. Always consult a qualified doctor or health worker for clinical decisions.',
                      bn: 'এটি শুধুমাত্র প্রাথমিক স্ক্রিনিং — ডাক্তারের চূড়ান্ত চিকিৎসা নয়। যেকোনো সিদ্ধান্তের জন্য নিবন্ধিত চিকিৎসকের পরামর্শ নিন।',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ...ConditionCatalog.all.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: AppTheme.borderLight),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  collapsedShape: const Border(),
                  iconColor: AppTheme.primaryTeal,
                  collapsedIconColor: AppTheme.primaryTeal,
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF3F6F5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconForCondition(c.key),
                      color: AppTheme.primaryTeal,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    lang == AppLanguage.bn ? c.nameBn : c.nameEn,
                    style: const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    lang == AppLanguage.bn ? c.nameEn : c.nameBn,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        lang == AppLanguage.bn ? c.summaryBn : c.summaryEn,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.softTealBg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${S.pick(lang, en: "General Care:", bn: "সাধারণ পরামর্শ:")} ${lang == AppLanguage.bn ? c.careTipsBn : c.careTipsEn}',
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
