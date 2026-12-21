import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';

/// Monumental edge-to-edge uppercase condensed masthead / section title.
class EdgeToEdgeDisplay extends StatelessWidget {
  final String text;
  final Color? color;
  final double maxHeight;
  final Alignment alignment;

  const EdgeToEdgeDisplay({
    super.key,
    required this.text,
    this.color,
    this.maxHeight = 260,
    this.alignment = Alignment.centerLeft,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: SizedBox(
        width: double.infinity,
        child: FittedBox(
          fit: BoxFit.contain,
          alignment: alignment,
          child: Text(
            text.toUpperCase(),
            maxLines: 1,
            style: displayStyle(
              context,
              fontSize: 220,
              color: color,
              height: 0.84,
              letterSpacing: -1.5,
            ),
          ),
        ),
      ),
    );
  }
}

/// Bracketed uppercase monospace section label (e.g. `[ INTRO ]`).
class BracketLabel extends StatelessWidget {
  final String label;
  final Color? color;

  const BracketLabel({
    super.key,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Text(
      '[ ${label.toUpperCase()} ]',
      style: monoStyle(
        context,
        fontSize: 11,
        color: color ?? colors.mutedText,
        letterSpacing: 0.6,
        height: 1.3,
      ),
    );
  }
}

enum BrutalistButtonVariant { outlinedDark, filledBone, outlinedBone }

/// Sharp 0px-radius architectural CTA button with smooth color inversion and
/// 45° dual-arrow launch echoing gojett.framer.website.
class BrutalistButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final BrutalistButtonVariant variant;
  final IconData? trailingIcon;
  final double minHeight;
  final EdgeInsetsGeometry padding;

  const BrutalistButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = BrutalistButtonVariant.outlinedDark,
    this.trailingIcon = Icons.north_east_rounded,
    this.minHeight = 40,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
  });

  @override
  State<BrutalistButton> createState() => _BrutalistButtonState();
}

class _BrutalistButtonState extends State<BrutalistButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion ? Duration.zero : MotionTokens.invert;

    final Color bg;
    final Color fg;
    final Color borderColor;

    switch (widget.variant) {
      case BrutalistButtonVariant.outlinedDark:
        bg = _isHovered ? colors.bone : Colors.transparent;
        fg = _isHovered ? colors.boneInk : colors.bone;
        borderColor =
            (_isHovered || _isFocused) ? colors.bone : colors.borderStrong;
        break;
      case BrutalistButtonVariant.filledBone:
        bg = _isHovered ? colors.background : colors.bone;
        fg = _isHovered ? colors.bone : colors.boneInk;
        borderColor = _isHovered ? colors.bone : (_isFocused ? colors.accent : bg);
        break;
      case BrutalistButtonVariant.outlinedBone:
        bg = _isHovered ? colors.boneInk : Colors.transparent;
        fg = _isHovered ? colors.bone : colors.boneInk;
        borderColor = colors.boneInk;
        break;
    }

    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _isHovered = v),
      onShowFocusHighlight: (v) => setState(() => _isFocused = v),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: dur,
            curve: MotionTokens.easeOutQuintic,
            constraints: BoxConstraints(minHeight: widget.minHeight),
            padding: widget.padding,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.zero,
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: dur,
                    curve: MotionTokens.easeOutQuintic,
                    style: monoStyle(
                      context,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: fg,
                      letterSpacing: 0.6,
                      height: 1.1,
                    ),
                    child: Text(
                      widget.label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (widget.trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  DiagonalArrowSlot(
                    color: fg,
                    size: 13,
                    icon: widget.trailingIcon!,
                    isHovered: _isHovered,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The only circular UI element on the page (Experience ledger row trigger),
/// flipping solid Bone fill on hover/active with diagonal arrow launch.
class CircularArrowButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isExpanded;
  final bool isRowHovered;
  final bool onBone;

  const CircularArrowButton({
    super.key,
    required this.onPressed,
    this.isExpanded = false,
    this.isRowHovered = false,
    this.onBone = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion ? Duration.zero : MotionTokens.rowReveal;

    final Color stroke;
    final Color fill;
    final Color iconColor;

    if (isRowHovered) {
      stroke = colors.bone;
      fill = colors.bone;
      iconColor = colors.boneInk;
    } else if (isExpanded) {
      stroke = onBone ? colors.boneInk : colors.bone;
      fill = stroke;
      iconColor = onBone ? colors.bone : colors.boneInk;
    } else {
      stroke = onBone ? colors.borderOnBone : colors.borderStrong;
      fill = Colors.transparent;
      iconColor = onBone ? colors.boneInk : colors.bone;
    }

    return Semantics(
      button: true,
      label: isExpanded ? 'Collapse details' : 'Expand details',
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: AnimatedContainer(
          duration: dur,
          curve: MotionTokens.easeOutQuintic,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: fill,
            border: Border.all(color: stroke, width: 1),
          ),
          alignment: Alignment.center,
          child: AnimatedRotation(
            turns: isExpanded ? 0.25 : 0,
            duration: dur,
            curve: MotionTokens.easeOutQuintic,
            child: DiagonalArrowSlot(
              color: iconColor,
              size: 16,
              isHovered: isRowHovered,
            ),
          ),
        ),
      ),
    );
  }
}

/// Ticker-driven continuous display marquee matching gojett.framer.website:
/// 39 px/s right-to-left loop that smoothly pauses on hover and receives a
/// subtle kinetic velocity boost from vertical scrolling.
class DisplayMarquee extends StatefulWidget {
  final String text;
  final double fontSize;
  final ValueListenable<double>? scrollOffset;

  const DisplayMarquee({
    super.key,
    required this.text,
    this.fontSize = 112,
    this.scrollOffset,
  });

  @override
  State<DisplayMarquee> createState() => _DisplayMarqueeState();
}

class _DisplayMarqueeState extends State<DisplayMarquee>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _offsetNotifier = ValueNotifier<double>(0.0);
  Duration _lastElapsed = Duration.zero;
  double _singleWidth = 1.0;
  double _velocityFactor = 1.0;
  double _scrollBoost = 0.0;
  double _lastScrollOffset = 0.0;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _lastScrollOffset = widget.scrollOffset?.value ?? 0.0;
    widget.scrollOffset?.addListener(_onScrollDelta);
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void didUpdateWidget(covariant DisplayMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollOffset != widget.scrollOffset) {
      oldWidget.scrollOffset?.removeListener(_onScrollDelta);
      _lastScrollOffset = widget.scrollOffset?.value ?? 0.0;
      widget.scrollOffset?.addListener(_onScrollDelta);
    }
  }

  void _onScrollDelta() {
    final next = widget.scrollOffset?.value ?? 0.0;
    final delta = (next - _lastScrollOffset).abs();
    _lastScrollOffset = next;
    _scrollBoost = (_scrollBoost + delta * 0.14).clamp(0.0, 220.0);
  }

  @override
  void dispose() {
    widget.scrollOffset?.removeListener(_onScrollDelta);
    _ticker.dispose();
    _offsetNotifier.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final dt = _lastElapsed == Duration.zero
        ? 0.0
        : ((elapsed - _lastElapsed).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _lastElapsed = elapsed;

    if (dt == 0 || _singleWidth <= 1) return;

    // Decay scroll boost back to baseline smoothly
    _scrollBoost *= (1.0 - (dt * 4.5).clamp(0.0, 1.0));
    if (_scrollBoost < 0.2) _scrollBoost = 0.0;

    // Smoothly ramp velocity down to 0 on hover and back to 1 on exit
    final targetVelocity = _isHovered ? 0.0 : 1.0;
    final lerpAlpha = (dt * 6.0).clamp(0.0, 1.0);
    _velocityFactor += (targetVelocity - _velocityFactor) * lerpAlpha;

    if (_velocityFactor < 0.004 && _isHovered && _scrollBoost == 0.0) {
      _velocityFactor = 0.0;
      return;
    }

    final speed =
        MotionTokens.marqueeSpeedPxPerSec * _velocityFactor + _scrollBoost;
    var next = _offsetNotifier.value + (speed * dt);
    if (next >= _singleWidth) {
      next %= _singleWidth;
    }
    _offsetNotifier.value = next;
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final upper = widget.text.toUpperCase();
    final style = displayStyle(
      context,
      fontSize: widget.fontSize,
      color: colors.bone,
      height: 0.9,
      letterSpacing: -0.5,
    );

    return MouseRegion(
      onEnter: (_) => _isHovered = true,
      onExit: (_) => _isHovered = false,
      child: ClipRect(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final painter = TextPainter(
              text: TextSpan(text: upper, style: style),
              textDirection: TextDirection.ltr,
              maxLines: 1,
            )..layout();
            _singleWidth = painter.width;

            if (reducedMotion) {
              return SizedBox(
                height: widget.fontSize * 0.98,
                width: constraints.maxWidth,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(upper, maxLines: 1, style: style),
                ),
              );
            }

            return SizedBox(
              height: widget.fontSize * 0.98,
              width: constraints.maxWidth,
              child: ValueListenableBuilder<double>(
                valueListenable: _offsetNotifier,
                builder: (context, offset, child) {
                  return Transform.translate(
                    offset: Offset(-offset, 0),
                    child: child,
                  );
                },
                child: OverflowBox(
                  maxWidth: double.infinity,
                  alignment: Alignment.topLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(upper, style: style),
                      Text(upper, style: style),
                      Text(upper, style: style),
                      Text(upper, style: style),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Diagonal wedge transition from the Warm Bone Experience section back into
/// Obsidian, subtly tilting its slope as it crosses the viewport.
class DiagonalPolarityCut extends StatelessWidget {
  final Color topColor;
  final Color bottomColor;
  final double height;
  final ValueListenable<double>? scrollOffset;

  const DiagonalPolarityCut({
    super.key,
    required this.topColor,
    required this.bottomColor,
    this.height = 56,
    this.scrollOffset,
  });

  @override
  Widget build(BuildContext context) {
    if (scrollOffset == null || MediaQuery.disableAnimationsOf(context)) {
      return SizedBox(
        width: double.infinity,
        height: height,
        child: CustomPaint(
          painter: _DiagonalCutPainter(
            topColor: topColor,
            bottomColor: bottomColor,
            slopeRightFraction: 0.0,
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: height,
      child: ValueListenableBuilder<double>(
        valueListenable: scrollOffset!,
        builder: (context, _, __) {
          double slopeRight = 0.0;
          final ro = context.findRenderObject();
          if (ro is RenderBox && ro.hasSize) {
            final vh = MediaQuery.sizeOf(context).height;
            final topY = ro.localToGlobal(Offset.zero).dy;
            final progress = (1.0 - (topY / vh)).clamp(0.0, 1.0);
            slopeRight = progress * 0.42;
          }
          return CustomPaint(
            painter: _DiagonalCutPainter(
              topColor: topColor,
              bottomColor: bottomColor,
              slopeRightFraction: slopeRight,
            ),
          );
        },
      ),
    );
  }
}

class _DiagonalCutPainter extends CustomPainter {
  final Color topColor;
  final Color bottomColor;
  final double slopeRightFraction;

  const _DiagonalCutPainter({
    required this.topColor,
    required this.bottomColor,
    this.slopeRightFraction = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bottomPaint = Paint()..color = bottomColor;
    canvas.drawRect(Offset.zero & size, bottomPaint);

    final topPath = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * slopeRightFraction)
      ..lineTo(0, size.height)
      ..close();

    final topPaint = Paint()..color = topColor;
    canvas.drawPath(topPath, topPaint);
  }

  @override
  bool shouldRepaint(covariant _DiagonalCutPainter oldDelegate) {
    return oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor ||
        oldDelegate.slopeRightFraction != slopeRightFraction;
  }
}

/// Renders asset logos in high-contrast monochrome matching the active theme
/// (warm bone on dark Obsidian, obsidian on light Warm Bone), optionally
/// revealing original color on hover.
class MonochromeAssetIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final bool showColor;
  final bool lightTint;

  const MonochromeAssetIcon({
    super.key,
    required this.assetPath,
    this.size = 24,
    this.showColor = false,
    this.lightTint = true,
  });

  static const ColorFilter _boneMonochrome = ColorFilter.matrix(<double>[
    0.20, 0.58, 0.14, 0, 120,
    0.20, 0.58, 0.14, 0, 118,
    0.19, 0.56, 0.13, 0, 110,
    0,    0,    0,    1, 0,
  ]);

  static const ColorFilter _obsidianMonochrome = ColorFilter.matrix(<double>[
    0.21, 0.72, 0.07, 0, 0,
    0.21, 0.72, 0.07, 0, 0,
    0.21, 0.72, 0.07, 0, 0,
    0,    0,    0,    1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final image = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Icon(
        Icons.code_rounded,
        size: size,
        color: appColor(context).bone,
      ),
    );

    if (showColor) {
      return image;
    }

    if (lightTint) {
      return Opacity(
        opacity: isDark ? 0.9 : 0.85,
        child: ColorFiltered(
          colorFilter: isDark ? _boneMonochrome : _obsidianMonochrome,
          child: image,
        ),
      );
    }

    return image;
  }
}

/// Architectural sharp 0px-radius light/dark theme toggle switch with a smooth
/// sliding thumb and cross-fading sun/moon glyphs.
class EditorialLightSwitch extends StatefulWidget {
  final bool isDark;
  final VoidCallback onToggle;

  const EditorialLightSwitch({
    super.key,
    required this.isDark,
    required this.onToggle,
  });

  @override
  State<EditorialLightSwitch> createState() => _EditorialLightSwitchState();
}

class _EditorialLightSwitchState extends State<EditorialLightSwitch> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion
        ? Duration.zero
        : const Duration(milliseconds: 300);

    return Tooltip(
      message: widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) => setState(() => _isHovered = v),
        onShowFocusHighlight: (v) => setState(() => _isFocused = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onToggle();
              return null;
            },
          ),
        },
        child: Semantics(
          toggled: !widget.isDark,
          button: true,
          label: widget.isDark ? 'Switch to light mode' : 'Switch to dark mode',
          child: GestureDetector(
            onTap: widget.onToggle,
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: dur,
              curve: MotionTokens.easeOutQuintic,
              width: 50,
              height: 26,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: widget.isDark ? colors.surface : colors.background,
                borderRadius: BorderRadius.zero,
                border: Border.all(
                  color: (_isHovered || _isFocused)
                      ? colors.bone
                      : colors.borderStrong,
                  width: 1,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Subtle background track icons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          Icons.dark_mode_outlined,
                          size: 11,
                          color: colors.mutedText.withValues(alpha: 0.65),
                        ),
                        Icon(
                          Icons.light_mode_outlined,
                          size: 11,
                          color: colors.mutedText.withValues(alpha: 0.65),
                        ),
                      ],
                    ),
                  ),
                  // Sliding tactile square thumb
                  AnimatedAlign(
                    duration: dur,
                    curve: MotionTokens.easeOutQuintic,
                    alignment: widget.isDark
                        ? Alignment.centerLeft
                        : Alignment.centerRight,
                    child: AnimatedContainer(
                      duration: dur,
                      curve: MotionTokens.easeOutQuintic,
                      width: 20,
                      height: 20,
                      color: colors.bone,
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: dur,
                        switchInCurve: MotionTokens.easeOutQuintic,
                        transitionBuilder: (child, anim) => RotationTransition(
                          turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: Icon(
                          widget.isDark
                              ? Icons.dark_mode_rounded
                              : Icons.light_mode_rounded,
                          key: ValueKey(widget.isDark),
                          size: 12,
                          color: widget.isDark ? colors.boneInk : colors.accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Subtle square vermilion status marker.
class VermilionSquare extends StatelessWidget {
  final double size;

  const VermilionSquare({super.key, this.size = 6});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: appColor(context).accent,
    );
  }
}
