import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/core/widgets/micro_interactions.dart';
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
          iconTheme: const IconThemeData(color: AppTheme.primaryTeal),
          title: Text(
            S.pick(lang, en: 'AI Screening', bn: 'এআই স্ক্রিনিং'),
          ),
          automaticallyImplyLeading: !state.isSubmitting,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Divider(
              height: 1,
              thickness: 1,
              color: AppTheme.primaryTeal.withValues(alpha: 0.25),
            ),
          ),
        ),
        body: Center(
          child: SingleChildScrollView(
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
    final effectiveProgress = isInferring ? 0.65 : progress.clamp(0.05, 0.95);
    final pct = (effectiveProgress * 100).round();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: AppTheme.softTealBg,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.2),
                  color: AppTheme.primaryTeal,
                ),
              ),
              const Icon(
                Icons.center_focus_weak_outlined,
                color: AppTheme.primaryTeal,
                size: 28,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const AnimatedDotLoader(),
        const SizedBox(height: 22),
        Text(
          S.pick(
            lang,
            en: 'Analyzing your skin image',
            bn: 'আপনার ত্বকের ছবি বিশ্লেষণ চলছে',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          S.pick(
            lang,
            en: 'SkinAI is processing your image securely.\nThis may take a few seconds.',
            bn: 'SkinAI নিরাপদভাবে আপনার ছবিটি পরীক্ষা করছে।\nঅনুগ্রহ করে কয়েক সেকেন্ড অপেক্ষা করুন।',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.45,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 16),
        const AnimatedDotLoader(),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isInferring
                  ? S.pick(lang, en: 'Processing image', bn: 'ছবি বিশ্লেষণ')
                  : S.pick(lang, en: 'Preparing image', bn: 'ছবি প্রস্তুত হচ্ছে'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTeal,
              ),
            ),
            Text(
              S.pick(lang, en: 'In progress', bn: 'চলমান'),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTeal,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: isInferring ? null : progress,
            minHeight: 8,
            backgroundColor: AppTheme.borderLight,
            color: AppTheme.primaryTeal,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$pct%',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryTeal,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _StepNode(
                label: S.pick(lang, en: 'Image received', bn: 'ছবি গৃহীত'),
                isDone: true,
                isActive: false,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 17),
              child: SizedBox(
                width: 24,
                child: Divider(thickness: 1.5, color: AppTheme.borderLight),
              ),
            ),
            Expanded(
              child: _StepNode(
                label: S.pick(lang, en: 'AI analysis', bn: 'এআই বিশ্লেষণ'),
                isDone: false,
                isActive: true,
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 17),
              child: SizedBox(
                width: 24,
                child: Divider(thickness: 1.5, color: AppTheme.borderLight),
              ),
            ),
            Expanded(
              child: _StepNode(
                label: S.pick(lang, en: 'Preparing results', bn: 'ফলাফল তৈরি'),
                isDone: false,
                isActive: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        TextButton(
          onPressed: onCancel,
          child: Text(
            S.pick(lang, en: 'Cancel', bn: 'বাতিল করুন'),
            style: const TextStyle(
              color: AppTheme.primaryTeal,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({
    required this.label,
    required this.isDone,
    required this.isActive,
  });

  final String label;
  final bool isDone;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: isDone
                ? AppTheme.softTealBg
                : (isActive ? Colors.white : AppTheme.surfaceAlt),
            shape: BoxShape.circle,
            border: isActive
                ? Border.all(color: AppTheme.primaryTeal, width: 1.5)
                : Border.all(color: AppTheme.borderLight),
          ),
          child: Center(
            child: isDone
                ? const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: AppTheme.primaryTeal,
                  )
                : isActive
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppTheme.primaryTeal,
                        ),
                      )
                    : const Icon(
                        Icons.schedule_rounded,
                        size: 17,
                        color: AppTheme.textSecondary,
                      ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: isActive ? AppTheme.primaryTeal : AppTheme.textSecondary,
          ),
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
