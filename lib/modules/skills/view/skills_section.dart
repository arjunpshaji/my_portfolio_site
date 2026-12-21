import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/support/skill_logos.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';

/// Monumental kinetic condensed-display marquee + animated 4×3 architectural
/// hairline toolkit matrix inspired by gojett.framer.website.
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
            bottom: isCompact ? 72 : 112,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kinetic edge-to-edge scrolling marquee (boosts on fast scroll)
              DisplayMarquee(
                text: 'FLUTTER  /  DART  /  CLEAN ARCHITECTURE  /  RIVERPOD  /  BLOC  /  ',
                fontSize: isCompact ? 68 : 116,
                scrollOffset: widget.scrollOffset,
              ),
              SizedBox(height: isCompact ? 40 : 64),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.gutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Label + sharp boxed filter tabs
                    if (isCompact) ...[
                      const BracketLabel(label: 'Toolkit · Core Stack'),
                      const SizedBox(height: 16),
                      _FilterBar(
                        categories: _categories,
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
                            child: _FilterBar(
                              categories: _categories,
                              selectedId: _selectedCategory,
                              onSelected: (id) =>
                                  setState(() => _selectedCategory = id),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 18),

                    // Contact-sheet hairline matrix with smooth filter transitions
                    Container(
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

class _FilterBar extends StatelessWidget {
  final List<({String id, String label})> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const _FilterBar({
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: categories.asMap().entries.map((entry) {
            final i = entry.key;
            final cat = entry.value;
            final isSelected = selectedId == cat.id;
            final isLast = i == categories.length - 1;

            return InkWell(
              onTap: () => onSelected(cat.id),
              child: AnimatedContainer(
                duration: MotionTokens.fast,
                curve: MotionTokens.easeOutQuintic,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? colors.bone : Colors.transparent,
                  border: Border(
                    right: isLast
                        ? BorderSide.none
                        : BorderSide(color: colors.border, width: 1),
                  ),
                ),
                child: Text(
                  cat.label,
                  style: monoStyle(
                    context,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                    color: isSelected ? colors.boneInk : colors.mutedText,
                    letterSpacing: 0.6,
                    height: 1.0,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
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
              height: isCompact ? 128 : 156,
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
                  ? _MatrixCell(skill: skills[index])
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

  const _MatrixCell({required this.skill});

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
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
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
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: dur,
                      curve: MotionTokens.easeOutQuintic,
                      width: _isHovered ? 5 : 0,
                      height: 5,
                      margin: EdgeInsets.only(right: _isHovered ? 6 : 0),
                      color: colors.accent,
                    ),
                    Flexible(
                      child: Text(
                        widget.skill.title.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: monoStyle(
                          context,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: colors.bone,
                          letterSpacing: 0.4,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  widget.skill.category.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(
                    context,
                    fontSize: 9.5,
                    color: _isHovered
                        ? colors.bone.withValues(alpha: 0.72)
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
