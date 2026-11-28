import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/medical_disclaimer_banner.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends ConsumerStatefulWidget {
  const AboutScreen({super.key});

  @override
  ConsumerState<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends ConsumerState<AboutScreen> {
  static const _channel = MethodChannel('com.skinaibangladesh/offline_ai');
  bool _openingPdf = false;

  Future<void> _openResearchPaper(AppLanguage lang) async {
    if (_openingPdf) return;
    setState(() => _openingPdf = true);

    try {
      if (kIsWeb) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              S.pick(
                lang,
                en: 'PDF preview is available in the mobile app.',
                bn: 'পিডিএফ প্রিভিউ মোবাইল অ্যাপে উপলব্ধ।',
              ),
            ),
          ),
        );
        return;
      }

      final bytes = await rootBundle.load('assets/docs/bd_skinnet_research.pdf');
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/BD_SkinNet_Research.pdf');
      await file.writeAsBytes(bytes.buffer.asUint8List(), flush: true);

      if (Platform.isIOS) {
        await _channel.invokeMethod('openPdf', {'filePath': file.path});
      } else {
        await launchUrl(
          Uri.file(file.path),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S.pick(
              lang,
              en: 'Unable to open the research paper PDF right now.',
              bn: 'এই মুহূর্তে গবেষণাপত্র পিডিএফ খোলা যাচ্ছে না।',
            ),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _openingPdf = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.pick(lang, en: 'About SkinAI', bn: 'SkinAI সম্পর্কে')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SkinAI Bangladesh',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    S.pick(
                      lang,
                      en: 'SkinAI Bangladesh is an AI-assisted dermatological triage platform designed for accessible preliminary screening across Bangladesh.',
                      bn: 'SkinAI Bangladesh হলো বাংলাদেশের মানুষের জন্য সহজলভ্য প্রাথমিক চর্মরোগ স্ক্রিনিং ও ট্রায়াজ প্ল্যাটফর্ম।',
                    ),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _InfoRow(
                    label: S.pick(lang, en: 'AI Model', bn: 'এআই মডেল'),
                    value: 'BD-SkinNet (Swin + CBAM)',
                  ),
                  _InfoRow(
                    label: S.pick(lang, en: 'Conditions', bn: 'শনাক্তযোগ্য রোগ'),
                    value: S.pick(
                      lang,
                      en: '7 Skin Conditions + Normal Skin',
                      bn: '৭টি চর্মরোগ ও স্বাভাবিক ত্বক',
                    ),
                  ),
                  _InfoRow(
                    label: S.pick(lang, en: 'Languages', bn: 'ভাষা'),
                    value: 'English & বাংলা',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          color: AppTheme.softTealBg,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.science_outlined,
                          color: AppTheme.primaryTeal,
                          size: 20,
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
                                en: 'Our Research',
                                bn: 'আমাদের গবেষণা',
                              ),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'BD-SkinNet · Mohammad Rafiur Rahman (CUET)',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    S.pick(
                      lang,
                      en: 'Read "BD-SkinNet: Diffusion Augmented Multi-Scale CBAM Swin Transformer for Bangladeshi Clinical Skin Disease Classification" by Mohammad Rafiur Rahman (Dept. of Mechanical Engineering, CUET · ICCIT 2026).',
                      bn: 'মোহাম্মদ রাফিউর রহমান (মেকানিক্যাল ইঞ্জিনিয়ারিং বিভাগ, চুয়েট · ICCIT 2026)-এর গবেষণাপত্র "BD-SkinNet: Diffusion Augmented Multi-Scale CBAM Swin Transformer for Bangladeshi Clinical Skin Disease Classification" পড়ুন।',
                    ),
                    style: const TextStyle(
                      fontSize: 13.5,
                      height: 1.45,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          _openingPdf ? null : () => _openResearchPaper(lang),
                      icon: _openingPdf
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: Text(
                        S.pick(
                          lang,
                          en: 'View Research Paper (PDF)',
                          bn: 'গবেষণাপত্র দেখুন (PDF)',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          MedicalDisclaimerBanner(lang: lang),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
