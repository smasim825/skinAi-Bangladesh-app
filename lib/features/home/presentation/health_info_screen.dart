import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skinai_bangladesh/core/constants/condition_info.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';

class HealthInfoScreen extends ConsumerWidget {
  const HealthInfoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          S.pick(
            lang,
            en: 'Skin Conditions Guide',
            bn: 'চর্মরোগ পরিচিতি',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MedicalDisclaimerBanner(lang: lang, compact: true),
          const SizedBox(height: 14),
          ...ConditionCatalog.all.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
