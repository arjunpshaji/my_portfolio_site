import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class NavbarWidget extends StatelessWidget {
  final ValueChanged<int> onSectionSelected;

  const NavbarWidget({super.key, required this.onSectionSelected});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final cvUrl = context.select<PortfolioProvider, String?>(
      (p) => p.profile?.cvUrl,
    );
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.background.withValues(alpha: 0.96),
        border: Border(
          bottom: BorderSide(color: colors.border, width: 1),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.contentMaxWidth,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompact = constraints.maxWidth < AppBreakpoints.compact;
                final horizontalPadding = isCompact ? 24.0 : 48.0;

                return Container(
                  height: 68,
                  padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _BrandWordmark(
                        name: name,
                        onTap: () => onSectionSelected(0),
                      ),
                      if (!isCompact)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _NavTextItem(
                              label: 'About',
                              onTap: () => onSectionSelected(1),
                            ),
                            _NavTextItem(
                              label: 'Experience',
                              onTap: () => onSectionSelected(2),
                            ),
                            _NavTextItem(
                              label: 'Skills',
                              onTap: () => onSectionSelected(3),
                            ),
                            _NavTextItem(
                              label: 'Projects',
                              onTap: () => onSectionSelected(4),
                            ),
                            _NavTextItem(
                              label: 'Contact',
                              onTap: () => onSectionSelected(5),
                            ),
                            const SizedBox(width: 16),
                            EditorialButton(
                              label: 'Resume',
                              variant: EditorialButtonVariant.secondary,
                              minHeight: 36,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              onPressed: () {
                                if (cvUrl != null && cvUrl.isNotEmpty) {
                                  launchAppUrl(cvUrl);
                                }
                              },
                            ),
                          ],
                        )
                      else
                        IconButton(
                          tooltip: 'Open navigation menu',
                          icon: Icon(
                            Icons.menu_rounded,
                            color: colors.primaryText,
                            size: 24,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 44,
                            minHeight: 44,
                          ),
                          onPressed: () => _openMobileMenu(context, cvUrl),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _openMobileMenu(BuildContext context, String? cvUrl) {
    final colors = appColor(context);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        side: BorderSide(color: colors.border, width: 1),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: colors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                _MobileMenuRow(
                  index: '01',
                  label: 'About',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSectionSelected(1);
                  },
                ),
                _MobileMenuRow(
                  index: '02',
                  label: 'Experience',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSectionSelected(2);
                  },
                ),
                _MobileMenuRow(
                  index: '03',
                  label: 'Toolkit',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSectionSelected(3);
                  },
                ),
                _MobileMenuRow(
                  index: '04',
                  label: 'Selected Work',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSectionSelected(4);
                  },
                ),
                _MobileMenuRow(
                  index: '05',
                  label: 'Contact',
                  onTap: () {
                    Navigator.pop(ctx);
                    onSectionSelected(5);
                  },
                ),
                if (cvUrl != null && cvUrl.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  EditorialButton(
                    label: 'Download CV',
                    variant: EditorialButtonVariant.primary,
                    onPressed: () {
                      Navigator.pop(ctx);
                      launchAppUrl(cvUrl);
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BrandWordmark extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _BrandWordmark({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MonogramMark(size: 28),
              const SizedBox(width: 10),
              Text(
                name,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.primaryText,
                  letterSpacing: -0.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavTextItem extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _NavTextItem({required this.label, required this.onTap});

  @override
  State<_NavTextItem> createState() => _NavTextItemState();
}

class _NavTextItemState extends State<_NavTextItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return FocusableActionDetector(
      mouseCursor: SystemMouseCursors.click,
      onShowHoverHighlight: (v) => setState(() => _isHovered = v),
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onTap();
            return null;
          },
        ),
      },
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: _isHovered ? colors.accent : colors.secondaryText,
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
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: colors.border, width: 1)),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 36,
              child: Text(
                index,
                style: monoStyle(context, fontSize: 12, color: colors.mutedText),
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: colors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
