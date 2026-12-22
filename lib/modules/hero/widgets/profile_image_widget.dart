import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

/// Widescreen cinema-graded sharp 0px-radius hero portrait frame with subtle
/// scroll-linked parallax drift, scale bloom, and architectural corner ticks.
class ProfileImageWidget extends StatelessWidget {
  final bool isCompact;
  final ValueListenable<double>? scrollOffset;

  const ProfileImageWidget({
    super.key,
    required this.isCompact,
    this.scrollOffset,
  });

  // High-contrast warm cinema vermilion duotone matrix grading B&W portrait
  static const ColorFilter _vermilionDuotone = ColorFilter.matrix(<double>[
    0.88, 0.25, 0.08, 0, 26,
    0.20, 0.22, 0.04, 0, 4,
    0.06, 0.08, 0.05, 0, 2,
    0,    0,    0,    1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final profileImage = context.select<PortfolioProvider, String?>(
      (p) => p.profile?.profileImage,
    );
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final useNetwork = profileImage != null &&
        profileImage.isNotEmpty &&
        !profileImage.startsWith('assets/');

    final portrait = ColorFiltered(
      colorFilter: _vermilionDuotone,
      child: useNetwork
          ? Image.network(
              profileImage,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.18),
              errorBuilder: (_, __, ___) => _localPortrait(),
            )
          : _localPortrait(),
    );

    return RepaintBoundary(
      child: AspectRatio(
        aspectRatio: isCompact ? 4 / 3 : 2.15,
        child: HairlineCornerTicks(
          inset: 14,
          tickLength: isCompact ? 10 : 14,
          isHighlighted: false,
          child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.border, width: 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (scrollOffset != null && !reducedMotion)
                ValueListenableBuilder<double>(
                  valueListenable: scrollOffset!,
                  builder: (context, offset, child) {
                    final t = (offset / 900.0).clamp(0.0, 1.0);
                    final scale = 1.0 + (t * 0.075);
                    final dy = t * 42.0;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(
                        scale: scale,
                        child: child,
                      ),
                    );
                  },
                  child: portrait,
                )
              else
                portrait,
              // Subtle bottom vignette for grounded architectural framing
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colors.background.withValues(alpha: 0.42),
                    ],
                    stops: const [0.55, 1.0],
                  ),
                ),
              ),
              // Subtle editorial frame caption inside bottom-left corner
              Positioned(
                left: isCompact ? 16 : 24,
                bottom: isCompact ? 12 : 18,
                child: IgnorePointer(
                  child: Text(
                    'PLATE 01  ·  PORTRAIT',
                    style: monoStyle(
                      context,
                      fontSize: 9.5,
                      color: const Color(0xCCEDEAE3),
                      letterSpacing: 0.7,
                    ),
                  ),
                ),
              ),
              // Subtle scroll cue inside bottom-right that fades on scroll
              if (!isCompact && scrollOffset != null)
                Positioned(
                  right: 24,
                  bottom: 18,
                  child: IgnorePointer(
                    child: ValueListenableBuilder<double>(
                      valueListenable: scrollOffset!,
                      builder: (context, offset, child) {
                        final opacity = (1.0 - (offset / 120.0)).clamp(0.0, 1.0);
                        return Opacity(opacity: opacity, child: child);
                      },
                      child: Text(
                        'SCROLL ↓',
                        style: monoStyle(
                          context,
                          fontSize: 9.5,
                          color: const Color(0xCCEDEAE3),
                          letterSpacing: 0.7,
                        ),
                      ),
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

  Widget _localPortrait() {
    return Image.asset(
      'assets/images/mydp.png',
      fit: BoxFit.cover,
      alignment: const Alignment(0, -0.18),
      semanticLabel: 'Portrait of Arjun P Shaji',
    );
  }
}
