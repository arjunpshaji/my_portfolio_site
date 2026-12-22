import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/models/projects.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// Fixed 64px frosted-glass architectural navbar (`#0E0E0EB8` + 16px blur)
/// with vertical dual-text slot-roll links matching gojett.framer.website.
class NavbarWidget extends StatelessWidget {
  final ValueChanged<int> onSectionSelected;
  final ValueListenable<double>? scrollProgress;

  const NavbarWidget({
    super.key,
    required this.onSectionSelected,
    this.scrollProgress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );
    final latestProject = context.select<PortfolioProvider, Project?>(
      (p) => p.projects.isNotEmpty ? p.projects.last : null,
    );
    final isDark = context.select<ThemeController?, bool>(
      (c) => c?.isDark ?? true,
    );
    final themeController = context.read<ThemeController?>();

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: colors.background.withValues(alpha: 0.72),
            border: Border(
              bottom: BorderSide(color: colors.border, width: 1),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isCompact =
                        constraints.maxWidth < AppBreakpoints.compact;
                    final showFeaturedCell = constraints.maxWidth >= 1040;

                    return SizedBox(
                      height: 64,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Brand wordmark cell
                          Flexible(
                            child: _NavBoxCell(
                              rightBorder: true,
                              padding: EdgeInsets.symmetric(
                                horizontal: isCompact ? 16 : 24,
                              ),
                              onTap: () => onSectionSelected(0),
                              child: Text(
                                name.toUpperCase(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: displayStyle(
                                  context,
                                  fontSize: isCompact ? 22 : 24,
                                  height: 1.0,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),

                          const Spacer(),

                          if (!isCompact) ...[
                            if (showFeaturedCell && latestProject != null)
                              _FeaturedWorkCell(
                                projectTitle: latestProject.title,
                                onTap: () => onSectionSelected(2),
                              ),
                            _NavLinkCell(
                              label: 'WORK',
                              onTap: () => onSectionSelected(2),
                            ),
                            _NavLinkCell(
                              label: 'ABOUT',
                              onTap: () => onSectionSelected(1),
                            ),
                            _NavLinkCell(
                              label: 'EXPERIENCE',
                              onTap: () => onSectionSelected(4),
                            ),
                            _NavLinkCell(
                              label: 'CONTACT',
                              leftBorder: true,
                              onTap: () => onSectionSelected(5),
                            ),
                            if (themeController != null)
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: colors.border,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: EditorialLightSwitch(
                                  isDark: isDark,
                                  onToggle: themeController.toggle,
                                ),
                              ),
                          ] else ...[
                            if (themeController != null)
                              Container(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: colors.border,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: EditorialLightSwitch(
                                  isDark: isDark,
                                  onToggle: themeController.toggle,
                                ),
                              ),
                            _NavBoxCell(
                              leftBorder: true,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              onTap: () => _openMobileMenu(context, name),
                              child: Text(
                                'MENU',
                                style: monoStyle(
                                  context,
                                  fontSize: 11,
                                  color: colors.bone,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
                if (scrollProgress != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: ScrollProgressBar(
                      scrollProgress: scrollProgress!,
                      color: colors.accent,
                      height: 2,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openMobileMenu(BuildContext context, String name) {
    final colors = appColor(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.background,
      shape: Border(
        top: BorderSide(color: colors.borderStrong, width: 1),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: colors.border, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '[ NAVIGATION ]',
                      style: monoStyle(context, fontSize: 11),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.bone,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 36, minHeight: 36),
                    ),
                  ],
                ),
              ),
              _MobileMenuRow(
                index: '01',
                label: 'ABOUT',
                onTap: () {
                  Navigator.pop(ctx);
                  onSectionSelected(1);
                },
              ),
              _MobileMenuRow(
                index: '02',
                label: 'WORK',
                onTap: () {
                  Navigator.pop(ctx);
                  onSectionSelected(2);
                },
              ),
              _MobileMenuRow(
                index: '03',
                label: 'TOOLKIT',
                onTap: () {
                  Navigator.pop(ctx);
                  onSectionSelected(3);
                },
              ),
              _MobileMenuRow(
                index: '04',
                label: 'EXPERIENCE',
                onTap: () {
                  Navigator.pop(ctx);
                  onSectionSelected(4);
                },
              ),
              _MobileMenuRow(
                index: '05',
                label: 'CONTACT',
                onTap: () {
                  Navigator.pop(ctx);
                  onSectionSelected(5);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavBoxCell extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry padding;
  final bool leftBorder;
  final bool rightBorder;

  const _NavBoxCell({
    required this.child,
    required this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
    this.leftBorder = false,
    this.rightBorder = false,
  });

  @override
  State<_NavBoxCell> createState() => _NavBoxCellState();
}

class _NavBoxCellState extends State<_NavBoxCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          fireHaptic(context, (h) => h.select);
          widget.onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: MotionTokens.fast,
          curve: MotionTokens.easeOutQuintic,
          padding: widget.padding,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _isHovered
                ? colors.surface.withValues(alpha: 0.85)
                : Colors.transparent,
            border: Border(
              left: widget.leftBorder
                  ? BorderSide(color: colors.border, width: 1)
                  : BorderSide.none,
              right: widget.rightBorder
                  ? BorderSide(color: colors.border, width: 1)
                  : BorderSide.none,
            ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

class _FeaturedWorkCell extends StatefulWidget {
  final String projectTitle;
  final VoidCallback onTap;

  const _FeaturedWorkCell({
    required this.projectTitle,
    required this.onTap,
  });

  @override
  State<_FeaturedWorkCell> createState() => _FeaturedWorkCellState();
}

class _FeaturedWorkCellState extends State<_FeaturedWorkCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: _NavBoxCell(
        leftBorder: true,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        onTap: widget.onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(
                  color: _isHovered ? colors.accent : colors.borderStrong,
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(3),
              child: MonochromeAssetIcon(
                assetPath: 'assets/icons/dart_logo.png',
                size: 14,
                showColor: _isHovered,
                lightTint: true,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'LATEST · ',
              style: monoStyle(
                context,
                fontSize: 10,
                color: colors.mutedText,
                letterSpacing: 0.55,
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 180),
              child: Text(
                widget.projectTitle.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: monoStyle(
                  context,
                  fontSize: 10,
                  color: colors.bone,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavLinkCell extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final bool leftBorder;

  const _NavLinkCell({
    required this.label,
    required this.onTap,
    this.leftBorder = true,
  });

  @override
  State<_NavLinkCell> createState() => _NavLinkCellState();
}

class _NavLinkCellState extends State<_NavLinkCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          fireHaptic(context, (h) => h.select);
          widget.onTap();
        },
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: MotionTokens.slotRoll,
          curve: MotionTokens.easeOutQuintic,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: _isHovered ? colors.bone : Colors.transparent,
            border: Border(
              left: widget.leftBorder
                  ? BorderSide(color: colors.border, width: 1)
                  : BorderSide.none,
            ),
          ),
          child: SlotRollText(
            text: widget.label,
            isHovered: _isHovered,
            style: monoStyle(
              context,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
              color: _isHovered ? colors.boneInk : colors.bone,
              letterSpacing: 0.7,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileMenuRow extends StatelessWidget {
  final String index;
  final String label;
  final VoidCallback onTap;

  const _MobileMenuRow({
    required this.index,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: colors.border, width: 1),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                index,
                style: monoStyle(context, fontSize: 11, color: colors.mutedText),
              ),
            ),
            Expanded(
              child: Text(
                label,
                style: displayStyle(context, fontSize: 32, height: 0.95),
              ),
            ),
            Icon(Icons.north_east_rounded, size: 18, color: colors.bone),
          ],
        ),
      ),
    );
  }
}
