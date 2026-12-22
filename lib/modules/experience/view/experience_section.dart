import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/models/experience.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/haptic_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// High-contrast surface inversion echoing gojett.framer.website's Journal
/// section: full-row polarity flip on hover, readable Manrope descriptions,
/// vermilion active bar, circular `↗` fill inversion, and staggered reveals.
class ExperienceSection extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const ExperienceSection({super.key, this.scrollOffset});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final experiences = context.select<PortfolioProvider, List<Experience>>(
      (p) => p.experiences,
    );

    return Container(
      width: double.infinity,
      color: colors.bone,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < AppBreakpoints.compact;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              AppBreakpoints.gutter,
              isCompact ? 56 : 76,
              AppBreakpoints.gutter,
              isCompact ? 56 : 84,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header row: opposing horizontal scrub between title and blurb
                isCompact
                    ? ScrollDepthReveal(
                        scrollOffset: scrollOffset,
                        yOffset: 36,
                        startOpacity: 0.25,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EXPERIENCE',
                              style: displayStyle(
                                context,
                                fontSize: 56,
                                color: colors.boneInk,
                                height: 0.88,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Shipping production Flutter applications, IoT hardware bridges, and scalable mobile architectures.',
                              style: bodyStyle(
                                context,
                                fontSize: 13.5,
                                color: colors.boneInk.withValues(alpha: 0.76),
                                height: 1.55,
                              ),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: ScrollDepthReveal(
                              scrollOffset: scrollOffset,
                              xOffset: -44,
                              yOffset: 16,
                              startScale: 0.94,
                              startOpacity: 0.25,
                              startFraction: 0.98,
                              endFraction: 0.56,
                              child: Text(
                                'EXPERIENCE',
                                style: displayStyle(
                                  context,
                                  fontSize: 84,
                                  color: colors.boneInk,
                                  height: 0.85,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 32),
                          ScrollDepthReveal(
                            scrollOffset: scrollOffset,
                            xOffset: 44,
                            yOffset: 16,
                            startScale: 0.96,
                            startOpacity: 0.25,
                            startFraction: 0.98,
                            endFraction: 0.56,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(
                                  'Shipping production Flutter applications, IoT hardware bridges, and scalable mobile architectures.',
                                  textAlign: TextAlign.right,
                                  style: bodyStyle(
                                    context,
                                    fontSize: 14,
                                    color:
                                        colors.boneInk.withValues(alpha: 0.76),
                                    height: 1.55,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                SizedBox(height: isCompact ? 32 : 44),

                // Top scrubbed hairline rule above rows
                ScrollHairlineRule(
                  scrollOffset: scrollOffset,
                  color: colors.boneInk.withValues(alpha: 0.35),
                ),

                // Scrubbed editorial rows with full-row polarity hover
                ...experiences.asMap().entries.map(
                      (entry) => ScrollDepthReveal(
                        scrollOffset: scrollOffset,
                        yOffset: 36 + (entry.key * 8.0),
                        startScale: 0.98,
                        startOpacity: 0.28,
                        startFraction: 0.98,
                        endFraction: 0.60,
                        child: _ExperienceBoneRow(
                          experience: entry.value,
                          initiallyExpanded: entry.key == 0,
                          isCompact: isCompact,
                        ),
                      ),
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ExperienceBoneRow extends StatefulWidget {
  final Experience experience;
  final bool initiallyExpanded;
  final bool isCompact;

  const _ExperienceBoneRow({
    required this.experience,
    required this.initiallyExpanded,
    required this.isCompact,
  });

  @override
  State<_ExperienceBoneRow> createState() => _ExperienceBoneRowState();
}

class _ExperienceBoneRowState extends State<_ExperienceBoneRow> {
  late bool _isExpanded;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final dur = reducedMotion ? Duration.zero : MotionTokens.rowReveal;
    final isPresent = widget.experience.period.toLowerCase().contains('present');

    String role = widget.experience.title;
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

    final headline = company != null && company.isNotEmpty
        ? '$role — $company'
        : role;

    final bulletLines = widget.experience.description
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .map((l) => l.startsWith('•') ? l.substring(1).trim() : l)
        .toList();

    final summaryLine = bulletLines.isNotEmpty ? bulletLines.first : '';

    final fgPrimary = _isHovered ? colors.bone : colors.boneInk;
    final fgMuted = _isHovered
        ? colors.bone.withValues(alpha: 0.72)
        : colors.boneInk.withValues(alpha: 0.68);
    final fgBody = _isHovered
        ? colors.bone.withValues(alpha: 0.88)
        : colors.boneInk.withValues(alpha: 0.82);

    final periodWidget = Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AnimatedDefaultTextStyle(
          duration: dur,
          curve: MotionTokens.easeOutQuintic,
          style: monoStyle(
            context,
            fontSize: 10.5,
            color: fgMuted,
            letterSpacing: 0.35,
          ),
          child: Text(widget.experience.period.toUpperCase()),
        ),
        if (isPresent)
          AnimatedContainer(
            duration: dur,
            curve: MotionTokens.easeOutQuintic,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            color: _isHovered ? colors.accent : colors.boneInk,
            child: Text(
              'CURRENT',
              style: monoStyle(
                context,
                fontSize: 9,
                fontWeight: FontWeight.w500,
                color: colors.bone,
                letterSpacing: 0.5,
                height: 1.2,
              ),
            ),
          ),
      ],
    );

    final mainDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSlide(
          offset: _isHovered ? const Offset(0.008, -0.04) : Offset.zero,
          duration: dur,
          curve: MotionTokens.easeOutQuintic,
          child: AnimatedDefaultTextStyle(
            duration: dur,
            curve: MotionTokens.easeOutQuintic,
            style: displayStyle(
              context,
              fontSize: widget.isCompact ? 30 : 40,
              color: fgPrimary,
              height: 0.94,
              letterSpacing: -0.2,
            ),
            child: Text(headline.toUpperCase()),
          ),
        ),
        const SizedBox(height: 10),
        AnimatedCrossFade(
          duration: reducedMotion
              ? Duration.zero
              : const Duration(milliseconds: 260),
          firstCurve: MotionTokens.easeOutQuintic,
          secondCurve: MotionTokens.easeOutQuintic,
          sizeCurve: MotionTokens.easeOutQuintic,
          crossFadeState: _isExpanded
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          firstChild: AnimatedDefaultTextStyle(
            duration: dur,
            curve: MotionTokens.easeOutQuintic,
            style: bodyStyle(
              context,
              fontSize: widget.isCompact ? 13.5 : 14.5,
              color: fgBody,
              height: 1.55,
            ),
            child: Text(summaryLine),
          ),
          secondChild: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: bulletLines.map((line) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 9, right: 12),
                      child: AnimatedContainer(
                        duration: dur,
                        width: 4,
                        height: 4,
                        color: _isHovered ? colors.accent : fgPrimary,
                      ),
                    ),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: dur,
                        curve: MotionTokens.easeOutQuintic,
                        style: bodyStyle(
                          context,
                          fontSize: widget.isCompact ? 13.5 : 14.5,
                          color: fgBody,
                          height: 1.58,
                        ),
                        child: Text(line),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () {
          fireHaptic(context, (h) => h.select);
          setState(() => _isExpanded = !_isExpanded);
        },
        behavior: HitTestBehavior.opaque,
        child: ClipRect(
          child: Stack(
            children: [
              // Subtle dark polarity backdrop scaling 1.06 -> 1.0 on hover
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _isHovered ? 1.0 : 0.0,
                    duration: dur,
                    curve: MotionTokens.easeOutQuintic,
                    child: AnimatedScale(
                      scale: _isHovered ? 1.0 : 1.06,
                      duration: reducedMotion
                          ? Duration.zero
                          : const Duration(milliseconds: 420),
                      curve: MotionTokens.easeOutQuintic,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              colors.boneInk,
                              Color.lerp(colors.boneInk, colors.surface, 0.14) ??
                                  colors.boneInk,
                              colors.boneInk,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Subtle vermilion accent hairline sliding in on left when hovered/expanded
              Positioned(
                top: 0,
                bottom: 0,
                left: 0,
                child: AnimatedContainer(
                  duration: dur,
                  curve: MotionTokens.easeOutQuintic,
                  width: _isHovered ? 3 : (_isExpanded ? 2 : 0),
                  color: colors.accent,
                ),
              ),
              AnimatedContainer(
                duration: dur,
                curve: MotionTokens.easeOutQuintic,
                padding: EdgeInsets.symmetric(
                  horizontal: _isHovered ? 18 : (_isExpanded ? 12 : 0),
                  vertical: widget.isCompact ? 22 : 28,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color:
                          _isHovered ? colors.borderStrong : colors.borderOnBone,
                      width: 1,
                    ),
                  ),
                ),
                child: widget.isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(child: periodWidget),
                              const SizedBox(width: 12),
                              CircularArrowButton(
                                onBone: true,
                                isExpanded: _isExpanded,
                                isRowHovered: _isHovered,
                                onPressed: () =>
                                    setState(() => _isExpanded = !_isExpanded),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          mainDetails,
                        ],
                      )
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 240,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: periodWidget,
                            ),
                          ),
                          const SizedBox(width: 32),
                          Expanded(child: mainDetails),
                          const SizedBox(width: 28),
                          CircularArrowButton(
                            onBone: true,
                            isExpanded: _isExpanded,
                            isRowHovered: _isHovered,
                            onPressed: () =>
                                setState(() => _isExpanded = !_isExpanded),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
