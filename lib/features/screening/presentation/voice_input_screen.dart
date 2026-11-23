import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skinai_bangladesh/core/localization/app_strings.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';
import 'package:skinai_bangladesh/features/screening/application/screening_controller.dart';

/// Step 1 of 3: Voice / Symptom Input screen matching the SkinAI mobile mockup.
class VoiceInputScreen extends ConsumerStatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleMic() {
    setState(() => _isListening = !_isListening);
    if (_isListening) {
      final lang = ref.read(languageProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 3),
          content: Text(
            S.pick(
              lang,
              en: 'Voice transcription API is pending backend deployment. Tap any symptom below to include it.',
              bn: 'ভয়েস ট্রান্সক্রিপশন এপিআই এখনো সার্ভারে যুক্ত হয়নি। নিচের লক্ষণগুলোতে ট্যাপ করে নির্বাচন করুন।',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final state = ref.watch(screeningControllerProvider);

    return Scaffold(
      backgroundColor: AppTheme.primaryTeal,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.primaryTealDark,
              AppTheme.primaryTeal,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              children: [
                // Header: Step 1 of 3 + Exit
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 44),
                    Text(
                      S.pick(
                        lang,
                        en: 'Step 1 of 3: Voice Input',
                        bn: 'ধাপ ১/৩: লক্ষণ ও ভয়েস',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        S.pick(lang, en: 'Exit', bn: 'বাহির'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // 3-step progress bar
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                Text(
                  S.pick(lang, en: 'Tap to Speak', bn: 'কথা বলতে ট্যাপ করুন'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  '(বাংলা / EN)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 28),

                // Waveform + Central Mic Button
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _WaveformBars(
                      animation: _pulseController,
                      active: _isListening,
                    ),
                    const SizedBox(width: 14),
                    GestureDetector(
                      onTap: _toggleMic,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          final scale = _isListening
                              ? 1.0 + (_pulseController.value * 0.08)
                              : 1.0;
                          return Transform.scale(
                            scale: scale,
                            child: Container(
                              width: 112,
                              height: 112,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                _isListening
                                    ? Icons.graphic_eq_rounded
                                    : Icons.mic_rounded,
                                size: 48,
                                color: AppTheme.primaryTeal,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 14),
                    _WaveformBars(
                      animation: _pulseController,
                      active: _isListening,
                      mirrored: true,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                Text(
                  S.pick(
                    lang,
                    en: 'Or tap warning symptoms below',
                    bn: 'অথবা নিচের সতর্ক লক্ষণগুলো নির্বাচন করুন',
                  ),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Interactive Symptom Chips synced with ScreeningController
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _DarkChip(
                      label: S.pick(lang, en: 'Fever', bn: 'জ্বর'),
                      selected: state.redFlags.contains('fever'),
                      onTap: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('fever'),
                    ),
                    _DarkChip(
                      label: S.pick(lang, en: 'Spreading', bn: 'দ্রুত ছড়াচ্ছে'),
                      selected: state.redFlags.contains('spreading'),
                      onTap: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('spreading'),
                    ),
                    _DarkChip(
                      label: S.pick(lang, en: 'Pain', bn: 'তীব্র ব্যথা'),
                      selected: state.redFlags.contains('pain'),
                      onTap: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('pain'),
                    ),
                    _DarkChip(
                      label: S.pick(lang, en: 'Bleeding', bn: 'রক্তপাত'),
                      selected: state.redFlags.contains('bleeding'),
                      onTap: () => ref
                          .read(screeningControllerProvider.notifier)
                          .toggleRedFlag('bleeding'),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Language Segmented Pill: Bengali (বাংলা) | English
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _LangPill(
                        label: 'Bengali (বাংলা)',
                        selected: lang == AppLanguage.bn,
                        onTap: () => ref
                            .read(languageProvider.notifier)
                            .setLanguage(AppLanguage.bn),
                      ),
                      _LangPill(
                        label: 'English',
                        selected: lang == AppLanguage.en,
                        onTap: () => ref
                            .read(languageProvider.notifier)
                            .setLanguage(AppLanguage.en),
                      ),
                    ],
                  ),
                ),

                const Spacer(),

                // Next: Patient Data ->
                ElevatedButton(
                  onPressed: () => context.pushReplacement('/screen/capture'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.primaryTealDark,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        S.pick(
                          lang,
                          en: 'Next: Photo & Details',
                          bn: 'পরবর্তী: ছবি ও তথ্য',
                        ),
                        style: const TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => context.pushReplacement('/screen/capture'),
                  child: Text(
                    S.pick(lang, en: 'Skip', bn: 'এড়িয়ে যান'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WaveformBars extends StatelessWidget {
  const _WaveformBars({
    required this.animation,
    required this.active,
    this.mirrored = false,
  });

  final Animation<double> animation;
  final bool active;
  final bool mirrored;

  static const _heights = [10.0, 18.0, 28.0, 16.0, 34.0, 22.0, 12.0];

  @override
  Widget build(BuildContext context) {
    final bars = mirrored ? _heights.reversed.toList() : _heights;
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(bars.length, (i) {
            final factor = active
                ? (0.55 + 0.45 * ((animation.value + i * 0.15) % 1.0))
                : 0.75;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2),
              width: 3,
              height: bars[i] * factor,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: active ? 0.9 : 0.45),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.primaryTealDark : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _LangPill extends StatelessWidget {
  const _LangPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.primaryTealDark : Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
