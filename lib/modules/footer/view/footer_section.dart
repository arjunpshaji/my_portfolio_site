import 'package:flutter/material.dart';
import 'package:my_portfolio/models/social_links.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// 64px architectural footer mirroring the top navigation cell grid.
class FooterSection extends StatelessWidget {
  final VoidCallback? onBackToTop;

  const FooterSection({super.key, this.onBackToTop});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );
    final location = context.select<PortfolioProvider, String>(
      (p) => p.profile?.location ?? 'Kerala, India',
    );
    final socialLinks = context.select<PortfolioProvider, List<SocialLink>>(
      (p) => p.socialLinks,
    );
    final year = DateTime.now().year;

    final copyright = '© $year ${name.toUpperCase()}  ·  ${location.toUpperCase()}';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.border, width: 1),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Use a wider threshold so copyright + 4 social cells + TOP never
          // overflow on 768px–959px tablet viewports.
          final isCompact = constraints.maxWidth < 960;

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: colors.border, width: 1),
                    ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      Text(
                        copyright,
                        style: monoStyle(
                          context,
                          fontSize: 10,
                          color: colors.mutedText,
                          letterSpacing: 0.4,
                        ),
                      ),
                      if (onBackToTop != null)
                        InkWell(
                          onTap: onBackToTop,
                          child: Text(
                            'TOP ↑',
                            style: monoStyle(
                              context,
                              fontSize: 10,
                              color: colors.bone,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (socialLinks.isNotEmpty)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: socialLinks.asMap().entries.map((entry) {
                        final i = entry.key;
                        final link = entry.value;
                        final isLast = i == socialLinks.length - 1;
                        return Expanded(
                          child: _FooterSocialCell(
                            label: link.label.toUpperCase(),
                            rightBorder: !isLast,
                            onTap: () => launchAppUrl(link.url),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
              ],
            );
          }

          return SizedBox(
            height: 64,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(
                    child: Text(
                      copyright,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: monoStyle(
                        context,
                        fontSize: 10.5,
                        color: colors.mutedText,
                        letterSpacing: 0.45,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                ...socialLinks.map(
                  (link) => _FooterSocialCell(
                    label: link.label.toUpperCase(),
                    leftBorder: true,
                    onTap: () => launchAppUrl(link.url),
                  ),
                ),
                if (onBackToTop != null)
                  _FooterSocialCell(
                    label: 'TOP ↑',
                    leftBorder: true,
                    onTap: onBackToTop!,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FooterSocialCell extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool leftBorder;
  final bool rightBorder;

  const _FooterSocialCell({
    required this.label,
    required this.onTap,
    this.leftBorder = false,
    this.rightBorder = false,
  });

  @override
  State<_FooterSocialCell> createState() => _FooterSocialCellState();
}

class _FooterSocialCellState extends State<_FooterSocialCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: MotionTokens.slotRoll,
          curve: MotionTokens.easeOutQuintic,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _isHovered ? colors.bone : Colors.transparent,
            border: Border(
              left: widget.leftBorder
                  ? BorderSide(color: colors.border, width: 1)
                  : BorderSide.none,
              right: widget.rightBorder
                  ? BorderSide(color: colors.border, width: 1)
                  : BorderSide.none,
            ),
          ),
          child: SlotRollText(
            text: widget.label,
            isHovered: _isHovered,
            style: monoStyle(
              context,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: _isHovered ? colors.boneInk : colors.bone,
              letterSpacing: 0.6,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}
