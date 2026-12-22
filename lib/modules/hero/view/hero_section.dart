import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/modules/hero/widgets/name_widget.dart';
import 'package:my_portfolio/modules/hero/widgets/profile_image_widget.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// Hero section with sticky `BlendMode.difference` masthead gliding over the
/// widescreen cinema-vermilion portrait — exact signature motion from
/// gojett.framer.website.
class HeroSection extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const HeroSection({super.key, this.scrollOffset});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final tagline = context.select<PortfolioProvider, String>(
      (p) => p.profile?.tagline ?? 'Senior Flutter & Mobile Developer',
    );
    final location = context.select<PortfolioProvider, String>(
      (p) => p.profile?.location ?? 'Kerala, India',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        const horizontalGutter = AppBreakpoints.gutter;
        final topPad = isCompact ? 18.0 : 22.0;
        final imageWidth = constraints.maxWidth - (horizontalGutter * 2);
        final imageHeight = isCompact ? imageWidth * 0.75 : imageWidth / 2.15;
        final maxMastheadHeight = isCompact ? 96.0 : 210.0;
        final maxStickyTravel = (imageHeight * 0.85).clamp(0.0, imageHeight);

        return Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalGutter,
            topPad,
            horizontalGutter,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Sticky Difference-Blend masthead over the scrolling portrait
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Reserve natural masthead vertical space above portrait
                      SizedBox(height: maxMastheadHeight + (isCompact ? 12 : 16)),
                      ProfileImageWidget(
                        isCompact: isCompact,
                        scrollOffset: scrollOffset,
                      ),
                    ],
                  ),
                  if (scrollOffset != null)
                    ValueListenableBuilder<double>(
                      valueListenable: scrollOffset!,
                      builder: (context, offset, child) {
                        final clampedDy =
                            (offset - topPad).clamp(0.0, maxStickyTravel);
                        return Transform.translate(
                          offset: Offset(0, clampedDy),
                          child: child,
                        );
                      },
                      child: DifferenceBlend(
                        child: NameWidget(isCompact: isCompact),
                      ),
                    )
                  else
                    DifferenceBlend(
                      child: NameWidget(isCompact: isCompact),
                    ),
                ],
              ),

              // Architectural 3-cell hairline metadata strip (fixed height on desktop)
              Container(
                decoration: BoxDecoration(
                  color: colors.background,
                  border: Border(
                    left: BorderSide(color: colors.border, width: 1),
                    right: BorderSide(color: colors.border, width: 1),
                    bottom: BorderSide(color: colors.border, width: 1),
                  ),
                ),
                child: isCompact
                    ? Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tagline.toUpperCase(),
                              style: monoStyle(
                                context,
                                fontSize: 10,
                                color: colors.bone,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    location.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: monoStyle(context, fontSize: 10),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const VermilionSquare(size: 5),
                                    const SizedBox(width: 6),
                                    Text(
                                      'AVAILABLE',
                                      style: monoStyle(
                                        context,
                                        fontSize: 10,
                                        color: colors.bone,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    : SizedBox(
                        height: 46,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              flex: 4,
                              child: _MetaStripCell(
                                text: tagline.toUpperCase(),
                                alignment: Alignment.centerLeft,
                                rightBorder: true,
                                color: colors.bone,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: _MetaStripCell(
                                text: location.toUpperCase(),
                                alignment: Alignment.center,
                                rightBorder: true,
                              ),
                            ),
                            Expanded(
                              flex: 4,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 18),
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const VermilionSquare(size: 6),
                                      const SizedBox(width: 8),
                                      Flexible(
                                        child: Text(
                                          'AVAILABLE FOR SELECT ROLES',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: monoStyle(
                                            context,
                                            fontSize: 10,
                                            color: colors.bone,
                                            letterSpacing: 0.55,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaStripCell extends StatelessWidget {
  final String text;
  final Alignment alignment;
  final bool rightBorder;
  final Color? color;

  const _MetaStripCell({
    required this.text,
    required this.alignment,
    this.rightBorder = false,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: alignment,
      decoration: BoxDecoration(
        border: rightBorder
            ? Border(right: BorderSide(color: colors.border, width: 1))
            : null,
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: monoStyle(
          context,
          fontSize: 10,
          color: color ?? colors.mutedText,
          letterSpacing: 0.55,
        ),
      ),
    );
  }
}
