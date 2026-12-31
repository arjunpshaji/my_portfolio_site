import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/models/projects.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// `SELECTED WORK` brutalist cinema slabs separated by 1px hairline grids,
/// featuring toned gallery plates with corner registration ticks, readable
/// Manrope prose, and aligned continuous vertical spine.
class ProjectsSection extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const ProjectsSection({super.key, this.scrollOffset});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final projects = context.select<PortfolioProvider, List<Project>>(
      (p) => p.projects,
    );
    final countLabel = projects.length.toString().padLeft(2, '0');

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppBreakpoints.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Monumental condensed display header with horizontal + scale scrub
              ScrollDepthReveal(
                scrollOffset: scrollOffset,
                xOffset: -48,
                yOffset: 24,
                startScale: 0.92,
                startOpacity: 0.22,
                startFraction: 0.98,
                endFraction: 0.56,
                child: EdgeToEdgeDisplay(
                  text: 'Selected Work',
                  color: colors.bone,
                  maxHeight: isCompact ? 88 : 152,
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              ScrollHairlineRule(
                scrollOffset: scrollOffset,
                color: colors.bone.withValues(alpha: 0.45),
              ),

              // Editorial contact-sheet header rail
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: Border(
                    left: BorderSide(color: colors.border, width: 1),
                    right: BorderSide(color: colors.border, width: 1),
                  ),
                ),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      '[ ARCHIVE  ·  $countLabel SELECTED PROJECTS ]',
                      style: monoStyle(
                        context,
                        fontSize: 10,
                        color: colors.bone,
                        letterSpacing: 0.55,
                      ),
                    ),
                    Text(
                      'PRODUCTION APPS & OPEN SOURCE',
                      style: monoStyle(
                        context,
                        fontSize: 9.5,
                        color: colors.mutedText,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Tightly-butted hairline-framed cinema slabs
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: colors.border, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...projects.asMap().entries.map((entry) {
                      final index = entry.key;
                      final project = entry.value;
                      return ScrollDepthReveal(
                        scrollOffset: scrollOffset,
                        yOffset: 54,
                        startScale: 0.96,
                        startOpacity: 0.28,
                        startFraction: 0.98,
                        endFraction: 0.56,
                        child: _BrutalistProjectSlab(
                          project: project,
                          index: index,
                          total: projects.length,
                          imageOnRight: index.isEven,
                          isCompact: isCompact,
                          scrollOffset: scrollOffset,
                        ),
                      );
                    }),
                    const _ArchiveLinkBar(),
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

class _BrutalistProjectSlab extends StatefulWidget {
  final Project project;
  final int index;
  final int total;
  final bool imageOnRight;
  final bool isCompact;
  final ValueListenable<double>? scrollOffset;

  const _BrutalistProjectSlab({
    required this.project,
    required this.index,
    required this.total,
    required this.imageOnRight,
    required this.isCompact,
    this.scrollOffset,
  });

  @override
  State<_BrutalistProjectSlab> createState() => _BrutalistProjectSlabState();
}

class _BrutalistProjectSlabState extends State<_BrutalistProjectSlab> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    final hoverDur = reducedMotion ? Duration.zero : MotionTokens.invert;
    final indexStr = (widget.index + 1).toString().padLeft(2, '0');
    final totalStr = widget.total.toString().padLeft(2, '0');
    final projectUrl = widget.project.projectUrl;
    final isPubDev = projectUrl?.toLowerCase().contains('pub.dev') ?? false;
    final categoryTag = isPubDev ? 'OPEN SOURCE PACKAGE' : 'PRODUCTION APP';
    final plateTag = isPubDev ? 'PUB.DEV' : 'LIVE BUILD';
    final primaryCta = isPubDev ? 'VIEW ON PUB.DEV' : 'LIVE APP';

    final techTags = widget.project.techStack
            ?.split(',')
            .map((e) => e.trim().toUpperCase())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];

    final cleanDescription = widget.project.description.replaceAll(r"\'", "'");

    final infoPane = Padding(
      padding: EdgeInsets.all(widget.isCompact ? 20 : 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: hoverDur,
                curve: MotionTokens.easeOutQuintic,
                width: _isHovered ? 6 : 0,
                height: 6,
                margin: EdgeInsets.only(right: _isHovered ? 8 : 0),
                color: colors.accent,
              ),
              Flexible(
                child: Text(
                  '$indexStr / $totalStr  ·  $categoryTag',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(
                    context,
                    fontSize: 10,
                    color: _isHovered ? colors.bone : colors.mutedText,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AnimatedSlide(
            offset: _isHovered ? const Offset(0.012, 0) : Offset.zero,
            duration: hoverDur,
            curve: MotionTokens.easeOutQuintic,
            child: Text(
              widget.project.title.toUpperCase(),
              style: displayStyle(
                context,
                fontSize: widget.isCompact ? 42 : 56,
                color: colors.bone,
                height: 0.88,
                letterSpacing: -0.4,
              ),
            ),
          ),
          if (techTags.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: techTags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _isHovered
                              ? colors.borderStrong
                              : colors.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: monoStyle(
                          context,
                          fontSize: 9.5,
                          color: colors.mutedText,
                          letterSpacing: 0.4,
                          height: 1.1,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          const SizedBox(height: 22),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Text(
              cleanDescription,
              style: bodyStyle(
                context,
                fontSize: widget.isCompact ? 13.5 : 14.5,
                color: colors.bodyText,
                height: 1.62,
              ),
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              if (projectUrl != null && projectUrl.isNotEmpty)
                BrutalistButton(
                  label: primaryCta,
                  variant: BrutalistButtonVariant.filledBone,
                  onPressed: () => launchAppUrl(projectUrl),
                ),
              BrutalistButton(
                label: 'SOURCE',
                variant: BrutalistButtonVariant.outlinedDark,
                onPressed: () =>
                    launchAppUrl('https://github.com/arjunpshaji'),
              ),
            ],
          ),
        ],
      ),
    );

    // Toned gallery plate with architectural corner registration ticks and caption bar
    final mediaPane = Container(
      color: colors.mediaMat,
      padding: EdgeInsets.symmetric(
        horizontal: widget.isCompact ? 20 : 32,
        vertical: widget.isCompact ? 24 : 36,
      ),
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.isCompact ? 280 : 420),
        child: HairlineCornerTicks(
          inset: -6,
          tickLength: 10,
          isHighlighted: _isHovered,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: AnimatedContainer(
                  duration: hoverDur,
                  curve: MotionTokens.easeOutQuintic,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(
                      color: _isHovered ? colors.bone : colors.border,
                      width: 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ScrollParallax(
                    scrollOffset: widget.scrollOffset,
                    maxShift: 18.0,
                    baseScale: 1.07,
                    child: AnimatedScale(
                      scale: _isHovered ? 1.045 : 1.0,
                      duration: reducedMotion
                          ? Duration.zero
                          : MotionTokens.cardZoom,
                      curve: MotionTokens.easeOutQuintic,
                      child: _buildPreviewImage(),
                    ),
                  ),
                ),
              ),
              // Subtle contact-sheet figure caption rail
              Container(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'FIG. $indexStr',
                      style: monoStyle(
                        context,
                        fontSize: 9,
                        color: _isHovered ? colors.bone : colors.mutedText,
                        letterSpacing: 0.55,
                      ),
                    ),
                    Text(
                      plateTag,
                      style: monoStyle(
                        context,
                        fontSize: 9,
                        color: _isHovered ? colors.accent : colors.mutedText,
                        letterSpacing: 0.55,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return MouseRegion(
      cursor: projectUrl != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: projectUrl != null ? () => launchAppUrl(projectUrl) : null,
        child: Container(
          decoration: BoxDecoration(
            color: colors.background,
            border: Border(
              bottom: BorderSide(color: colors.border, width: 1),
            ),
          ),
          child: widget.isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: colors.border, width: 1),
                        ),
                      ),
                      child: mediaPane,
                    ),
                    infoPane,
                  ],
                )
              : LayoutBuilder(
                  builder: (context, rowConstraints) {
                    // 50/50 split keeps the alternating rhythm while aligning
                    // the 1px vertical hairline into a continuous spine.
                    final dividerX = rowConstraints.maxWidth * 0.5;

                    return Stack(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: widget.imageOnRight
                              ? [
                                  Expanded(child: infoPane),
                                  Expanded(child: mediaPane),
                                ]
                              : [
                                  Expanded(child: mediaPane),
                                  Expanded(child: infoPane),
                                ],
                        ),
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: dividerX,
                          child: Container(
                            width: 1,
                            color: colors.border,
                          ),
                        ),
                      ],
                    );
                  },
                ),
        ),
      ),
    );
  }

  String? _resolveBannerImage() {
    final rawUrl = widget.project.imageUrl?.trim();
    if (rawUrl != null && rawUrl.isNotEmpty) {
      if (rawUrl.startsWith('http://') ||
          rawUrl.startsWith('https://') ||
          rawUrl.startsWith('assets/')) {
        return rawUrl;
      }
      try {
        return Supabase.instance.client.storage
            .from('project-thumbnails')
            .getPublicUrl(rawUrl);
      } catch (_) {
        return null;
      }
    }

    final projectUrl = widget.project.projectUrl?.toLowerCase() ?? '';
    final lowerTitle = widget.project.title.toLowerCase();
    if (projectUrl.contains('pub.dev') ||
        lowerTitle.contains('simply') ||
        lowerTitle.contains('date')) {
      return 'assets/images/pub_dev_bg.png';
    }
    if (lowerTitle.contains('invoice') || lowerTitle.contains('pdf')) {
      return 'assets/images/invoice_builder_thumbnail.png';
    }
    if (lowerTitle.contains('lazy')) {
      return 'assets/images/lazyy_games_thumbnail.jpg';
    }
    return null;
  }

  Widget _buildPreviewImage() {
    final colors = appColor(context);
    final source = _resolveBannerImage();

    if (source == null) {
      return Container(
        color: colors.surface,
        alignment: Alignment.center,
        child: Icon(Icons.layers_outlined, color: colors.mutedText, size: 36),
      );
    }

    final isNetwork =
        source.startsWith('http://') || source.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        source,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            color: colors.surface,
            alignment: Alignment.center,
            child: SizedBox(
              width: 80,
              child: LinearProgressIndicator(
                minHeight: 1.5,
                backgroundColor: colors.border,
                valueColor: AlwaysStoppedAnimation<Color>(colors.bone),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _localFallbackAsset(),
      );
    }

    final isPubLogo = source.contains('pub_dev');
    final isInvoice = source.contains('invoice_builder');
    // Match plate tones carefully to avoid glaring white sticker borders on Warm Bone
    final matBg = isInvoice
        ? const Color(0xFF0A362F)
        : (isPubLogo ? Colors.white : colors.surface);
    return Container(
      color: matBg,
      padding: isPubLogo
          ? const EdgeInsets.all(24)
          : (isInvoice ? const EdgeInsets.all(10) : EdgeInsets.zero),
      child: Image.asset(
        source,
        fit: (isPubLogo || isInvoice) ? BoxFit.contain : BoxFit.cover,
        errorBuilder: (_, __, ___) => _localFallbackAsset(),
      ),
    );
  }

  Widget _localFallbackAsset() {
    final lowerTitle = widget.project.title.toLowerCase();
    if (lowerTitle.contains('lazy')) {
      return Image.asset(
        'assets/images/lazyy_games_thumbnail.jpg',
        fit: BoxFit.cover,
      );
    }
    if (lowerTitle.contains('invoice') || lowerTitle.contains('pdf')) {
      return Container(
        color: const Color(0xFF0A362F),
        padding: const EdgeInsets.all(10),
        child: Image.asset(
          'assets/images/invoice_builder_thumbnail.png',
          fit: BoxFit.contain,
        ),
      );
    }
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Image.asset(
        'assets/images/pub_dev_bg.png',
        fit: BoxFit.contain,
      ),
    );
  }
}

class _ArchiveLinkBar extends StatefulWidget {
  const _ArchiveLinkBar();

  @override
  State<_ArchiveLinkBar> createState() => _ArchiveLinkBarState();
}

class _ArchiveLinkBarState extends State<_ArchiveLinkBar> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: () => launchAppUrl('https://github.com/arjunpshaji'),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : MotionTokens.invert,
          curve: MotionTokens.easeOutQuintic,
          color: _isHovered ? colors.bone : colors.background,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: AnimatedDefaultTextStyle(
                      duration: MotionTokens.invert,
                      curve: MotionTokens.easeOutQuintic,
                      style: displayStyle(
                        context,
                        fontSize: 32,
                        color: _isHovered ? colors.boneInk : colors.bone,
                        height: 0.95,
                      ),
                      child: const Text(
                        'VIEW GITHUB ARCHIVE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DiagonalArrowSlot(
                    size: 22,
                    color: _isHovered ? colors.boneInk : colors.bone,
                    isHovered: _isHovered,
                  ),
                ],
              ),
              Text(
                'REPOSITORIES & PACKAGES',
                style: monoStyle(
                  context,
                  fontSize: 10,
                  color: _isHovered ? colors.boneInk : colors.mutedText,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
