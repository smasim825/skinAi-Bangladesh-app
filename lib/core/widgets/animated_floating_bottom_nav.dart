import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skinai_bangladesh/core/theme/app_theme.dart';

class FloatingNavDestination {
  const FloatingNavDestination({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}

/// Animated convex-arch floating bottom navigation bar adapted from StudentOS,
/// styled with SkinAI Bangladesh's emerald-teal palette (#0E7C6B) and smooth
/// tap + drag physics.
class AnimatedFloatingBottomNav extends StatefulWidget {
  const AnimatedFloatingBottomNav({
    super.key,
    required this.currentIndex,
    required this.destinations,
    required this.onSelected,
  });

  final int currentIndex;
  final List<FloatingNavDestination> destinations;
  final ValueChanged<int> onSelected;

  @override
  State<AnimatedFloatingBottomNav> createState() =>
      _AnimatedFloatingBottomNavState();
}

class _AnimatedFloatingBottomNavState extends State<AnimatedFloatingBottomNav>
    with SingleTickerProviderStateMixin {
  static const Color _barColor = AppTheme.primaryTeal;
  static const Color _activeCircleColor = Colors.white;
  static const Color _activeIconColor = AppTheme.primaryTeal;
  static const Color _inactiveIconColor = Color(0xFFE6F4F1);
  static const Color _activeLabelColor = Colors.white;
  static const Color _inactiveLabelColor = Color(0xFFB2DFDB);

  static const double _barHeight = 62.0;
  static const double _archHeight = 16.0;
  static const double _archWidth = 84.0;
  static const double _circleSize = 50.0;
  static const double _horizontalPadding = 10.0;
  static const double _minBottomSafeInset = 14.0;
  static const Curve _motionCurve = Curves.easeOutCubic;
  static const Duration _motionDuration = Duration(milliseconds: 260);

  late final AnimationController _indicatorController;
  double _startLeft = 0;
  double _targetLeft = 0;
  double? _dragLeft;
  double _dragStartPointerX = 0;
  double _dragStartPointerY = 0;
  double _dragStartIndicatorLeft = 0;
  bool _isDragging = false;
  bool _isPressed = false;
  double? _lastWidth;

  double _leftForIndex(int index, double width) {
    final innerWidth = width - (2 * _horizontalPadding);
    final tabWidth = innerWidth / widget.destinations.length;
    final center = _horizontalPadding + (index + 0.5) * tabWidth;
    return center - (_archWidth / 2);
  }

  int _activeOrHoveredIndex(double width) {
    if (_dragLeft == null) return widget.currentIndex;
    final tabCount = widget.destinations.length;
    final innerWidth = width - (2 * _horizontalPadding);
    final tabWidth = innerWidth / tabCount;
    final center = _dragLeft! + (_archWidth / 2);
    final normalizedX = center - _horizontalPadding;
    return (normalizedX / tabWidth).floor().clamp(0, tabCount - 1);
  }

  int _tabIndexFromX(double localX, double width) {
    final innerWidth = width - (2 * _horizontalPadding);
    final tabWidth = innerWidth / widget.destinations.length;
    final relativeX = localX - _horizontalPadding;
    return (relativeX / tabWidth)
        .floor()
        .clamp(0, widget.destinations.length - 1);
  }

  @override
  void initState() {
    super.initState();
    _indicatorController = AnimationController(
      vsync: this,
      duration: _motionDuration,
    )..value = 1.0;
  }

  @override
  void didUpdateWidget(covariant AnimatedFloatingBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex && _dragLeft == null) {
      final width = _lastWidth ?? MediaQuery.sizeOf(context).width;
      if (!_indicatorController.isAnimating ||
          (_targetLeft - _leftForIndex(widget.currentIndex, width)).abs() >
              1.0) {
        _animateToIndex(widget.currentIndex, width, oldWidget.currentIndex);
      }
    }
  }

  void _animateToIndex(int index, double width, [int? fromIndex]) {
    final currentPos = _indicatorController.isAnimating
        ? _currentIndicatorLeft(width)
        : _leftForIndex(fromIndex ?? widget.currentIndex, width);
    _startLeft = currentPos;
    _targetLeft = _leftForIndex(index, width);
    _indicatorController.forward(from: 0.0);
  }

  double _currentIndicatorLeft(double width) {
    if (_dragLeft != null) return _dragLeft!;
    if (!_indicatorController.isAnimating) {
      return _leftForIndex(widget.currentIndex, width);
    }
    final t = _motionCurve.transform(_indicatorController.value);
    return _startLeft + (_targetLeft - _startLeft) * t;
  }

  void _onPointerDown(PointerDownEvent event, double width) {
    _dragStartPointerX = event.localPosition.dx;
    _dragStartPointerY = event.localPosition.dy;
    _dragStartIndicatorLeft = _currentIndicatorLeft(width);
    _isDragging = false;
  }

  void _onPointerMove(PointerMoveEvent event, double width) {
    final dx = event.localPosition.dx - _dragStartPointerX;
    final dy = (event.localPosition.dy - _dragStartPointerY).abs();

    if (!_isDragging && dx.abs() > 6.0 && dx.abs() > dy * 1.2) {
      _isDragging = true;
      setState(() => _isPressed = true);
    }

    if (_isDragging) {
      final tabCount = widget.destinations.length;
      final innerWidth = width - (2 * _horizontalPadding);
      final tabWidth = innerWidth / tabCount;
      final minLeft = _horizontalPadding + (tabWidth / 2) - (_archWidth / 2);
      final maxLeft =
          width - _horizontalPadding - (tabWidth / 2) - (_archWidth / 2);

      final circleCenter = _dragStartIndicatorLeft + (_archWidth / 2);
      final touchedNearCircle =
          (_dragStartPointerX - circleCenter).abs() < (_archWidth / 2 + 16.0);

      final double newLeft;
      if (touchedNearCircle) {
        newLeft = (_dragStartIndicatorLeft + dx).clamp(minLeft, maxLeft);
      } else {
        final center = event.localPosition.dx.clamp(
          _horizontalPadding + tabWidth / 2,
          width - _horizontalPadding - tabWidth / 2,
        );
        newLeft = (center - (_archWidth / 2)).clamp(minLeft, maxLeft);
      }

      if (_dragLeft != newLeft) {
        setState(() => _dragLeft = newLeft);
        final hovered = _activeOrHoveredIndex(width);
        if (hovered != widget.currentIndex) {
          HapticFeedback.selectionClick();
          widget.onSelected(hovered);
        }
      }
    }
  }

  void _onPointerUp(PointerUpEvent event, double width) {
    final targetIndex = _isDragging
        ? _activeOrHoveredIndex(width)
        : _tabIndexFromX(event.localPosition.dx, width);
    final releaseLeft = _dragLeft ?? _leftForIndex(widget.currentIndex, width);

    HapticFeedback.lightImpact();

    setState(() {
      _isPressed = false;
      _isDragging = false;
      _dragLeft = null;
      _startLeft = releaseLeft;
      _targetLeft = _leftForIndex(targetIndex, width);
    });

    _indicatorController.forward(from: 0.0);
    widget.onSelected(targetIndex);
  }

  void _onPointerCancel(PointerCancelEvent event, double width) {
    final targetIndex = widget.currentIndex;
    final currentPos = _dragLeft ?? _currentIndicatorLeft(width);
    setState(() {
      _isPressed = false;
      _isDragging = false;
      _startLeft = currentPos;
      _targetLeft = _leftForIndex(targetIndex, width);
      _dragLeft = null;
    });
    _indicatorController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomSafePadding = math.max(viewBottom, _minBottomSafeInset);
    final totalHeight = _barHeight + _archHeight + bottomSafePadding;

    return LayoutBuilder(
      builder: (context, constraints) {
        final navWidth =
            constraints.maxWidth.isFinite && constraints.maxWidth > 0
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width;

        if (_lastWidth == null ||
            ((_lastWidth! - navWidth).abs() > 0.5 &&
                !_indicatorController.isAnimating &&
                _dragLeft == null)) {
          _lastWidth = navWidth;
          _startLeft = _leftForIndex(widget.currentIndex, navWidth);
          _targetLeft = _startLeft;
        } else {
          _lastWidth = navWidth;
        }

        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) => _onPointerDown(event, navWidth),
          onPointerMove: (event) => _onPointerMove(event, navWidth),
          onPointerUp: (event) => _onPointerUp(event, navWidth),
          onPointerCancel: (event) => _onPointerCancel(event, navWidth),
          child: SizedBox(
            width: navWidth,
            height: totalHeight,
            child: AnimatedBuilder(
              animation: _indicatorController,
              builder: (context, _) {
                final indicatorLeft = _currentIndicatorLeft(navWidth);
                final displayedIndex = _activeOrHoveredIndex(navWidth);
                final activeDestination = widget.destinations[displayedIndex];
                final circleLeft =
                    indicatorLeft + (_archWidth - _circleSize) / 2;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _ConvexArchNavBarPainter(
                          barColor: _barColor,
                          archLeft: indicatorLeft,
                          archWidth: _archWidth,
                          archHeight: _archHeight,
                        ),
                      ),
                    ),
                    Positioned(
                      left: _horizontalPadding,
                      right: _horizontalPadding,
                      top: _archHeight,
                      height: _barHeight,
                      child: Row(
                        children: List.generate(
                          widget.destinations.length,
                          (index) {
                            final destination = widget.destinations[index];
                            final isActive = index == displayedIndex;

                            return Expanded(
                              child: Semantics(
                                button: true,
                                selected: isActive,
                                label: destination.label,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => widget.onSelected(index),
                                  child: SizedBox(
                                    height: _barHeight,
                                    child: Stack(
                                      alignment: Alignment.topCenter,
                                      children: [
                                        AnimatedPadding(
                                          duration: _motionDuration,
                                          curve: _motionCurve,
                                          padding: EdgeInsets.only(
                                            top: isActive ? 0.0 : 10.0,
                                          ),
                                          child: AnimatedScale(
                                            duration: _motionDuration,
                                            curve: _motionCurve,
                                            scale: isActive ? 0.65 : 1.0,
                                            child: AnimatedOpacity(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              curve: Curves.easeOut,
                                              opacity: isActive ? 0.0 : 1.0,
                                              child: Icon(
                                                destination.icon,
                                                size: 24,
                                                color: _inactiveIconColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 40.0,
                                          left: 0,
                                          right: 0,
                                          child: AnimatedDefaultTextStyle(
                                            duration: const Duration(
                                              milliseconds: 250,
                                            ),
                                            curve: Curves.easeOut,
                                            style: TextStyle(
                                              color: isActive
                                                  ? _activeLabelColor
                                                  : _inactiveLabelColor,
                                              fontSize: 12,
                                              fontWeight: isActive
                                                  ? FontWeight.w700
                                                  : FontWeight.w500,
                                              height: 1.1,
                                            ),
                                            child: Text(
                                              destination.label,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    // Floating white circle nestled in the convex arch
                    Positioned(
                      top: 6.0,
                      left: circleLeft,
                      width: _circleSize,
                      height: _circleSize,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (_) => setState(() => _isPressed = true),
                        onTapUp: (_) => setState(() => _isPressed = false),
                        onTapCancel: () => setState(() => _isPressed = false),
                        child: AnimatedScale(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          scale: _isPressed ? 1.06 : 1.0,
                          child: Container(
                            width: _circleSize,
                            height: _circleSize,
                            decoration: BoxDecoration(
                              color: _activeCircleColor,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppTheme.softTealBg,
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(
                                    alpha: _isPressed ? 0.24 : 0.16,
                                  ),
                                  blurRadius: _isPressed ? 16 : 12,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 160),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(
                                    scale: Tween<double>(
                                      begin: 0.75,
                                      end: 1.0,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: Icon(
                                  activeDestination.icon,
                                  key: ValueKey<IconData>(
                                    activeDestination.icon,
                                  ),
                                  size: 24,
                                  color: _activeIconColor,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ConvexArchNavBarPainter extends CustomPainter {
  const _ConvexArchNavBarPainter({
    required this.barColor,
    required this.archLeft,
    required this.archWidth,
    required this.archHeight,
  });

  final Color barColor;
  final double archLeft;
  final double archWidth;
  final double archHeight;

  @override
  void paint(Canvas canvas, Size size) {
    const cornerRadius = 18.0;
    final topY = archHeight;
    final halfArch = archWidth / 2;
    final midX = (archLeft + halfArch).clamp(0.0, size.width);
    final xStart = (midX - halfArch).clamp(0.0, size.width);
    final xEnd = (midX + halfArch).clamp(0.0, size.width);

    final leftRadius = cornerRadius.clamp(0.0, xStart);
    final rightRadius = cornerRadius.clamp(0.0, size.width - xEnd);

    final path = Path()..moveTo(0, size.height);

    path.lineTo(0, topY + leftRadius);
    if (leftRadius > 0.5) {
      path.quadraticBezierTo(0, topY, leftRadius, topY);
    } else {
      path.lineTo(0, topY);
    }

    if (xStart > leftRadius) {
      path.lineTo(xStart, topY);
    }

    path.cubicTo(
      xStart + (midX - xStart) * 0.38,
      topY,
      midX - (midX - xStart) * 0.42,
      0.0,
      midX,
      0.0,
    );
    path.cubicTo(
      midX + (xEnd - midX) * 0.42,
      0.0,
      xEnd - (xEnd - midX) * 0.38,
      topY,
      xEnd,
      topY,
    );

    if (size.width - rightRadius > xEnd) {
      path.lineTo(size.width - rightRadius, topY);
    }

    if (rightRadius > 0.5) {
      path.quadraticBezierTo(
        size.width,
        topY,
        size.width,
        topY + rightRadius,
      );
    } else {
      path.lineTo(size.width, topY);
    }

    path.lineTo(size.width, size.height);
    path.close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.16), 10, true);
    canvas.drawPath(path, Paint()..color = barColor);
  }

  @override
  bool shouldRepaint(covariant _ConvexArchNavBarPainter oldDelegate) {
    return oldDelegate.barColor != barColor ||
        oldDelegate.archLeft != archLeft ||
        oldDelegate.archWidth != archWidth ||
        oldDelegate.archHeight != archHeight;
  }
}
