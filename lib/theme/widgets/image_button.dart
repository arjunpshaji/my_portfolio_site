import 'package:flutter/material.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';

/// Sharp 0px-radius hairline social icon button for dark gallery canvas.
class ImageButton extends StatefulWidget {
  final String assetPath;
  final VoidCallback onTap;
  final String? tooltip;

  const ImageButton({
    super.key,
    required this.assetPath,
    required this.onTap,
    this.tooltip,
  });

  @override
  State<ImageButton> createState() => _ImageButtonState();
}

class _ImageButtonState extends State<ImageButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    Widget button = FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _isHovered = v),
      onShowFocusHighlight: (v) => setState(() => _isFocused = v),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: _isHovered ? colors.surface : colors.background,
              borderRadius: BorderRadius.zero,
              border: Border.all(
                color: (_isHovered || _isFocused)
                    ? colors.bone
                    : colors.border,
                width: 1,
              ),
            ),
            alignment: Alignment.center,
            child: MonochromeAssetIcon(
              assetPath: widget.assetPath,
              size: 18,
              showColor: _isHovered,
              lightTint: true,
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip != null) {
      return Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }
    return button;
  }
}
