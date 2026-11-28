import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:skinai_bangladesh/core/constants/app_constants.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/district_picker_field.dart';
import 'package:skinai_bangladesh/core/widgets/micro_interactions.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';
import 'package:skinai_bangladesh/features/screening/domain/image_validator.dart';
import 'package:skinai_bangladesh/core/services/speech/speech_helper.dart';

/// 3-Step Scan & Screening Wizard matching the SkinAI Bangladesh website:
///   Step 1: Voice Input (Optional)
///   Step 2: Patient Data & Warning Signs (Optional)
///   Step 3: Skin Photo & Cloud AI Screening
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen> {
  final ImagePicker _picker = ImagePicker();
  final WebSpeechRecognizer _speechRecognizer = WebSpeechRecognizer();
  final TextEditingController _historyTextController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _complaintController = TextEditingController();
  final TextEditingController _symptomsController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _progressionController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();
  final TextEditingController _treatmentController = TextEditingController();

  int _currentStep = 0; // 0 = Voice Input, 1 = Patient Data, 2 = Skin Photo
  bool _isListening = false;
  String? _voiceError;
  String _gender = 'Male';

  String? _activeFilePath;
  bool _processingImage = false;

  @override
  void dispose() {
    _speechRecognizer.stop();
    _historyTextController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _complaintController.dispose();
    _symptomsController.dispose();
    _areaController.dispose();
    _progressionController.dispose();
    _durationController.dispose();
    _treatmentController.dispose();
    super.dispose();
  }

  // --- Step 1: Voice Recognition ---

  void _toggleRecording() {
    if (_isListening) {
      _speechRecognizer.stop();
      setState(() => _isListening = false);
      return;
    }

    if (!_speechRecognizer.isSupported) {
      _showSnack(
        S.pick(
          ref.read(languageProvider),
          en: 'Live mic recording is not supported on this device. You can type symptoms below.',
          bn: 'এই ডিভাইসে লাইভ মাইক রেকর্ডিং সমর্থিত নয়। নিচে লক্ষণ লিখতে পারেন।',
        ),
      );
      return;
    }

    final lang = ref.read(languageProvider);
    try {
      _speechRecognizer.start(
        languageCode: lang == AppLanguage.bn ? 'bn-BD' : 'en-US',
        onResult: (text) {
          if (!mounted) return;
          setState(() {
            _historyTextController.text = text;
            _voiceError = null;
          });
          _applyTranscriptSymptoms(text);
        },
        onError: (err) {
          if (!mounted) return;
          setState(() {
            _isListening = false;
            _voiceError = err;
          });
        },
        onEnd: () {
          if (mounted) setState(() => _isListening = false);
        },
      );
      setState(() {
        _isListening = true;
        _voiceError = null;
      });
    } catch (_) {
      setState(() {
        _isListening = false;
        _voiceError = S.pick(
          lang,
          en: 'Microphone permission was denied or unavailable.',
          bn: 'মাইক্রোফোনের অনুমতি দেওয়া হয়নি।',
        );
      });
    }
  }

  void _applyTranscriptSymptoms(String transcript) {
    final lower = transcript.toLowerCase();
    final notifier = ref.read(screeningControllerProvider.notifier);
    final state = ref.read(screeningControllerProvider);

    final matches = <String, bool>{
      'fever': lower.contains('fever') || lower.contains('জ্বর'),
      'spreading': lower.contains('spread') ||
          lower.contains('ছড়') ||
          lower.contains('বাড়'),
      'pain': lower.contains('pain') ||
          lower.contains('ব্যথা') ||
          lower.contains('যন্ত্রণা'),
      'bleeding': lower.contains('bleed') ||
          lower.contains('রক্তপাত') ||
          lower.contains('রক্ত'),
    };

    for (final entry in matches.entries) {
      if (entry.value && !state.redFlags.contains(entry.key)) {
        notifier.toggleRedFlag(entry.key);
      }
    }
  }

  void _useDemoClipText() {
    setState(() {
      _historyTextController.text = 'Rahim, 35, itchy rash for 5 days';
      _nameController.text = 'Rahim';
      _ageController.text = '35';
      _complaintController.text = 'Itching rash';
      _symptomsController.text = 'itching, redness';
      _durationController.text = '5 days';
      _treatmentController.text = 'None';
      _voiceError = null;
    });
  }

  // --- Step 3: Image Pick, Crop & Compress ---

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
      final rawBytes = await picked.readAsBytes();
      await _processAndSetBytes(rawBytes, picked.path, picked.name);
    } on PlatformException catch (e) {
      if (!mounted) return;
      final lang = ref.read(languageProvider);
      final isDenied = e.code.contains('access_denied') ||
          e.code.contains('permission') ||
          (e.message?.toLowerCase().contains('denied') ?? false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S.pick(
              lang,
              en: isDenied
                  ? 'Camera permission is turned off. Enable Camera in iPhone Settings.'
                  : 'Camera is unavailable on this device. Try selecting from Gallery.',
              bn: isDenied
                  ? 'ক্যামেরার অনুমতি বন্ধ আছে। iPhone সেটিংস থেকে ক্যামেরা চালু করুন।'
                  : 'এই ডিভাইসে ক্যামেরা ব্যবহার করা যাচ্ছে না। গ্যালারি থেকে ছবি নির্বাচন করুন।',
            ),
          ),
          action: (!kIsWeb && Platform.isIOS && isDenied)
              ? SnackBarAction(
                  label: S.pick(lang, en: 'Settings', bn: 'সেটিংস'),
                  onPressed: () {
                    const MethodChannel('com.skinaibangladesh/speech')
                        .invokeMethod('openAppSettings');
                  },
                )
              : null,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      _showSnack(
        S.pick(
          ref.read(languageProvider),
          en: 'Could not access camera or gallery. Please check permissions.',
          bn: 'ক্যামেরা বা গ্যালারি ব্যবহার করা যাচ্ছে না। অনুমতি পরীক্ষা করুন।',
        ),
      );
    } finally {
      if (mounted) setState(() => _processingImage = false);
    }
  }

  Future<void> _cropImage() async {
    if (_activeFilePath == null || _processingImage || kIsWeb) return;
    setState(() => _processingImage = true);
    final lang = ref.read(languageProvider);

    try {
      final cropped = await ImageCropper().cropImage(
        sourcePath: _activeFilePath!,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle:
                S.pick(lang, en: 'Crop Skin Area', bn: 'ছবি ক্রপ করুন'),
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
      final bytes = await File(cropped.path).readAsBytes();
      await _processAndSetBytes(bytes, cropped.path, 'skin_capture.jpg');
    } catch (_) {
      if (!mounted) return;
      _showSnack(
        S.pick(
          lang,
          en: 'Could not crop image. You can still submit the photo.',
          bn: 'ছবি ক্রপ করা যায়নি। সরাসরি জমা দিতে পারেন।',
        ),
      );
    } finally {
      if (mounted) setState(() => _processingImage = false);
    }
  }

  Future<void> _processAndSetBytes(
    Uint8List initialBytes,
    String path,
    String originalName,
  ) async {
    final lang = ref.read(languageProvider);
    Uint8List bytes = initialBytes;
    String targetName = originalName.toLowerCase().endsWith('.png')
        ? 'skin_capture.png'
        : 'skin_capture.jpg';

    if (!kIsWeb) {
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
      } catch (_) {}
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
    controller.setPatientInfo(
      PatientIntakeInfo(
        name: _nameController.text.trim(),
        age: _ageController.text.trim(),
        chiefComplaint: _complaintController.text.trim(),
        symptoms: _symptomsController.text.trim(),
        affectedArea: _areaController.text.trim(),
        progression: _progressionController.text.trim(),
        duration: _durationController.text.trim(),
        previousTreatment: _treatmentController.text.trim(),
        voiceNote: _historyTextController.text.trim(),
      ),
    );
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

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          S.pick(lang, en: 'Skin Screening', bn: 'স্কিন স্ক্রিনিং'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(screeningControllerProvider.notifier).resetFlow();
              context.go('/home');
            },
            child: Text(
              S.pick(lang, en: 'Exit', bn: 'বাহির'),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Top 3-Step Horizontal Stepper matching website
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
            child: Row(
              children: [
                _StepTab(
                  number: 1,
                  label: S.pick(lang, en: 'Voice Input', bn: 'ভয়েস'),
                  active: _currentStep == 0,
                  completed: _currentStep > 0,
                  onTap: () => setState(() => _currentStep = 0),
                ),
                const SizedBox(width: 6),
                _StepTab(
                  number: 2,
                  label: S.pick(lang, en: 'Patient Data', bn: 'রোগীর তথ্য'),
                  active: _currentStep == 1,
                  completed: _currentStep > 1,
                  onTap: () => setState(() => _currentStep = 1),
                ),
                const SizedBox(width: 6),
                _StepTab(
                  number: 3,
                  label: S.pick(lang, en: 'Skin Photo', bn: 'ছবি ও স্ক্রিনিং'),
                  active: _currentStep == 2,
                  completed: false,
                  onTap: () => setState(() => _currentStep = 2),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderLight),
          Expanded(
            child: IndexedStack(
              index: _currentStep,
              children: [
                _buildStep1Voice(lang),
                _buildStep2PatientData(lang, state),
                _buildStep3PhotoAndAnalyze(lang, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Step 1 UI (matches website 2nd image) ---
  Widget _buildStep1Voice(AppLanguage lang) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Mint header strip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.softTealBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            '1',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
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
                                en: 'Voice Input',
                                bn: 'ভয়েস ইনপুট',
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              S.pick(
                                lang,
                                en: 'ভয়েস ইনপুট · Speak in Bengali or English',
                                bn: 'বাংলা বা ইংরেজিতে লক্ষণ বলুন',
                              ),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.borderLight),
                        ),
                        child: const Text(
                          'OPTIONAL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'AUDIO LANGUAGE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            ref.read(languageProvider.notifier).toggle(),
                        icon: const Icon(Icons.translate_rounded, size: 17),
                        label: Text(
                          lang == AppLanguage.bn
                              ? 'Bengali (বাংলা)'
                              : 'English',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 6,
                      child: InkWell(
                        onTap: _toggleRecording,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 48,
                          decoration: BoxDecoration(
                            color: _isListening
                                ? const Color(0xFFFDECEA)
                                : AppTheme.softTealBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _isListening
                                  ? AppTheme.tierUrgent
                                  : AppTheme.primaryTeal,
                              width: 1.3,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isListening) ...[
                                const AnimatedVoiceEqualizer(
                                  color: AppTheme.tierUrgent,
                                  height: 16,
                                ),
                                const SizedBox(width: 8),
                              ] else ...[
                                const Icon(
                                  Icons.mic_none_rounded,
                                  size: 19,
                                  color: AppTheme.primaryTealDark,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Text(
                                _isListening
                                    ? S.pick(
                                        lang,
                                        en: 'Stop recording',
                                        bn: 'থামান',
                                      )
                                    : S.pick(
                                        lang,
                                        en: 'Start recording',
                                        bn: 'রেকর্ড করুন',
                                      ),
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: _isListening
                                      ? AppTheme.tierUrgent
                                      : AppTheme.primaryTealDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_voiceError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _voiceError!,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.tierUrgent,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  S.pick(
                    lang,
                    en: 'Speak a full sentence (name, age, symptoms, duration) for at least 3 seconds.',
                    bn: 'কমপক্ষে ৩ সেকেন্ড ধরে নাম, বয়স ও লক্ষণ বলুন।',
                  ),
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.scaffoldBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        S.pick(
                          lang,
                          en: 'Type your symptoms instead (optional):',
                          bn: 'অথবা লক্ষণ লিখে দিন (ঐচ্ছিক):',
                        ),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _historyTextController,
                        maxLines: 3,
                        onChanged: _applyTranscriptSymptoms,
                        decoration: InputDecoration(
                          hintText: S.pick(
                            lang,
                            en: 'e.g. Itchy red rash on arm for 5 days...',
                            bn: 'যেমন: হাতে ৫ দিন ধরে চুলকানি ও লাল দাগ...',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _useDemoClipText,
                        icon: const Icon(Icons.play_circle_outline_rounded,
                            size: 18),
                        label: const Text(
                          'Use demo (Rahim, 35, itchy rash for 5 days)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () => setState(() => _currentStep = 1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        S.pick(
                          lang,
                          en: 'Continue to Patient Data',
                          bn: 'রোগীর তথ্যে যান',
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Step 2 UI: Patient Data (matches website form) ---
  Widget _buildStep2PatientData(AppLanguage lang, ScreeningState state) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.softTealBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryTeal,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            '2',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  size: 16,
                                  color: AppTheme.textPrimary,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  S.pick(
                                    lang,
                                    en: 'Patient Data',
                                    bn: 'রোগীর তথ্য',
                                  ),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              S.pick(
                                lang,
                                en: 'রোগীর তথ্য · auto-filled from voice or manual',
                                bn: 'ভয়েস থেকে স্বয়ংক্রিয় বা হাতে পূরণ করুন',
                              ),
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  S.pick(
                    lang,
                    en: 'Review and edit the patient history before continuing.',
                    bn: 'পরবর্তী ধাপে যাওয়ার আগে রোগীর তথ্য যাচাই করুন।',
                  ),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'PATIENT NAME *', bn: 'রোগীর নাম *'),
                        controller: _nameController,
                        hint: S.pick(lang, en: 'e.g. Rahim', bn: 'যেমন: রহিম'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'PATIENT AGE *', bn: 'রোগীর বয়স *'),
                        controller: _ageController,
                        hint: S.pick(lang, en: 'e.g. 35', bn: 'যেমন: ৩৫'),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'CHIEF COMPLAINT *', bn: 'মূল সমস্যা *'),
                        controller: _complaintController,
                        hint: S.pick(lang, en: 'e.g. Itching rash', bn: 'যেমন: চুলকানি ও দাগ'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'SYMPTOMS *', bn: 'লক্ষণসমূহ *'),
                        controller: _symptomsController,
                        hint: S.pick(lang, en: 'e.g. itching, redness', bn: 'যেমন: চুলকানি, লালচে ভাব'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'AFFECTED AREA', bn: 'আক্রান্ত স্থান'),
                        controller: _areaController,
                        hint: S.pick(lang, en: 'e.g. Arm, abdomen', bn: 'যেমন: হাত, পেট'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'PROGRESSION', bn: 'অবস্থার পরিবর্তন'),
                        controller: _progressionController,
                        hint: S.pick(lang, en: 'e.g. spreading', bn: 'যেমন: ছড়িয়ে পড়ছে'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'DURATION *', bn: 'সময়কাল *'),
                        controller: _durationController,
                        hint: S.pick(lang, en: 'e.g. 5 days', bn: 'যেমন: ৫ দিন'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _FormFieldBox(
                        label: S.pick(lang, en: 'PREVIOUS TREATMENT', bn: 'পূর্ববর্তী চিকিৎসা'),
                        controller: _treatmentController,
                        hint: S.pick(lang, en: 'e.g. None', bn: 'যেমন: নেই'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  S.pick(
                    lang,
                    en: 'Warning Signs (Safety Floor)',
                    bn: 'সতর্ক লক্ষণ (সেফটি ফ্লোর)',
                  ),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _RedFlagChip(
                      label: 'Fever / জ্বর',
                      selected: state.redFlags.contains('fever'),
                      onSelected: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('fever'),
                    ),
                    _RedFlagChip(
                      label: 'Spreading fast / দ্রুত ছড়াচ্ছে',
                      selected: state.redFlags.contains('spreading'),
                      onSelected: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('spreading'),
                    ),
                    _RedFlagChip(
                      label: 'Severe pain / তীব্র ব্যথা',
                      selected: state.redFlags.contains('pain'),
                      onSelected: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('pain'),
                    ),
                    _RedFlagChip(
                      label: 'Bleeding / রক্তপাত',
                      selected: state.redFlags.contains('bleeding'),
                      onSelected: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('bleeding'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'GENDER / লিঙ্গ',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceAlt,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: Row(
                    children: [
                      _GenderOption(
                        label: S.pick(lang, en: 'Male', bn: 'পুরুষ'),
                        selected: _gender == 'Male',
                        onTap: () => setState(() => _gender = 'Male'),
                      ),
                      _GenderOption(
                        label: S.pick(lang, en: 'Female', bn: 'নারী'),
                        selected: _gender == 'Female',
                        onTap: () => setState(() => _gender = 'Female'),
                      ),
                      _GenderOption(
                        label: S.pick(lang, en: 'Other', bn: 'অন্যান্য'),
                        selected: _gender == 'Other',
                        onTap: () => setState(() => _gender = 'Other'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'DISTRICT / জেলা',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                DistrictPickerField(
                  selectedDistrict: state.district,
                  lang: lang,
                  onChanged: (val) => ref
                      .read(screeningControllerProvider.notifier)
                      .setDistrict(val),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => setState(() => _currentStep = 0),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            S.pick(
                              lang,
                              en: '← Back to Voice',
                              bn: '← ভয়েস ধাপে',
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 6,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        onPressed: () => setState(() => _currentStep = 2),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                S.pick(
                                  lang,
                                  en: 'Save & Continue to Photo',
                                  bn: 'সংরক্ষণ ও ছবি ধাপ',
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // --- Step 3 UI: Skin Photo & Cloud AI Screening ---
  Widget _buildStep3PhotoAndAnalyze(AppLanguage lang, ScreeningState state) {
    final hasImage = state.selectedImageBytes != null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
      children: [
        Card(
          color: AppTheme.softTealBg,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.tips_and_updates_outlined,
                      color: AppTheme.primaryTeal,
                      size: 20,
                    ),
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
                const SizedBox(height: 6),
                _TipRow(
                  text: S.pick(
                    lang,
                    en: 'Use bright, natural lighting and keep the skin in focus.',
                    bn: 'পর্যাপ্ত আলোতে আক্রান্ত স্থানের পরিষ্কার ছবি তুলুন।',
                  ),
                ),
                _TipRow(
                  text: S.pick(
                    lang,
                    en: 'Avoid filters or personal details (face, ID).',
                    bn: 'ফিল্টার বা ব্যক্তিগত তথ্য (মুখ/আইডি) এড়িয়ে চলুন।',
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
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
                      height: 210,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(state.selectedImageBytes!.length / 1024).toStringAsFixed(0)} KB · JPG',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (!kIsWeb) ...[
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _processingImage ? null : _cropImage,
                            icon: const Icon(Icons.crop_rounded, size: 18),
                            label: Text(S.pick(lang, en: 'Crop', bn: 'ক্রপ')),
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _processingImage
                              ? null
                              : () {
                                  _activeFilePath = null;
                                  ref
                                      .read(
                                          screeningControllerProvider.notifier)
                                      .clearImage();
                                },
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 18),
                          label: Text(S.pick(lang, en: 'Remove', bn: 'মুছুন')),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppTheme.scaffoldBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_a_photo_outlined,
                          size: 38,
                          color: AppTheme.primaryTeal,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          S.pick(
                            lang,
                            en: 'No photo selected yet',
                            bn: 'এখনো কোনো ছবি নির্বাচন করা হয়নি',
                          ),
                          style: const TextStyle(
                            fontSize: 13.5,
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
                        icon:
                            const Icon(Icons.photo_library_outlined, size: 18),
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
        const SizedBox(height: 12),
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
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: OutlinedButton(
                onPressed: () => setState(() => _currentStep = 1),
                child: Text(S.pick(lang, en: 'Back', bn: 'পিছনে')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 7,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed:
                    (hasImage && !state.isSubmitting && !_processingImage)
                        ? _submit
                        : null,
                icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    S.pick(
                      lang,
                      en: 'Analyze Skin Photo',
                      bn: 'ত্বকের ছবি পরীক্ষা করুন',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepTab extends StatelessWidget {
  const _StepTab({
    required this.number,
    required this.label,
    required this.active,
    required this.completed,
    required this.onTap,
  });

  final int number;
  final String label;
  final bool active;
  final bool completed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = (active || completed)
        ? AppTheme.primaryTeal
        : AppTheme.textSecondary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? AppTheme.primaryTeal : Colors.transparent,
                width: 2.2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: (active || completed)
                      ? AppTheme.primaryTeal
                      : Colors.transparent,
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.4),
                ),
                child: Center(
                  child: Text(
                    '$number',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: (active || completed) ? Colors.white : color,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active ? AppTheme.textPrimary : AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GenderOption extends StatelessWidget {
  const _GenderOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryTeal : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _FormFieldBox extends StatelessWidget {
  const _FormFieldBox({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13.5),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              fontSize: 13,
              color: AppTheme.textSecondary,
            ),
            filled: true,
            fillColor: AppTheme.surfaceAlt,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
          ),
        ),
      ],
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
          const Text(
            '• ',
            style: TextStyle(
              color: AppTheme.primaryTeal,
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12.5,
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
    required this.label,
    required this.selected,
    required this.onSelected,
  });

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
