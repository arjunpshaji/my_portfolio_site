import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_portfolio/models/social_links.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/image_button.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

class SocialLinksBar extends StatelessWidget {
  final bool centered;

  const SocialLinksBar({super.key, this.centered = true});

  @override
  Widget build(BuildContext context) {
    final socialLinks = context.select<PortfolioProvider, List<SocialLink>>(
      (p) => p.socialLinks,
    );

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      children: socialLinks.map((link) {
        final label = link.label.toLowerCase();
        final String assetPath;
        if (label.contains('linkedin')) {
          assetPath = 'assets/icons/linkedin_icon.png';
        } else if (label.contains('github')) {
          assetPath = 'assets/icons/github_logo.png';
        } else if (label.contains('instagram')) {
          assetPath = 'assets/icons/instagram_icon.png';
        } else if (label.contains('gmail') || label.contains('email')) {
          assetPath = 'assets/icons/gmail_icon.png';
        } else {
          return const SizedBox.shrink();
        }

        return ImageButton(
          assetPath: assetPath,
          tooltip: link.label,
          onTap: () => launchAppUrl(link.url),
        );
      }).toList(),
    );
  }
}

/// Monumental centered `LET'S TALK` CTA block on primary canvas.
class ContactSection extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const ContactSection({super.key, this.scrollOffset});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final email = context.select<PortfolioProvider, String>(
      (p) => p.profile?.email ?? 'imarjunpshaji@gmail.com',
    );
    final location = context.select<PortfolioProvider, String>(
      (p) => p.profile?.location ?? 'Kerala, India',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.gutter,
            vertical: isCompact ? 64 : 112,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ScrollDepthReveal(
                scrollOffset: scrollOffset,
                yOffset: 28,
                startScale: 0.96,
                startOpacity: 0.2,
                startFraction: 0.98,
                endFraction: 0.62,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const VermilionSquare(size: 5),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'AVAILABLE FOR SELECT ROLES & CONSULTING',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: monoStyle(
                          context,
                          fontSize: 10,
                          color: colors.mutedText,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Dramatic scrubbed emergence directly underneath the sweeping slope cut
              ScrollScrub(
                scrollOffset: scrollOffset,
                startFraction: 0.98,
                endFraction: 0.44,
                curve: MotionTokens.easeOutCubic,
                child: EdgeToEdgeDisplay(
                  text: "LET'S TALK",
                  color: colors.bone,
                  maxHeight: isCompact ? 96 : 188,
                  alignment: Alignment.center,
                ),
                builder: (context, p, child) {
                  final dy = (1.0 - p) * (isCompact ? 48.0 : 88.0);
                  final scale = 0.80 + (0.20 * p);
                  final opacity = (0.22 + (0.78 * p)).clamp(0.0, 1.0);
                  return Opacity(
                    opacity: opacity,
                    child: Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(
                        scale: scale,
                        child: child,
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: isCompact ? 24 : 36),
              ScrollDepthReveal(
                scrollOffset: scrollOffset,
                yOffset: 42,
                startScale: 0.95,
                startOpacity: 0.2,
                startFraction: 0.98,
                endFraction: 0.56,
                child: _EmailStrip(email: email, isCompact: isCompact),
              ),
              const SizedBox(height: 18),
              ScrollDepthReveal(
                scrollOffset: scrollOffset,
                yOffset: 20,
                startScale: 0.98,
                startOpacity: 0.2,
                startFraction: 0.98,
                endFraction: 0.64,
                child: Text(
                  '${location.toUpperCase()}  ·  REMOTE WORLDWIDE',
                  textAlign: TextAlign.center,
                  style: monoStyle(
                    context,
                    fontSize: 10,
                    color: colors.mutedText,
                    letterSpacing: 0.65,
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

class _EmailStrip extends StatefulWidget {
  final String email;
  final bool isCompact;

  const _EmailStrip({required this.email, required this.isCompact});

  @override
  State<_EmailStrip> createState() => _EmailStripState();
}

class _EmailStripState extends State<_EmailStrip> {
  bool _isCopied = false;
  Timer? _copyTimer;

  @override
  void dispose() {
    _copyTimer?.cancel();
    super.dispose();
  }

  void _copyEmail() {
    Clipboard.setData(ClipboardData(text: widget.email));
    fireHaptic(context, (h) => h.success);
    _copyTimer?.cancel();
    setState(() => _isCopied = true);
    _copyTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    final emailText = SelectableText(
      widget.email.toUpperCase(),
      style: monoStyle(
        context,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: colors.bone,
        letterSpacing: 0.5,
      ),
    );

    if (widget.isCompact) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: colors.borderStrong, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: colors.border, width: 1),
                ),
              ),
              alignment: Alignment.center,
              child: emailText,
            ),
            SizedBox(
              height: 46,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _copyEmail,
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          border: Border(
                            right: BorderSide(color: colors.border, width: 1),
                          ),
                        ),
                        child: _isCopied
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const VermilionSquare(size: 5),
                                  const SizedBox(width: 6),
                                  Text(
                                    'COPIED',
                                    style: monoStyle(
                                      context,
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w500,
                                      color: colors.accent,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                ],
                              )
                            : Text(
                                'COPY',
                                style: monoStyle(
                                  context,
                                  fontSize: 10.5,
                                  color: colors.bone,
                                  letterSpacing: 0.6,
                                ),
                              ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: BrutalistButton(
                      label: 'SEND EMAIL',
                      variant: BrutalistButtonVariant.filledBone,
                      minHeight: 46,
                      onPressed: () => launchAppUrl('mailto:${widget.email}'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      height: 48,
      decoration: BoxDecoration(
        border: Border.all(color: colors.borderStrong, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: colors.border, width: 1),
              ),
            ),
            child: emailText,
          ),
          InkWell(
            onTap: _copyEmail,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(color: colors.border, width: 1),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _isCopied
                    ? Row(
                        key: const ValueKey(true),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const VermilionSquare(size: 5),
                          const SizedBox(width: 6),
                          Text(
                            'COPIED',
                            style: monoStyle(
                              context,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w500,
                              color: colors.accent,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ],
                      )
                    : Text(
                        'COPY',
                        key: const ValueKey(false),
                        style: monoStyle(
                          context,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: colors.bone,
                          letterSpacing: 0.6,
                        ),
                      ),
              ),
            ),
          ),
          BrutalistButton(
            label: 'SEND EMAIL',
            variant: BrutalistButtonVariant.filledBone,
            minHeight: 48,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            onPressed: () => launchAppUrl('mailto:${widget.email}'),
          ),
        ],
      ),
    );
  }
}
