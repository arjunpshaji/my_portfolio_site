import 'package:flutter/material.dart';
import 'package:my_portfolio/theme/app_theme.dart';

/// Geometric square monogram mark ("AS") anchoring header and brand identity.
class MonogramMark extends StatelessWidget {
  final double size;

  const MonogramMark({super.key, this.size = 28});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.primaryText,
        borderRadius: BorderRadius.circular(4),
      ),
      alignment: Alignment.center,
      child: Text(
        'AS',
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
          color: colors.surface,
          letterSpacing: -0.4,
          height: 1,
        ),
      ),
    );
  }
}

/// Numbered section rail header used across the editorial sections.
class SectionRailHeader extends StatelessWidget {
  final String index;
  final String title;

  const SectionRailHeader({
    super.key,
    required this.index,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          index,
          style: monoStyle(
            context,
            fontSize: 12,
            color: colors.mutedText,
            fontWeight: FontWeight.w400,
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: colors.primaryText,
              letterSpacing: -0.7,
              height: 1.15,
            ),
          ),
        ),
      ],
    );
  }
}

/// Full-width constrained horizontal rule separating major editorial sections.
class SectionHairlineRule extends StatelessWidget {
  const SectionHairlineRule({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Container(
      width: double.infinity,
      height: 1,
      color: colors.border,
    );
  }
}

enum EditorialButtonVariant { primary, secondary, subtle }

/// Architectural flat button with zero glow and tactile press feedback.
class EditorialButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final EditorialButtonVariant variant;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final EdgeInsetsGeometry padding;
  final double minHeight;

  const EditorialButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = EditorialButtonVariant.primary,
    this.leadingIcon,
    this.trailingIcon,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
    this.minHeight = 44,
  });

  @override
  State<EditorialButton> createState() => _EditorialButtonState();
}

class _EditorialButtonState extends State<EditorialButton> {
  bool _isHovered = false;
  bool _isPressed = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    final Color bg;
    final Color fg;
    final Color borderColor;

    switch (widget.variant) {
      case EditorialButtonVariant.primary:
        bg = (_isHovered || _isPressed) ? colors.accentHover : colors.accent;
        fg = Colors.white;
        borderColor = _isFocused ? colors.primaryText : bg;
        break;
      case EditorialButtonVariant.secondary:
        bg = (_isHovered || _isPressed) ? colors.surfaceMuted : colors.surface;
        fg = colors.primaryText;
        borderColor =
            (_isHovered || _isFocused) ? colors.primaryText : colors.border;
        break;
      case EditorialButtonVariant.subtle:
        bg = (_isHovered || _isPressed)
            ? colors.surfaceMuted
            : Colors.transparent;
        fg = colors.primaryText;
        borderColor = _isFocused ? colors.accent : colors.border;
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
          onTapDown: (_) => setState(() => _isPressed = true),
          onTapUp: (_) => setState(() => _isPressed = false),
          onTapCancel: () => setState(() => _isPressed = false),
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _isPressed ? 0.98 : 1.0,
            duration: const Duration(milliseconds: 120),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              constraints: BoxConstraints(minHeight: widget.minHeight),
              padding: widget.padding,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.leadingIcon != null) ...[
                    Icon(widget.leadingIcon, size: 15, color: fg),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                        letterSpacing: -0.1,
                        height: 1.1,
                      ),
                    ),
                  ),
                  if (widget.trailingIcon != null) ...[
                    const SizedBox(width: 6),
                    Icon(widget.trailingIcon, size: 14, color: fg),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quiet editorial text link with subtle underline on hover.
class EditorialTextLink extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? trailingIcon;
  final Color? color;
  final double fontSize;
  final FontWeight fontWeight;

  const EditorialTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.color,
    this.fontSize = 13.5,
    this.fontWeight = FontWeight.w600,
  });

  @override
  State<EditorialTextLink> createState() => _EditorialTextLinkState();
}

class _EditorialTextLinkState extends State<EditorialTextLink> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final effectiveColor = widget.color ??
        (_isHovered ? colors.accent : colors.primaryText);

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
        link: true,
        label: widget.label,
        child: GestureDetector(
          onTap: widget.onPressed,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: _isFocused
                ? BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: colors.accent, width: 1),
                  )
                : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.label,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: widget.fontSize,
                        fontWeight: widget.fontWeight,
                        color: effectiveColor,
                        letterSpacing: -0.1,
                      ),
                    ),
                    if (widget.trailingIcon != null) ...[
                      const SizedBox(width: 4),
                      Icon(widget.trailingIcon, size: 14, color: effectiveColor),
                    ],
                  ],
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  margin: const EdgeInsets.only(top: 2),
                  height: 1,
                  width: _isHovered ? 32 : 0,
                  color: effectiveColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders colorful asset icons in refined monochrome (optionally restoring
/// original colors on hover) to maintain visual restraint.
class MonochromeAssetIcon extends StatelessWidget {
  final String assetPath;
  final double size;
  final bool showColor;

  const MonochromeAssetIcon({
    super.key,
    required this.assetPath,
    this.size = 20,
    this.showColor = false,
  });

  static const ColorFilter _grayscaleFilter = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0,      0,      0,      1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, __, ___) => Icon(
        Icons.code_rounded,
        size: size,
        color: appColor(context).mutedText,
      ),
    );

    if (showColor) {
      return image;
    }

    return Opacity(
      opacity: 0.82,
      child: ColorFiltered(
        colorFilter: _grayscaleFilter,
        child: image,
      ),
    );
  }
}

/// Restrained "Current" tag for active experience role.
class CurrentTag extends StatelessWidget {
  const CurrentTag({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.accentSoft,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: colors.accent.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Text(
        'Current',
        style: monoStyle(
          context,
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: colors.accent,
          letterSpacing: 0.2,
          height: 1.2,
        ),
      ),
    );
  }
}
