import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/models/metric.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/isometric_hairline.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// `[ INTRO ]` editorial spread pairing readable Manrope prose, the bespoke
/// interactive isometric architecture line figure, a 3-column discipline ledger,
/// and the real metrics strip from Supabase/repository.
class BioWidget extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const BioWidget({super.key, this.scrollOffset});

  static const _disciplines = [
    (
      index: '01',
      name: 'CROSS-PLATFORM',
      detail: 'FLUTTER / DART',
      note: 'Production Android, iOS, and Web from a single codebase.',
    ),
    (
      index: '02',
      name: 'ARCHITECTURE',
      detail: 'RIVERPOD / BLOC',
      note: 'Clean Architecture, testable domain boundaries, reactive state.',
    ),
    (
      index: '03',
      name: 'IOT & REALTIME',
      detail: 'BLE / GRAPHQL',
      note: 'Hardware communication, WebSockets, and CI/CD store delivery.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final about = context.select<PortfolioProvider, String>(
      (p) =>
          p.profile?.about ??
          'Software developer with experience shipping cross-platform mobile and web applications for enterprise clients and startups. Comfortable owning the full lifecycle from architecture and reactive state management through API and IoT integrations and store releases.',
    );
    final cvUrl = context.select<PortfolioProvider, String?>(
      (p) => p.profile?.cvUrl,
    );
    final metrics = context.select<PortfolioProvider, List<Metric>>(
      (p) => p.metrics,
    );

    const sideBio =
        'Specializing in Clean Architecture, Riverpod and BLoC state management, GraphQL and REST APIs, Bluetooth Low Energy hardware integrations, and end-to-end Google Play and App Store releases.';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final isMedium = constraints.maxWidth < AppBreakpoints.expanded;

        final proseColumn = ScrollDepthReveal(
          scrollOffset: scrollOffset,
          yOffset: 42,
          startScale: 0.98,
          startOpacity: 0.25,
          startFraction: 0.98,
          endFraction: 0.54,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BracketLabel(label: 'Intro'),
              const SizedBox(height: AppSpacing.lg),
              Text(
                about,
                style: bodyStyle(
                  context,
                  fontSize: isCompact ? 15 : 18,
                  fontWeight: FontWeight.w500,
                  color: colors.bone,
                  height: 1.5,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Text(
                  sideBio,
                  style: bodyStyle(
                    context,
                    fontSize: isCompact ? 13.5 : 14.5,
                    color: colors.mutedText,
                    height: 1.65,
                  ),
                ),
              ),
              if (cvUrl != null && cvUrl.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xl),
                BrutalistButton(
                  label: 'Download CV',
                  variant: BrutalistButtonVariant.filledBone,
                  onPressed: () => launchAppUrl(cvUrl),
                ),
              ],
            ],
          ),
        );

        final hairlineColumn = ScrollDepthReveal(
          scrollOffset: scrollOffset,
          yOffset: 76,
          startScale: 0.93,
          startOpacity: 0.25,
          startFraction: 0.98,
          endFraction: 0.46,
          child: IsometricHairlineStack(
            height: isCompact ? 260 : 300,
          ),
        );

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.gutter,
            vertical: isCompact
                ? AppSpacing.sectionCompact
                : AppSpacing.sectionDesktop,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Upper spread: editorial narrative + interactive isometric figure
              if (isCompact) ...[
                proseColumn,
                const SizedBox(height: AppSpacing.xl),
                hairlineColumn,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 12, child: proseColumn),
                    SizedBox(width: isMedium ? 28 : 48),
                    Expanded(flex: 9, child: hairlineColumn),
                  ],
                ),

              SizedBox(height: isCompact ? 32 : 48),

              // Full-width 3-column architectural discipline ledger
              ScrollHairlineRule(
                scrollOffset: scrollOffset,
                color: colors.bone.withValues(alpha: 0.45),
              ),
              ScrollDepthReveal(
                scrollOffset: scrollOffset,
                yOffset: 48,
                startScale: 0.97,
                startOpacity: 0.2,
                startFraction: 0.98,
                endFraction: 0.56,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: colors.border, width: 1),
                      right: BorderSide(color: colors.border, width: 1),
                      bottom: BorderSide(color: colors.border, width: 1),
                    ),
                  ),
                  child: isCompact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: _disciplines.asMap().entries.map((entry) {
                            final isLast =
                                entry.key == _disciplines.length - 1;
                            return _DisciplineCell(
                              index: entry.value.index,
                              name: entry.value.name,
                              detail: entry.value.detail,
                              note: entry.value.note,
                              bottomBorder: !isLast,
                              rightBorder: false,
                            );
                          }).toList(),
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _disciplines.asMap().entries.map((entry) {
                            final isLast =
                                entry.key == _disciplines.length - 1;
                            return Expanded(
                              child: _DisciplineCell(
                                index: entry.value.index,
                                name: entry.value.name,
                                detail: entry.value.detail,
                                note: entry.value.note,
                                bottomBorder: false,
                                rightBorder: !isLast,
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ),

              // Real Supabase / repository metrics ledger
              if (metrics.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                ScrollDepthReveal(
                  scrollOffset: scrollOffset,
                  yOffset: 52,
                  startScale: 0.96,
                  startOpacity: 0.22,
                  startFraction: 0.98,
                  endFraction: 0.58,
                  child: _MetricsLedger(
                    metrics: metrics,
                    isCompact: isCompact,
                    scrollOffset: scrollOffset,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DisciplineCell extends StatefulWidget {
  final String index;
  final String name;
  final String detail;
  final String note;
  final bool bottomBorder;
  final bool rightBorder;

  const _DisciplineCell({
    required this.index,
    required this.name,
    required this.detail,
    required this.note,
    required this.bottomBorder,
    required this.rightBorder,
  });

  @override
  State<_DisciplineCell> createState() => _DisciplineCellState();
}

class _DisciplineCellState extends State<_DisciplineCell> {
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
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _isHovered ? colors.surface : Colors.transparent,
          border: Border(
            right: widget.rightBorder
                ? BorderSide(color: colors.border, width: 1)
                : BorderSide.none,
            bottom: widget.bottomBorder
                ? BorderSide(color: colors.border, width: 1)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: dur,
                      width: _isHovered ? 5 : 0,
                      height: 5,
                      margin: EdgeInsets.only(right: _isHovered ? 6 : 0),
                      color: colors.accent,
                    ),
                    Text(
                      widget.index,
                      style: monoStyle(
                        context,
                        fontSize: 10,
                        color: _isHovered ? colors.bone : colors.mutedText,
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Text(
                    widget.detail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(
                      context,
                      fontSize: 9.5,
                      color: colors.mutedText,
                      letterSpacing: 0.45,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              widget.name,
              style: displayStyle(
                context,
                fontSize: 28,
                color: colors.bone,
                height: 0.94,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.note,
              style: bodyStyle(
                context,
                fontSize: 13,
                color: colors.mutedText,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricsLedger extends StatelessWidget {
  final List<Metric> metrics;
  final bool isCompact;
  final ValueListenable<double>? scrollOffset;

  const _MetricsLedger({
    required this.metrics,
    required this.isCompact,
    this.scrollOffset,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    if (isCompact) {
      final rows = <Widget>[];
      for (var i = 0; i < metrics.length; i += 2) {
        final hasRight = i + 1 < metrics.length;
        final isLastRow = i + 2 >= metrics.length;
        rows.add(
          Row(
            children: [
              Expanded(
                child: _MetricCell(
                  metric: metrics[i],
                  rightBorder: true,
                  bottomBorder: !isLastRow,
                  isCompact: true,
                  scrollOffset: scrollOffset,
                ),
              ),
              Expanded(
                child: hasRight
                    ? _MetricCell(
                        metric: metrics[i + 1],
                        rightBorder: false,
                        bottomBorder: !isLastRow,
                        isCompact: true,
                        scrollOffset: scrollOffset,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: colors.border, width: 1),
        ),
        child: Column(children: rows),
      );
    }

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colors.border, width: 1),
      ),
      child: Row(
        children: metrics.asMap().entries.map((entry) {
          final isLast = entry.key == metrics.length - 1;
          return Expanded(
            child: _MetricCell(
              metric: entry.value,
              rightBorder: !isLast,
              bottomBorder: false,
              isCompact: false,
              scrollOffset: scrollOffset,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _MetricCell extends StatefulWidget {
  final Metric metric;
  final bool rightBorder;
  final bool bottomBorder;
  final bool isCompact;
  final ValueListenable<double>? scrollOffset;

  const _MetricCell({
    required this.metric,
    required this.rightBorder,
    required this.bottomBorder,
    required this.isCompact,
    this.scrollOffset,
  });

  @override
  State<_MetricCell> createState() => _MetricCellState();
}

class _MetricCellState extends State<_MetricCell> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion ? Duration.zero : MotionTokens.invert;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: dur,
        curve: MotionTokens.easeOutQuintic,
        padding: EdgeInsets.symmetric(
          horizontal: widget.isCompact ? 16 : 22,
          vertical: widget.isCompact ? 18 : 24,
        ),
        decoration: BoxDecoration(
          color: _isHovered ? colors.bone : colors.surface,
          border: Border(
            right: widget.rightBorder
                ? BorderSide(color: colors.border, width: 1)
                : BorderSide.none,
            bottom: widget.bottomBorder
                ? BorderSide(color: colors.border, width: 1)
                : BorderSide.none,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedDefaultTextStyle(
              duration: dur,
              curve: MotionTokens.easeOutQuintic,
              style: displayStyle(
                context,
                fontSize: widget.isCompact ? 42 : 58,
                color: _isHovered ? colors.boneInk : colors.bone,
                height: 0.9,
              ),
              child: ScrollCounterText(
                value: widget.metric.value,
                scrollOffset: widget.scrollOffset,
                style: displayStyle(
                  context,
                  fontSize: widget.isCompact ? 42 : 58,
                  color: _isHovered ? colors.boneInk : colors.bone,
                  height: 0.9,
                ),
              ),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: dur,
              curve: MotionTokens.easeOutQuintic,
              style: monoStyle(
                context,
                fontSize: 9.5,
                color: _isHovered
                    ? colors.boneInk.withValues(alpha: 0.78)
                    : colors.mutedText,
                letterSpacing: 0.45,
              ),
              child: Text(
                widget.metric.label.toUpperCase(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
