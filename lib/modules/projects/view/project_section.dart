import 'package:flutter/material.dart';
import 'package:my_portfolio/models/projects.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final projects = context.select<PortfolioProvider, List<Project>>(
      (p) => p.projects,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final verticalPadding = isCompact ? 56.0 : 88.0;

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionRailHeader(index: '04', title: 'Selected Work'),
              SizedBox(height: isCompact ? 32 : 48),
              ...projects.asMap().entries.map((entry) {
                final index = entry.key;
                final project = entry.value;
                final isLast = index == projects.length - 1;
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: isLast ? 0 : (isCompact ? 48 : 80),
                  ),
                  child: _EditorialProjectShowcase(
                    project: project,
                    imageOnLeft: index.isEven,
                    isCompact: isCompact,
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}

class _EditorialProjectShowcase extends StatefulWidget {
  final Project project;
  final bool imageOnLeft;
  final bool isCompact;

  const _EditorialProjectShowcase({
    required this.project,
    required this.imageOnLeft,
    required this.isCompact,
  });

  @override
  State<_EditorialProjectShowcase> createState() =>
      _EditorialProjectShowcaseState();
}

class _EditorialProjectShowcaseState extends State<_EditorialProjectShowcase> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final techTags = widget.project.techStack
            ?.split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList() ??
        [];

    final projectUrl = widget.project.projectUrl;
    final isPubDev = projectUrl?.toLowerCase().contains('pub.dev') ?? false;
    final primaryCtaLabel = isPubDev ? 'View on pub.dev' : 'Live App';

    final previewFrame = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: projectUrl != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      child: GestureDetector(
        onTap: projectUrl != null ? () => launchAppUrl(projectUrl) : null,
        child: Container(
          padding: EdgeInsets.all(widget.isCompact ? 16 : 28),
          decoration: BoxDecoration(
            color: colors.surfaceMuted,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isHovered ? colors.primaryText.withValues(alpha: 0.25) : colors.border,
              width: 1,
            ),
          ),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: AnimatedScale(
                scale: _isHovered ? 1.02 : 1.0,
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    border: Border.all(color: colors.border, width: 1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildPreviewImage(),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (techTags.isNotEmpty) ...[
          Text(
            techTags.map((t) => t.toUpperCase()).join('  ·  '),
            style: monoStyle(
              context,
              fontSize: 11,
              color: colors.mutedText,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Text(
          widget.project.title,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: widget.isCompact ? 24 : 28,
            fontWeight: FontWeight.w700,
            color: colors.primaryText,
            letterSpacing: -0.6,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            widget.project.description,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 15,
              color: colors.secondaryText,
              height: 1.62,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 18,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (projectUrl != null && projectUrl.isNotEmpty)
              EditorialButton(
                label: primaryCtaLabel,
                trailingIcon: Icons.north_east_rounded,
                variant: EditorialButtonVariant.primary,
                minHeight: 40,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                onPressed: () => launchAppUrl(projectUrl),
              ),
            EditorialTextLink(
              label: 'Source',
              onPressed: () => launchAppUrl('https://github.com/arjunpshaji'),
            ),
          ],
        ),
      ],
    );

    if (widget.isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          previewFrame,
          const SizedBox(height: 24),
          details,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: widget.imageOnLeft
          ? [
              Expanded(flex: 7, child: previewFrame),
              const SizedBox(width: 56),
              Expanded(flex: 5, child: details),
            ]
          : [
              Expanded(flex: 5, child: details),
              const SizedBox(width: 56),
              Expanded(flex: 7, child: previewFrame),
            ],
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
    return null;
  }

  Widget _buildPreviewImage() {
    final colors = appColor(context);
    final source = _resolveBannerImage();

    if (source == null) {
      return Center(
        child: Icon(
          Icons.layers_outlined,
          color: colors.mutedText,
          size: 36,
        ),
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
            color: colors.surfaceMuted,
            alignment: Alignment.center,
            child: SizedBox(
              width: 80,
              child: LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: colors.border,
                valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _localFallbackAsset(),
      );
    }

    // Use contain for crisp logo cards (pub.dev) and cover for app screenshots
    final fit = source.contains('pub_dev') ? BoxFit.contain : BoxFit.cover;
    return Container(
      color: colors.surface,
      padding: source.contains('pub_dev')
          ? const EdgeInsets.all(24)
          : EdgeInsets.zero,
      child: Image.asset(
        source,
        fit: fit,
        errorBuilder: (_, __, ___) => _localFallbackAsset(),
      ),
    );
  }

  Widget _localFallbackAsset() {
    final colors = appColor(context);
    final lowerTitle = widget.project.title.toLowerCase();
    if (lowerTitle.contains('invoice') || lowerTitle.contains('pdf')) {
      return Image.asset(
        'assets/images/invoice_builder_thumbnail.png',
        fit: BoxFit.cover,
      );
    }
    if (lowerTitle.contains('date') || lowerTitle.contains('simply')) {
      return Container(
        color: colors.surface,
        padding: const EdgeInsets.all(24),
        child: Image.asset(
          'assets/images/pub_dev_bg.png',
          fit: BoxFit.contain,
        ),
      );
    }
    return Center(
      child: Icon(
        Icons.broken_image_outlined,
        color: colors.mutedText,
        size: 32,
      ),
    );
  }
}
