import 'package:flutter/material.dart';
import 'package:my_portfolio/support/skill_logos.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';

class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Mobile & Core',
    'State Management',
    'Backend & Cloud',
    'Tools & Web',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    final filteredSkills = _selectedCategory == 'All'
        ? skillData
        : skillData.where((s) => s.category == _selectedCategory).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < AppBreakpoints.compact;
        final verticalPadding = isCompact ? 56.0 : 88.0;

        final int columns = width >= AppBreakpoints.expanded
            ? 4
            : (width >= 600 ? 3 : 2);

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header + underlined text-tab filter bar
              if (isCompact) ...[
                const SectionRailHeader(index: '03', title: 'Toolkit'),
                const SizedBox(height: 20),
                _FilterTabBar(
                  categories: _categories,
                  selectedCategory: _selectedCategory,
                  onSelected: (cat) => setState(() => _selectedCategory = cat),
                ),
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SectionRailHeader(index: '03', title: 'Toolkit'),
                    const SizedBox(width: 24),
                    Flexible(
                      child: _FilterTabBar(
                        categories: _categories,
                        selectedCategory: _selectedCategory,
                        onSelected: (cat) =>
                            setState(() => _selectedCategory = cat),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 28),

              // Hairline-bordered flat grid matrix
              Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: _HairlineSkillMatrix(
                  skills: filteredSkills,
                  columns: columns,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterTabBar extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const _FilterTabBar({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: categories.map((cat) {
          final isSelected = selectedCategory == cat;
          return Padding(
            padding: const EdgeInsets.only(right: 20),
            child: InkWell(
              onTap: () => onSelected(cat),
              hoverColor: Colors.transparent,
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(minHeight: 40),
                alignment: Alignment.bottomCenter,
                padding: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color:
                          isSelected ? colors.primaryText : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  cat,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? colors.primaryText : colors.mutedText,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HairlineSkillMatrix extends StatelessWidget {
  final List<SkillLogos> skills;
  final int columns;

  const _HairlineSkillMatrix({
    required this.skills,
    required this.columns,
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
                  ? _SkillCell(skill: skills[index])
                  : const SizedBox(height: 84),
            ),
          ),
        );
      }
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rowChildren,
          ),
        ),
      );
    }

    return Column(children: rows);
  }
}

class _SkillCell extends StatefulWidget {
  final SkillLogos skill;

  const _SkillCell({required this.skill});

  @override
  State<_SkillCell> createState() => _SkillCellState();
}

class _SkillCellState extends State<_SkillCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        color: _isHovered ? colors.surfaceMuted.withValues(alpha: 0.45) : colors.surface,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MonochromeAssetIcon(
              assetPath: widget.skill.assetPath,
              size: 20,
              showColor: _isHovered,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.skill.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.skill.category,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(
                      context,
                      fontSize: 10.5,
                      color: colors.mutedText,
                      letterSpacing: 0.1,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
