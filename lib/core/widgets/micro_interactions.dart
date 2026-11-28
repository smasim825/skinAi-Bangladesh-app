import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

/// 3-dot bouncing loader (inspired by ABC of UI #11 Dot Loader).
class AnimatedDotLoader extends StatefulWidget {
  const AnimatedDotLoader({
    super.key,
    this.dotSize = 7,
    this.spacing = 5,
    this.colors = const [
      AppTheme.primaryTeal,
      Color(0xFF14B8A6),
      Color(0xFF0EA5E9),
    ],
  });

  final double dotSize;
  final double spacing;
  final List<Color> colors;

  @override
  State<AnimatedDotLoader> createState() => _AnimatedDotLoaderState();
}

class _AnimatedDotLoaderState extends State<AnimatedDotLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(widget.colors.length, (i) {
            final phase = (_controller.value * 2 * math.pi) - (i * 0.9);
            final dy = -math.sin(phase).clamp(0.0, 1.0) * 5.0;
            final scale = 0.85 + 0.3 * math.sin(phase).clamp(0.0, 1.0);
            return Padding(
              padding: EdgeInsets.only(
                right: i == widget.colors.length - 1 ? 0 : widget.spacing,
              ),
              child: Transform.translate(
                offset: Offset(0, dy),
                child: Transform.scale(
                  scale: scale,
                  child: Container(
                    width: widget.dotSize,
                    height: widget.dotSize,
                    decoration: BoxDecoration(
                      color: widget.colors[i],
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

/// Chat typing indicator bubble (inspired by ABC of UI #34 Typing...).
class AnimatedTypingBubble extends StatelessWidget {
  const AnimatedTypingBubble({super.key, this.label = 'Thinking'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.softTealBg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
          border: Border.all(color: AppTheme.primaryTeal.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AnimatedDotLoader(dotSize: 6.5, spacing: 4.5),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryTealDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Animated multi-bar voice equalizer (inspired by ABC of UI #27 Equalizer).
class AnimatedVoiceEqualizer extends StatefulWidget {
  const AnimatedVoiceEqualizer({
    super.key,
    this.barCount = 5,
    this.color = AppTheme.tierUrgent,
    this.height = 18,
  });

  final int barCount;
  final Color color;
  final double height;

  @override
  State<AnimatedVoiceEqualizer> createState() => _AnimatedVoiceEqualizerState();
}

class _AnimatedVoiceEqualizerState extends State<AnimatedVoiceEqualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(widget.barCount, (i) {
              final wave = 0.35 +
                  0.65 *
                      (0.5 +
                          0.5 *
                              math.sin(
                                _controller.value * 2 * math.pi + i * 1.15,
                              ));
              return Container(
                width: 3,
                height: widget.height * wave,
                margin: EdgeInsets.only(
                  right: i == widget.barCount - 1 ? 0 : 2.5,
                ),
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            }),
          );
        },
      ),
    );
  }
}

/// Smooth animated progress bar with percentage pill (ABC of UI #04 Progress Bar).
class AnimatedProgressBar extends StatelessWidget {
  const AnimatedProgressBar({
    super.key,
    required this.progress,
    this.label,
    this.height = 8,
    this.color = AppTheme.primaryTeal,
  });

  final double progress;
  final String? label;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final pct = (clamped * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
        ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: Container(
            height: height,
            width: double.infinity,
            color: AppTheme.softTealBg,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: clamped),
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: value,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [color, const Color(0xFF14B8A6)],
                      ),
                      borderRadius: BorderRadius.circular(height),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact circular download/progress ring (ABC of UI #07 Download / #30 Progress Ring).
class AnimatedDownloadRing extends StatelessWidget {
  const AnimatedDownloadRing({
    super.key,
    required this.isDownloading,
    required this.isDownloaded,
    required this.progress,
    this.size = 36,
  });

  final bool isDownloading;
  final bool isDownloaded;
  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: isDownloaded
            ? AppTheme.primaryTeal.withValues(alpha: 0.14)
            : AppTheme.softTealBg,
        shape: BoxShape.circle,
        border: Border.all(
          color: isDownloaded || isDownloading
              ? AppTheme.primaryTeal.withValues(alpha: 0.45)
              : AppTheme.borderLight,
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isDownloading)
            SizedBox(
              width: size - 4,
              height: size - 4,
              child: CircularProgressIndicator(
                value: progress > 0 ? progress : null,
                strokeWidth: 2.5,
                color: AppTheme.primaryTeal,
                backgroundColor: AppTheme.primaryTeal.withValues(alpha: 0.15),
              ),
            ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: Icon(
              isDownloaded
                  ? Icons.download_done_rounded
                  : isDownloading
                      ? Icons.downloading_rounded
                      : Icons.download_for_offline_outlined,
              key: ValueKey('${isDownloaded}_$isDownloading'),
              size: size * 0.54,
              color: AppTheme.primaryTeal,
            ),
          ),
        ],
      ),
    );
  }
}
