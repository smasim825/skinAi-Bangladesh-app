import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';

class ProcessingScreen extends ConsumerWidget {
  const ProcessingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final state = ref.watch(screeningControllerProvider);

    return PopScope(
      canPop: !state.isSubmitting,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            S.pick(lang, en: 'AI Screening', bn: 'এআই স্ক্রিনিং'),
          ),
          automaticallyImplyLeading: !state.isSubmitting,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: state.phase == ScreeningPhase.error
                ? _ErrorView(
                    lang: lang,
                    message: lang == AppLanguage.bn
                        ? (state.error?.messageBn ?? 'ত্রুটি ঘটেছে।')
                        : (state.error?.messageEn ?? 'An error occurred.'),
                    retryable: state.error?.retryable ?? true,
                    onRetry: () async {
                      final ok = await ref
                          .read(screeningControllerProvider.notifier)
                          .submit();
                      if (ok && context.mounted) {
                        context.pushReplacement('/screen/result');
                      }
                    },
                    onBack: () => context.pop(),
                  )
                : _LoadingView(
                    lang: lang,
                    phase: state.phase,
                    progress: state.uploadProgress,
                    onCancel: () {
                      ref
                          .read(screeningControllerProvider.notifier)
                          .cancelUpload();
                      context.pop();
                    },
                  ),
          ),
        ),
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({
    required this.lang,
    required this.phase,
    required this.progress,
    required this.onCancel,
  });

  final AppLanguage lang;
  final ScreeningPhase phase;
  final double progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final isInferring = phase == ScreeningPhase.inferring;
    final pct = (progress * 100).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppTheme.softTealBg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 3.5,
              color: AppTheme.primaryTeal,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isInferring
              ? S.pick(
                  lang,
                  en: 'Analyzing on Cloud Server...',
                  bn: 'ক্লাউড সার্ভারে বিশ্লেষণ চলছে...',
                )
              : S.pick(
                  lang,
                  en: 'Uploading Photo ($pct%)',
                  bn: 'ছবি আপলোড হচ্ছে ($pct%)',
                ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          isInferring
              ? S.pick(
                  lang,
                  en: 'BD-SkinNet is running inference on the secure server. This usually takes a few seconds.',
                  bn: 'BD-SkinNet নিরাপদ সার্ভারে ছবিটি পরীক্ষা করছে। অনুগ্রহ করে কয়েক সেকেন্ড অপেক্ষা করুন।',
                )
              : S.pick(
                  lang,
                  en: 'Sending compressed image securely over HTTPS...',
                  bn: 'HTTPS-এর মাধ্যমে নিরাপদে ছবি পাঠানো হচ্ছে...',
                ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: isInferring ? null : progress,
            minHeight: 8,
            backgroundColor: AppTheme.borderLight,
            color: AppTheme.primaryTeal,
          ),
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: onCancel,
          child: Text(S.pick(lang, en: 'Cancel', bn: 'বাতিল করুন')),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.lang,
    required this.message,
    required this.retryable,
    required this.onRetry,
    required this.onBack,
  });

  final AppLanguage lang;
  final String message;
  final bool retryable;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 48,
              color: AppTheme.tierUrgent,
            ),
            const SizedBox(height: 14),
            Text(
              S.pick(
                lang,
                en: 'Screening Could Not Complete',
                bn: 'স্ক্রিনিং সম্পন্ন করা যায়নি',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            if (retryable) ...[
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(S.pick(lang, en: 'Retry', bn: 'আবার চেষ্টা করুন')),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton(
              onPressed: onBack,
              child: Text(
                S.pick(
                  lang,
                  en: 'Back to Photo Selection',
                  bn: 'ছবি নির্বাচনের পাতায় ফিরুন',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
