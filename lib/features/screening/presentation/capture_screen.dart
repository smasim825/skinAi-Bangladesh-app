import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skinai_bangladesh/core/constants/app_constants.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';
import 'package:skinai_bangladesh/features/screening/domain/image_validator.dart';

class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  final ImagePicker _picker = ImagePicker();
  String? _activeFilePath;
  bool _processingImage = false;

  Future<void> _pickImage(ImageSource source) async {
    if (_processingImage) return;
    setState(() => _processingImage = true);

    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 90,
      );
      if (picked == null || !mounted) return;
      await _processAndSetFile(picked.path, picked.name);
    } catch (_) {
      if (!mounted) return;
      _showSnack(
        S.pick(
          ref.read(languageProvider),
          en: 'Could not access camera or gallery. Please check permissions.',
          bn: 'ক্যামেরা বা গ্যালারি ব্যবহার করা যাচ্ছে না। অনুগ্রহ করে অনুমতি পরীক্ষা করুন।',
        ),
      );
    } finally {
      if (mounted) setState(() => _processingImage = false);
    }
  }

  Future<void> _cropImage() async {
    if (_activeFilePath == null || _processingImage) return;
    setState(() => _processingImage = true);
    final lang = ref.read(languageProvider);

    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: _activeFilePath!,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: S.pick(lang, en: 'Crop Skin Area', bn: 'ছবি ক্রপ করুন'),
            toolbarColor: AppTheme.primaryTeal,
            toolbarWidgetColor: Colors.white,
            lockAspectRatio: false,
          ),
          IOSUiSettings(
            title: S.pick(lang, en: 'Crop Skin Area', bn: 'ছবি ক্রপ করুন'),
          ),
        ],
      );
      if (cropped == null || !mounted) return;
      await _processAndSetFile(cropped.path, 'skin_capture.jpg');
    } catch (_) {
      if (!mounted) return;
      _showSnack(
        S.pick(
          lang,
          en: 'Could not crop image. You can still submit the photo.',
          bn: 'ছবি ক্রপ করা যায়নি। আপনি সরাসরি ছবিটি জমা দিতে পারেন।',
        ),
      );
    } finally {
      if (mounted) setState(() => _processingImage = false);
    }
  }

  Future<void> _processAndSetFile(String path, String originalName) async {
    final lang = ref.read(languageProvider);
    final file = File(path);
    Uint8List bytes = await file.readAsBytes();
    String targetName = originalName.toLowerCase().endsWith('.png')
        ? 'skin_capture.png'
        : 'skin_capture.jpg';

    // Compress/resize if > 1.5 MB or to strip EXIF metadata safely.
    try {
      final compressed = await FlutterImageCompress.compressWithFile(
        path,
        minWidth: AppConstants.maxImageDimensionPx,
        minHeight: AppConstants.maxImageDimensionPx,
        quality: AppConstants.targetJpegQuality,
        keepExif: false,
      );
      if (compressed != null && compressed.isNotEmpty) {
        bytes = compressed;
        targetName = 'skin_capture.jpg';
      }
    } catch (_) {
      // Fallback to raw bytes if platform compressor is unavailable
    }

    final validation = ImageValidator.validate(
      fileName: targetName,
      byteLength: bytes.length,
    );
    if (!validation.isValid) {
      if (!mounted) return;
      _showSnack(
        lang == AppLanguage.bn
            ? (validation.messageBn ?? 'সঠিক ছবি নয়।')
            : (validation.messageEn ?? 'Invalid image.'),
      );
      return;
    }

    _activeFilePath = path;
    ref.read(screeningControllerProvider.notifier).setImage(bytes, targetName);
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _submit() async {
    final controller = ref.read(screeningControllerProvider.notifier);
    // Navigate to processing screen immediately and kick off upload.
    context.push('/screen/processing');
    final ok = await controller.submit();
    if (!mounted) return;
    if (ok) {
      context.pushReplacement('/screen/result');
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final state = ref.watch(screeningControllerProvider);
    final hasImage = state.selectedImageBytes != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
        title: Text(
          S.pick(lang, en: 'Skin Image Capture', bn: 'ত্বকের ছবি দিন'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Photo Guidance Card
          Card(
            color: AppTheme.softTealBg,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.tips_and_updates_outlined,
                          color: AppTheme.primaryTeal, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        S.pick(
                          lang,
                          en: 'Tips for a Clear Photo',
                          bn: 'ভালো ছবির জন্য নির্দেশনা',
                        ),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14.5,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _TipRow(
                    text: S.pick(
                      lang,
                      en: 'Use bright, natural lighting (avoid shadows).',
                      bn: 'পর্যাপ্ত প্রাকৃতিক আলোতে ছবি তুলুন।',
                    ),
                  ),
                  _TipRow(
                    text: S.pick(
                      lang,
                      en: 'Keep the affected skin area centered and in focus.',
                      bn: 'আক্রান্ত স্থানটি পরিষ্কার ও ফোকাসে রাখুন।',
                    ),
                  ),
                  _TipRow(
                    text: S.pick(
                      lang,
                      en: 'Avoid filters, beauty modes, or photo editing.',
                      bn: 'কোনো ফিল্টার বা এডিটিং ব্যবহার করবেন না।',
                    ),
                  ),
                  _TipRow(
                    text: S.pick(
                      lang,
                      en: 'Do not include face, ID, or personal details.',
                      bn: 'ছবিতে মুখ বা ব্যক্তিগত কোনো তথ্য রাখবেন না।',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Image Preview / Picker Box
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  if (hasImage) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        state.selectedImageBytes!,
                        height: 240,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${(state.selectedImageBytes!.length / 1024).toStringAsFixed(0)} KB · JPG',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _processingImage ? null : _cropImage,
                            icon: const Icon(Icons.crop_rounded, size: 18),
                            label: Text(
                              S.pick(lang, en: 'Crop', bn: 'ক্রপ'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _processingImage
                                ? null
                                : () {
                                    _activeFilePath = null;
                                    ref
                                        .read(screeningControllerProvider
                                            .notifier)
                                        .clearImage();
                                  },
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18),
                            label: Text(
                              S.pick(lang, en: 'Remove', bn: 'মুছুন'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.scaffoldBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.borderLight,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.add_a_photo_outlined,
                            size: 42,
                            color: AppTheme.primaryTeal,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            S.pick(
                              lang,
                              en: 'No photo selected yet',
                              bn: 'এখনো কোনো ছবি নির্বাচন করা হয়নি',
                            ),
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _processingImage
                              ? null
                              : () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_rounded, size: 18),
                          label: Text(
                            S.pick(
                              lang,
                              en: hasImage ? 'Retake' : 'Camera',
                              bn: hasImage ? 'আবার তুলুন' : 'ক্যামেরা',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _processingImage
                              ? null
                              : () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined,
                              size: 18),
                          label: Text(
                            S.pick(lang, en: 'Gallery', bn: 'গ্যালারি'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Red-flag Warning Signs (directly supported by POST /api/cases)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick(
                      lang,
                      en: 'Any Warning Signs? (Optional)',
                      bn: 'কোনো সতর্ক লক্ষণ আছে কি? (ঐচ্ছিক)',
                    ),
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.pick(
                      lang,
                      en: 'Selecting symptoms helps the triage engine assess urgency.',
                      bn: 'লক্ষণ উল্লেখ করলে জরুরি অবস্থা নির্ণয়ে সাহায্য হয়।',
                    ),
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _RedFlagChip(
                        flagKey: 'fever',
                        label: S.pick(lang, en: 'Fever', bn: 'জ্বর'),
                        selected: state.redFlags.contains('fever'),
                        onSelected: () => ref
                            .read(screeningControllerProvider.notifier)
                            .toggleRedFlag('fever'),
                      ),
                      _RedFlagChip(
                        flagKey: 'spreading',
                        label: S.pick(
                          lang,
                          en: 'Spreading fast',
                          bn: 'দ্রুত ছড়াচ্ছে',
                        ),
                        selected: state.redFlags.contains('spreading'),
                        onSelected: () => ref
                            .read(screeningControllerProvider.notifier)
                            .toggleRedFlag('spreading'),
                      ),
                      _RedFlagChip(
                        flagKey: 'pain',
                        label: S.pick(lang, en: 'Severe pain', bn: 'তীব্র ব্যথা'),
                        selected: state.redFlags.contains('pain'),
                        onSelected: () => ref
                            .read(screeningControllerProvider.notifier)
                            .toggleRedFlag('pain'),
                      ),
                      _RedFlagChip(
                        flagKey: 'bleeding',
                        label: S.pick(lang, en: 'Bleeding', bn: 'রক্তপাত'),
                        selected: state.redFlags.contains('bleeding'),
                        onSelected: () => ref
                            .read(screeningControllerProvider.notifier)
                            .toggleRedFlag('bleeding'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: state.district,
                    decoration: InputDecoration(
                      labelText: S.pick(
                        lang,
                        en: 'District (for local care guidance)',
                        bn: 'জেলা (নিকটস্থ সেবার জন্য)',
                      ),
                    ),
                    items: AppConstants.bangladeshDistricts
                        .map(
                          (d) => DropdownMenuItem(value: d, child: Text(d)),
                        )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        ref
                            .read(screeningControllerProvider.notifier)
                            .setDistrict(val);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Optional Doctor Review Consent
          Card(
            child: CheckboxListTile(
              value: state.consentForDoctorReview,
              onChanged: (val) => ref
                  .read(screeningControllerProvider.notifier)
                  .setConsentForDoctorReview(val ?? false),
              activeColor: AppTheme.primaryTeal,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(
                S.pick(
                  lang,
                  en: 'Share anonymized thumbnail for optional doctor review',
                  bn: 'চিকিৎসকের পর্যালোচনার জন্য পরিচয়হীন ছবি শেয়ার করুন',
                ),
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                S.pick(
                  lang,
                  en: 'If checked, a 256px EXIF-stripped thumbnail is kept for up to 7 days so a clinician can confirm or override the AI triage.',
                  bn: 'সম্মতি দিলে পরিচয়হীন ছোট ছবি সর্বোচ্চ ৭ দিন সংরক্ষিত থাকবে যাতে চিকিৎসক ফলাফল যাচাই করতে পারেন।',
                ),
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton.icon(
            onPressed: (hasImage && !state.isSubmitting && !_processingImage)
                ? _submit
                : null,
            icon: const Icon(Icons.cloud_upload_rounded),
            label: Text(
              S.pick(
                lang,
                en: 'Analyze with Cloud AI',
                bn: 'ক্লাউড এআই দিয়ে পরীক্ষা করুন',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ',
              style: TextStyle(
                color: AppTheme.primaryTeal,
                fontWeight: FontWeight.bold,
              )),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RedFlagChip extends StatelessWidget {
  const _RedFlagChip({
    required this.flagKey,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String flagKey;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: const Color(0xFFFED7D7),
      checkmarkColor: AppTheme.tierUrgent,
      onSelected: (_) => onSelected(),
    );
  }
}
