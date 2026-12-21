import 'package:flutter/material.dart';
import 'package:my_portfolio/models/experience.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final experiences = context.select<PortfolioProvider, List<Experience>>(
      (p) => p.experiences,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final verticalPadding = isCompact ? 56.0 : 88.0;

        if (isCompact) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionRailHeader(index: '02', title: 'Experience'),
                const SizedBox(height: 28),
                ...experiences.asMap().entries.map(
                      (entry) => _ExperienceLedgerRow(
                        experience: entry.value,
                        showTopBorder: entry.key > 0,
                        isCompact: true,
                      ),
                    ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                flex: 4,
                child: SectionRailHeader(index: '02', title: 'Experience'),
              ),
              const SizedBox(width: 48),
              Expanded(
                flex: 8,
                child: Column(
                  children: experiences.asMap().entries.map(
                        (entry) => _ExperienceLedgerRow(
                          experience: entry.value,
                          showTopBorder: entry.key > 0,
                          isCompact: false,
                        ),
                      ).toList(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ExperienceLedgerRow extends StatelessWidget {
  final Experience experience;
  final bool showTopBorder;
  final bool isCompact;

  const _ExperienceLedgerRow({
    required this.experience,
    required this.showTopBorder,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final isPresent = experience.period.toLowerCase().contains('present');

    String role = experience.title;
    String? company;
    if (role.contains(' - ')) {
      final parts = role.split(' - ');
      role = parts[0].trim();
      company = parts.sublist(1).join(' - ').trim();
    } else if (role.contains('@')) {
      final parts = role.split('@');
      role = parts[0].trim();
      company = parts.sublist(1).join('@').trim();
    }

    final bulletLines = experience.description
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map((l) => l.startsWith('•') ? l.substring(1).trim() : l)
        .toList();

    final dateBlock = isCompact
        ? Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                experience.period,
                style: monoStyle(
                  context,
                  fontSize: 12,
                  color: colors.mutedText,
                ),
              ),
              if (isPresent) const CurrentTag(),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                experience.period,
                style: monoStyle(
                  context,
                  fontSize: 12,
                  color: colors.mutedText,
                ),
              ),
              if (isPresent) ...[
                const SizedBox(height: 8),
                const CurrentTag(),
              ],
            ],
          );

    final contentBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 16,
              height: 1.35,
              color: colors.primaryText,
            ),
            children: [
              TextSpan(
                text: role,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              if (company != null && company.isNotEmpty) ...[
                TextSpan(
                  text: '  ·  ',
                  style: TextStyle(
                    color: colors.mutedText,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                TextSpan(
                  text: company,
                  style: TextStyle(
                    color: colors.mutedText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...bulletLines.map(
          (line) => Padding(
            padding: const EdgeInsets.only(bottom: 7),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 9, right: 10),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: colors.mutedText,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    line,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14,
                      color: colors.secondaryText,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: showTopBorder ? 28 : 0,
        bottom: 28,
      ),
      decoration: showTopBorder
          ? BoxDecoration(
              border: Border(
                top: BorderSide(color: colors.border, width: 1),
              ),
            )
          : null,
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                dateBlock,
                const SizedBox(height: 10),
                contentBlock,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 196,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: dateBlock,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(child: contentBlock),
              ],
            ),
    );
  }
}
