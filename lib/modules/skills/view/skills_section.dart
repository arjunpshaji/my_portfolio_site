import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/support/skill_logos.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';

/// Monumental kinetic condensed-display marquee framed by 1px hairlines +
/// sliding-indicator filter bar + numbered contact-sheet toolkit matrix.
class SkillsSection extends StatefulWidget {
  final ValueListenable<double>? scrollOffset;

  const SkillsSection({super.key, this.scrollOffset});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  String _selectedCategory = 'All';

  static const List<({String id, String label})> _categories = [
    (id: 'All', label: 'ALL'),
    (id: 'Mobile & Core', label: 'MOBILE'),
    (id: 'State Management', label: 'STATE'),
    (id: 'Backend & Cloud', label: 'BACKEND'),
    (id: 'Tools & Web', label: 'WEB'),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);

    final filteredSkills = _selectedCategory == 'All'
        ? skillData
        : skillData.where((s) => s.category == _selectedCategory).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < AppBreakpoints.compact;
        final int columns =
            width >= AppBreakpoints.expanded ? 4 : (width >= 600 ? 3 : 2);

        return Padding(
          padding: EdgeInsets.only(
            top: isCompact ? 72 : 120,
            bottom: isCompact ? 72 : 116,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Monumental kinetic display marquee framed between scrubbed hairlines
              ScrollHairlineRule(
                scrollOffset: widget.scrollOffset,
                color: colors.bone.withValues(alpha: 0.42),
              ),
              ScrollScrub(
                scrollOffset: widget.scrollOffset,
                startFraction: 0.98,
                endFraction: 0.48,
                curve: MotionTokens.easeOutCubic,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: isCompact ? 14 : 20),
                  child: DisplayMarquee(
                    text:
                        'FLUTTER  /  DART  /  CLEAN ARCHITECTURE  /  RIVERPOD  /  BLOC  /  ',
                    fontSize: isCompact ? 72 : 128,
                    scrollOffset: widget.scrollOffset,
                  ),
                ),
                builder: (context, p, child) {
                  return Transform.scale(
                    scale: 0.94 + (0.06 * p),
                    child: Opacity(
                      opacity: (0.3 + 0.7 * p).clamp(0.0, 1.0),
                      child: child,
                    ),
                  );
                },
              ),
              ScrollHairlineRule(
                scrollOffset: widget.scrollOffset,
                color: colors.bone.withValues(alpha: 0.42),
                origin: Alignment.centerRight,
              ),
              SizedBox(height: isCompact ? 40 : 64),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.gutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Label + sliding-indicator segmented filter bar
                    if (isCompact) ...[
                      const BracketLabel(label: 'Toolkit · Core Stack'),
                      const SizedBox(height: AppSpacing.md),
                      EditorialSegmentBar(
                        items: _categories,
                        selectedId: _selectedCategory,
                        onSelected: (id) =>
                            setState(() => _selectedCategory = id),
                      ),
                    ] else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const BracketLabel(label: 'Toolkit · Core Stack'),
                          const SizedBox(width: 24),
                          Flexible(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 460),
                              child: EditorialSegmentBar(
                                items: _categories,
                                selectedId: _selectedCategory,
                                onSelected: (id) =>
                                    setState(() => _selectedCategory = id),
                              ),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 18),

                    // Numbered contact-sheet hairline matrix
                    ScrollDepthReveal(
                      scrollOffset: widget.scrollOffset,
                      yOffset: 44,
                      startScale: 0.97,
                      startOpacity: 0.25,
                      startFraction: 0.98,
                      endFraction: 0.56,
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.border, width: 1),
                        ),
                        child: AnimatedSwitcher(
                          duration: reducedMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 280),
                          switchInCurve: MotionTokens.easeOutQuintic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 0.03),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: _ToolkitMatrix(
                            key: ValueKey('$_selectedCategory-$columns'),
                            skills: filteredSkills,
                            columns: columns,
                            isCompact: isCompact,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ToolkitMatrix extends StatelessWidget {
  final List<SkillLogos> skills;
  final int columns;
  final bool isCompact;

  const _ToolkitMatrix({
    super.key,
    required this.skills,
    required this.columns,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final rows = <Widget>[];
    final rowCount = (skills.length / columns).ceil();

    for (var r = 0; r < rowCount; r++) {
      final rowChildren = <Widget>[];
      for (var c = 0; c < columns; c++) {
        final index = r * columns + c;
        final isLastCol = c == columns - 1;
        final isLastRow = r == rowCount - 1;

        rowChildren.add(
          Expanded(
            child: Container(
              height: isCompact ? 132 : 162,
              decoration: BoxDecoration(
                border: Border(
                  right: isLastCol
                      ? BorderSide.none
                      : BorderSide(color: colors.border, width: 1),
                  bottom: isLastRow
                      ? BorderSide.none
                      : BorderSide(color: colors.border, width: 1),
                ),
              ),
              child: index < skills.length
                  ? _MatrixCell(
                      skill: skills[index],
                      indexLabel: (index + 1).toString().padLeft(2, '0'),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        );
      }
      rows.add(Row(children: rowChildren));
    }

    return Column(children: rows);
  }
}

class _MatrixCell extends StatefulWidget {
  final SkillLogos skill;
  final String indexLabel;

  const _MatrixCell({
    required this.skill,
    required this.indexLabel,
  });

  @override
  State<_MatrixCell> createState() => _MatrixCellState();
}

class _MatrixCellState extends State<_MatrixCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion ? Duration.zero : MotionTokens.fast;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: dur,
        curve: MotionTokens.easeOutQuintic,
        color: _isHovered ? colors.surface : colors.background,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Contact-sheet index corner
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.indexLabel,
                  style: monoStyle(
                    context,
                    fontSize: 9,
                    color: _isHovered
                        ? colors.bone
                        : colors.mutedText.withValues(alpha: 0.72),
                    letterSpacing: 0.4,
                    height: 1.0,
                  ),
                ),
                AnimatedContainer(
                  duration: dur,
                  width: _isHovered ? 5 : 0,
                  height: 5,
                  color: colors.accent,
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: AnimatedScale(
                  scale: _isHovered ? 1.14 : 1.0,
                  duration: dur,
                  curve: MotionTokens.easeOutQuintic,
                  child: MonochromeAssetIcon(
                    assetPath: widget.skill.assetPath,
                    size: 32,
                    showColor: _isHovered,
                    lightTint: true,
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.skill.title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(
                    context,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: colors.bone,
                    letterSpacing: 0.45,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.skill.category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(
                    context,
                    fontSize: 9,
                    color: _isHovered
                        ? colors.bone.withValues(alpha: 0.75)
                        : colors.mutedText,
                    letterSpacing: 0.35,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
