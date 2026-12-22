import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

/// Shared motion tokens calibrated for slow, weighted, buttery editorial physics
/// echoing gojett.framer.website / Lenis smooth scroll.
abstract final class MotionTokens {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration slotRoll = Duration(milliseconds: 260);
  static const Duration invert = Duration(milliseconds: 280);
  static const Duration rowReveal = Duration(milliseconds: 320);
  static const Duration themeFlip = Duration(milliseconds: 420);
  static const Duration cardZoom = Duration(milliseconds: 680);
  static const Duration enterReveal = Duration(milliseconds: 620);
  static const Duration navGlide = Duration(milliseconds: 1200);

  /// Crisp editorial deceleration (approximates cubic-bezier(0.22, 1, 0.36, 1)).
  static const Curve easeOutQuintic = Cubic(0.22, 1.0, 0.36, 1.0);

  /// Long velvety Lenis / GSAP `power4.out` settle curve for anchor glides.
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeOutCubic = Curves.easeOutCubic;

  /// Lenis-feel exponential damping (lower = slower, heavier, silkier tail).
  static const double wheelDamping = 4.2;
  static const double trackpadDamping = 5.4;

  /// Calmed travel multipliers so fast flicks glide like slow cinema film.
  static const double wheelMultiplier = 0.85;
  static const double trackpadMultiplier = 0.72;

  /// Clamped per-event wheel delta so stepped mice never cause harsh jumps.
  static const double maxWheelStep = 210.0;

  /// Cap how far ahead of the viewport target offset can accumulate.
  static const double maxLeadViewportRatio = 1.35;

  /// Measured editorial marquee speed in logical pixels per second.
  static const double marqueeSpeedPxPerSec = 39.0;
}

/// Central reduced-motion resolver: collapses any duration role to
/// [Duration.zero] when the platform requests reduced animations.
Duration resolveMotion(BuildContext context, Duration role) {
  return MediaQuery.disableAnimationsOf(context) ? Duration.zero : role;
}

/// Lenis-inspired slow, weighted smooth-scroll wrapper for both mouse wheels
/// and MacBook trackpads. Leaves touch drag and scrollbar dragging native and
/// instant, clamps velocity spikes, stops cleanly when settled/backgrounded,
/// and yields immediately when interrupted by a pointer down or anchor glide.
class SmoothWheelScroll extends StatefulWidget {
  final ScrollController controller;
  final Widget child;

  const SmoothWheelScroll({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<SmoothWheelScroll> createState() => SmoothWheelScrollState();
}

class SmoothWheelScrollState extends State<SmoothWheelScroll>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  Ticker? _ticker;
  Duration _lastElapsed = Duration.zero;
  double _targetOffset = 0.0;
  double _currentOffset = 0.0;
  double _activeDamping = MotionTokens.wheelDamping;
  bool _isAnimating = false;
  bool _appActive = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_onTick);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appActive = state == AppLifecycleState.resumed;
    if (!_appActive) {
      stop();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.dispose();
    super.dispose();
  }

  /// Immediately yields control (e.g., before programmatic `animateTo`).
  void stop() {
    if (!_isAnimating) return;
    _isAnimating = false;
    _ticker?.stop();
  }

  void _startAnimation() {
    if (_isAnimating || !_appActive) return;
    _isAnimating = true;
    _lastElapsed = Duration.zero;
    _ticker?.start();
  }

  void _onTick(Duration elapsed) {
    final controller = widget.controller;
    if (!controller.hasClients || !_appActive) {
      stop();
      return;
    }

    // Clamp dt tightly to ~30fps worst-case so frame drops never cause leaps
    final dt = _lastElapsed == Duration.zero
        ? 1 / 60
        : ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(0.001, 0.033);
    _lastElapsed = elapsed;

    final maxExtent = controller.position.maxScrollExtent;
    _targetOffset = _targetOffset.clamp(0.0, maxExtent);

    final alpha = 1.0 - math.exp(-_activeDamping * dt);
    _currentOffset = _currentOffset + (_targetOffset - _currentOffset) * alpha;

    if ((_targetOffset - _currentOffset).abs() < 0.15) {
      _currentOffset = _targetOffset;
      controller.jumpTo(_currentOffset.clamp(0.0, maxExtent));
      stop();
      return;
    }

    controller.jumpTo(_currentOffset.clamp(0.0, maxExtent));
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    if (!_appActive || MediaQuery.disableAnimationsOf(context)) return;

    final controller = widget.controller;
    if (!controller.hasClients) return;

    final rawDy = event.scrollDelta.dy;
    if (rawDy == 0) return;

    // Claim the PointerScrollEvent exclusively so SingleChildScrollView does
    // not also jump natively on the same frame (true Lenis single-owner glide).
    GestureBinding.instance.pointerSignalResolver.register(event, (resolved) {
      if (resolved is! PointerScrollEvent || !mounted) return;
      final activeController = widget.controller;
      if (!activeController.hasClients) return;

      final isTrackpad = resolved.kind == PointerDeviceKind.trackpad;
      final multiplier = isTrackpad
          ? MotionTokens.trackpadMultiplier
          : MotionTokens.wheelMultiplier;
      _activeDamping = isTrackpad
          ? MotionTokens.trackpadDamping
          : MotionTokens.wheelDamping;

      final clampedDy = resolved.scrollDelta.dy
          .clamp(-MotionTokens.maxWheelStep, MotionTokens.maxWheelStep);

      final maxExtent = activeController.position.maxScrollExtent;
      final vh = MediaQuery.sizeOf(context).height;
      final maxLead = vh * MotionTokens.maxLeadViewportRatio;

      if (!_isAnimating) {
        _currentOffset = activeController.offset;
        _targetOffset = activeController.offset;
      }

      final proposed = _targetOffset + (clampedDy * multiplier);
      _targetOffset = proposed
          .clamp(_currentOffset - maxLead, _currentOffset + maxLead)
          .clamp(0.0, maxExtent);

      _startAnimation();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Wrap the *content inside* SingleChildScrollView so this Listener sits
    // deeper in the hit-test tree and registers with pointerSignalResolver
    // BEFORE ScrollableState — guaranteeing exclusive Lenis-smooth control
    // over mouse wheel and trackpad scroll signals while keeping touch drag,
    // scrollbar dragging, and keyboard navigation 100% native.
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerSignal: _handlePointerSignal,
      onPointerDown: (_) {
        // Immediately yield control to touch drag or scrollbar interaction
        stop();
      },
      child: widget.child,
    );
  }
}

/// Dual-text vertical slot roll echoing gojett.framer.website's navbar and
/// footer hover micro-interaction.
class SlotRollText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final bool isHovered;
  final Duration duration;

  const SlotRollText({
    super.key,
    required this.text,
    required this.style,
    required this.isHovered,
    this.duration = MotionTokens.slotRoll,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = reducedMotion ? Duration.zero : duration;
    final lineHeight = (style.fontSize ?? 12) * (style.height ?? 1.2);
    final slotHeight = math.max(lineHeight + 4, 16.0);

    return ClipRect(
      child: SizedBox(
        height: slotHeight,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedSlide(
              offset: isHovered ? const Offset(0, -1.15) : Offset.zero,
              duration: effectiveDuration,
              curve: MotionTokens.easeOutQuintic,
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
            ExcludeSemantics(
              child: AnimatedSlide(
                offset: isHovered ? Offset.zero : const Offset(0, 1.15),
                duration: effectiveDuration,
                curve: MotionTokens.easeOutQuintic,
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Diagonal 45-degree dual-arrow launch (`↗`) inside a clipped slot.
class DiagonalArrowSlot extends StatelessWidget {
  final Color color;
  final double size;
  final bool isHovered;
  final IconData icon;
  final Duration duration;

  const DiagonalArrowSlot({
    super.key,
    required this.color,
    this.size = 13,
    required this.isHovered,
    this.icon = Icons.north_east_rounded,
    this.duration = MotionTokens.slotRoll,
  });

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final effectiveDuration = reducedMotion ? Duration.zero : duration;

    return ClipRect(
      child: SizedBox(
        width: size + 2,
        height: size + 2,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedSlide(
              offset: isHovered ? const Offset(1.25, -1.25) : Offset.zero,
              duration: effectiveDuration,
              curve: MotionTokens.easeOutQuintic,
              child: Icon(icon, size: size, color: color),
            ),
            ExcludeSemantics(
              child: AnimatedSlide(
                offset: isHovered ? Offset.zero : const Offset(-1.25, 1.25),
                duration: effectiveDuration,
                curve: MotionTokens.easeOutQuintic,
                child: Icon(icon, size: size, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight one-shot scroll reveal honoring reduced-motion preferences.
/// Triggers cleanly as soon as the widget enters the viewport or mounts
/// above the fold, without hiding content forever on small viewports.
class ScrollReveal extends StatefulWidget {
  final Widget child;
  final ValueListenable<double>? scrollOffset;
  final Duration delay;
  final Duration duration;
  final double yOffset;

  const ScrollReveal({
    super.key,
    required this.child,
    this.scrollOffset,
    this.delay = Duration.zero,
    this.duration = MotionTokens.enterReveal,
    this.yOffset = 22.0,
  });

  @override
  State<ScrollReveal> createState() => _ScrollRevealState();
}

class _ScrollRevealState extends State<ScrollReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;
  bool _hasRevealed = false;
  bool _disposed = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: MotionTokens.easeOutQuintic,
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: Offset(0, widget.yOffset),
      end: Offset.zero,
    ).animate(curved);

    widget.scrollOffset?.addListener(_checkVisibility);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void didUpdateWidget(covariant ScrollReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset?.removeListener(_checkVisibility);
      widget.scrollOffset?.addListener(_checkVisibility);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _delayTimer?.cancel();
    widget.scrollOffset?.removeListener(_checkVisibility);
    _controller.dispose();
    super.dispose();
  }

  void _checkVisibility() {
    if (_hasRevealed || _disposed || !mounted) return;

    if (MediaQuery.disableAnimationsOf(context)) {
      _hasRevealed = true;
      _controller.value = 1.0;
      widget.scrollOffset?.removeListener(_checkVisibility);
      return;
    }

    final renderObject = context.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final viewportHeight = MediaQuery.sizeOf(context).height;
    final top = renderObject.localToGlobal(Offset.zero).dy;
    final triggerY = viewportHeight * 0.94;

    if (top <= triggerY) {
      _hasRevealed = true;
      widget.scrollOffset?.removeListener(_checkVisibility);
      if (widget.delay == Duration.zero) {
        _controller.forward();
      } else {
        _delayTimer = Timer(widget.delay, () {
          if (!_disposed && mounted) {
            _controller.forward();
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.translate(
            offset: _slide.value,
            child: child,
          ),
        );
      },
    );
  }
}

/// Applies true `BlendMode.difference` compositing over content behind the
/// child, matching gojett.framer.website's sticky hero masthead inversion.
class DifferenceBlend extends SingleChildRenderObjectWidget {
  const DifferenceBlend({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderDifferenceBlend();
  }
}

class _RenderDifferenceBlend extends RenderProxyBox {
  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) return;
    context.canvas.saveLayer(
      offset & size,
      Paint()..blendMode = BlendMode.difference,
    );
    super.paint(context, offset);
    context.canvas.restore();
  }
}

/// Razor-thin 2px scroll progress hairline anchored along the bottom of the
/// fixed navbar. Updates via ValueListenable with zero parent rebuilds.
class ScrollProgressBar extends StatelessWidget {
  final ValueListenable<double> scrollProgress;
  final Color color;
  final double height;

  const ScrollProgressBar({
    super.key,
    required this.scrollProgress,
    required this.color,
    this.height = 2.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ValueListenableBuilder<double>(
        valueListenable: scrollProgress,
        builder: (context, progress, _) {
          return Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress.clamp(0.0, 1.0),
              child: Container(
                height: height,
                color: color,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Editorial vertical mask wipe reveal (slides text up out of a clipped box).
class ClippedMaskReveal extends StatefulWidget {
  final Widget child;
  final ValueListenable<double>? scrollOffset;
  final Duration duration;
  final Duration delay;

  const ClippedMaskReveal({
    super.key,
    required this.child,
    this.scrollOffset,
    this.duration = const Duration(milliseconds: 680),
    this.delay = Duration.zero,
  });

  @override
  State<ClippedMaskReveal> createState() => _ClippedMaskRevealState();
}

class _ClippedMaskRevealState extends State<ClippedMaskReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  bool _revealed = false;
  bool _disposed = false;
  Timer? _delayTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _slide = Tween<Offset>(
      begin: const Offset(0, 1.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _controller, curve: MotionTokens.easeOutQuintic),
    );
    widget.scrollOffset?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didUpdateWidget(covariant ClippedMaskReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset?.removeListener(_check);
      widget.scrollOffset?.addListener(_check);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _delayTimer?.cancel();
    widget.scrollOffset?.removeListener(_check);
    _controller.dispose();
    super.dispose();
  }

  void _check() {
    if (_revealed || _disposed || !mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _revealed = true;
      _controller.value = 1.0;
      widget.scrollOffset?.removeListener(_check);
      return;
    }
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) return;
    final top = ro.localToGlobal(Offset.zero).dy;
    if (top <= MediaQuery.sizeOf(context).height * 0.95) {
      _revealed = true;
      widget.scrollOffset?.removeListener(_check);
      if (widget.delay == Duration.zero) {
        _controller.forward();
      } else {
        _delayTimer = Timer(widget.delay, () {
          if (!_disposed && mounted) _controller.forward();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return ClipRect(
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

/// Subtle GPU-only vertical parallax shift driven by the parent scroll offset.
class ScrollParallax extends StatelessWidget {
  final Widget child;
  final ValueListenable<double>? scrollOffset;
  final double maxShift;
  final double baseScale;

  const ScrollParallax({
    super.key,
    required this.child,
    this.scrollOffset,
    this.maxShift = 22.0,
    this.baseScale = 1.08,
  });

  @override
  Widget build(BuildContext context) {
    if (scrollOffset == null || MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return ValueListenableBuilder<double>(
      valueListenable: scrollOffset!,
      builder: (context, _, child) {
        final ro = context.findRenderObject();
        double normalized = 0.0;
        if (ro is RenderBox && ro.hasSize) {
          final vh = MediaQuery.sizeOf(context).height;
          final centerY = ro.localToGlobal(Offset(0, ro.size.height / 2)).dy;
          normalized = ((centerY - vh / 2) / (vh * 0.72)).clamp(-1.0, 1.0);
        }
        return RepaintBoundary(
          child: Transform.translate(
            offset: Offset(0, -normalized * maxShift),
            child: Transform.scale(
              scale: baseScale,
              child: child,
            ),
          ),
        );
      },
      child: child,
    );
  }
}

/// GSAP ScrollTrigger-equivalent continuous scroll scrub widget.
/// Computes normalized progress `0.0 -> 1.0` as the widget's top edge travels
/// from [startFraction] of viewport height to [endFraction] of viewport height.
class ScrollScrub extends StatefulWidget {
  final ValueListenable<double>? scrollOffset;
  final double startFraction;
  final double endFraction;
  final Curve curve;
  final Widget? child;
  final Widget Function(BuildContext context, double progress, Widget? child)
      builder;

  const ScrollScrub({
    super.key,
    required this.scrollOffset,
    required this.builder,
    this.startFraction = 0.96,
    this.endFraction = 0.28,
    this.curve = Curves.linear,
    this.child,
  });

  @override
  State<ScrollScrub> createState() => _ScrollScrubState();
}

class _ScrollScrubState extends State<ScrollScrub> {
  final ValueNotifier<double> _progress = ValueNotifier<double>(0.0);
  bool _scheduledSync = false;

  @override
  void initState() {
    super.initState();
    widget.scrollOffset?.addListener(_syncProgress);
    _schedulePostFrameSync();
  }

  @override
  void didUpdateWidget(covariant ScrollScrub oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset?.removeListener(_syncProgress);
      widget.scrollOffset?.addListener(_syncProgress);
      _schedulePostFrameSync();
    }
  }

  @override
  void dispose() {
    widget.scrollOffset?.removeListener(_syncProgress);
    _progress.dispose();
    super.dispose();
  }

  void _schedulePostFrameSync() {
    if (_scheduledSync) return;
    _scheduledSync = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduledSync = false;
      _syncProgress();
    });
  }

  void _syncProgress() {
    if (!mounted) return;
    if (widget.scrollOffset == null ||
        MediaQuery.disableAnimationsOf(context)) {
      _progress.value = 1.0;
      return;
    }

    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) return;

    final vh = MediaQuery.sizeOf(context).height;
    final startY = vh * widget.startFraction;
    final endY = vh * widget.endFraction;
    final span = (startY - endY).abs().clamp(1.0, double.infinity);
    final topY = ro.localToGlobal(Offset.zero).dy;
    final raw = ((startY - topY) / span).clamp(0.0, 1.0);
    final curved = widget.curve.transform(raw);
    if ((_progress.value - curved).abs() > 0.001) {
      _progress.value = curved;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.scrollOffset == null ||
        MediaQuery.disableAnimationsOf(context)) {
      return widget.builder(context, 1.0, widget.child);
    }

    return RepaintBoundary(
      child: ValueListenableBuilder<double>(
        valueListenable: _progress,
        child: widget.child,
        builder: (context, value, child) =>
            widget.builder(context, value, child),
      ),
    );
  }
}

/// GSAP-style scrubbed depth entrance: continuous vertical glide, subtle scale
/// bloom, and opacity lift locked directly to scroll progress (never stuck at 0).
class ScrollDepthReveal extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;
  final Widget child;
  final double yOffset;
  final double xOffset;
  final double startScale;
  final double startOpacity;
  final double startFraction;
  final double endFraction;

  const ScrollDepthReveal({
    super.key,
    required this.scrollOffset,
    required this.child,
    this.yOffset = 44.0,
    this.xOffset = 0.0,
    this.startScale = 0.96,
    this.startOpacity = 0.18,
    this.startFraction = 0.98,
    this.endFraction = 0.56,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollScrub(
      scrollOffset: scrollOffset,
      startFraction: startFraction,
      endFraction: endFraction,
      curve: MotionTokens.easeOutCubic,
      child: child,
      builder: (context, p, child) {
        final dx = xOffset * (1.0 - p);
        final dy = yOffset * (1.0 - p);
        final scale = startScale + (1.0 - startScale) * p;
        final opacity =
            (startOpacity + (1.0 - startOpacity) * p).clamp(0.0, 1.0);
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Architectural `1px` hairline rule that draws cleanly across the viewport
/// (`scaleX: 0 -> 1`) as its section scrolls into view.
class ScrollHairlineRule extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;
  final Color color;
  final double thickness;
  final Alignment origin;

  const ScrollHairlineRule({
    super.key,
    required this.scrollOffset,
    required this.color,
    this.thickness = 1.0,
    this.origin = Alignment.centerLeft,
  });

  @override
  Widget build(BuildContext context) {
    return ScrollScrub(
      scrollOffset: scrollOffset,
      startFraction: 0.96,
      endFraction: 0.52,
      curve: MotionTokens.easeOutQuintic,
      builder: (context, p, _) {
        return SizedBox(
          width: double.infinity,
          height: thickness,
          child: Align(
            alignment: origin,
            child: FractionallySizedBox(
              widthFactor: p.clamp(0.02, 1.0),
              child: Container(height: thickness, color: color),
            ),
          ),
        );
      },
    );
  }
}

/// Smoothly counts up numeric strings (e.g. `4+`, `100%`, `2`) once visible
/// while honoring reduced motion by displaying the final value immediately.
class ScrollCounterText extends StatefulWidget {
  final String value;
  final TextStyle style;
  final ValueListenable<double>? scrollOffset;
  final Duration duration;

  const ScrollCounterText({
    super.key,
    required this.value,
    required this.style,
    this.scrollOffset,
    this.duration = const Duration(milliseconds: 900),
  });

  @override
  State<ScrollCounterText> createState() => _ScrollCounterTextState();
}

class _ScrollCounterTextState extends State<ScrollCounterText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;
  bool _started = false;
  double? _targetNumber;
  String _suffix = '';

  @override
  void initState() {
    super.initState();
    _parseValue(widget.value);
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _anim = CurvedAnimation(
      parent: _controller,
      curve: MotionTokens.easeOutQuintic,
    );
    widget.scrollOffset?.addListener(_checkStart);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkStart());
  }

  void _parseValue(String raw) {
    final match = RegExp(r'^(\d+(?:\.\d+)?)(.*)$').firstMatch(raw.trim());
    if (match != null) {
      _targetNumber = double.tryParse(match.group(1)!);
      _suffix = match.group(2) ?? '';
    } else {
      _targetNumber = null;
      _suffix = '';
    }
  }

  @override
  void didUpdateWidget(covariant ScrollCounterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _parseValue(widget.value);
    }
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset?.removeListener(_checkStart);
      widget.scrollOffset?.addListener(_checkStart);
      _checkStart();
    }
  }

  @override
  void dispose() {
    widget.scrollOffset?.removeListener(_checkStart);
    _controller.dispose();
    super.dispose();
  }

  void _checkStart() {
    if (_started || !mounted) return;
    if (MediaQuery.disableAnimationsOf(context) || _targetNumber == null) {
      _started = true;
      _controller.value = 1.0;
      widget.scrollOffset?.removeListener(_checkStart);
      return;
    }
    final ro = context.findRenderObject();
    if (ro is! RenderBox || !ro.hasSize) return;
    final vh = MediaQuery.sizeOf(context).height;
    if (ro.localToGlobal(Offset.zero).dy <= vh * 0.94) {
      _started = true;
      widget.scrollOffset?.removeListener(_checkStart);
      _controller.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context) || _targetNumber == null) {
      return Text(widget.value, style: widget.style);
    }
    final target = _targetNumber!;
    final isWhole = target == target.roundToDouble();
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final current = target * _anim.value;
        final formatted = isWhole
            ? current.round().toString()
            : current.toStringAsFixed(1);
        return Text('$formatted$_suffix', style: widget.style);
      },
    );
  }
}
