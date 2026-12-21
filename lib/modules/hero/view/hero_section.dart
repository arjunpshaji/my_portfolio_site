import 'package:flutter/material.dart';
import 'package:my_portfolio/modules/contact/view/contacts_section.dart';
import 'package:my_portfolio/modules/hero/widgets/name_widget.dart';
import 'package:my_portfolio/modules/hero/widgets/profile_image_widget.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback? onViewProjects;
  final VoidCallback? onContact;

  const HeroSection({
    super.key,
    this.onViewProjects,
    this.onContact,
  });

  @override
  Widget build(BuildContext context) {
    final tagline = context.select<PortfolioProvider, String>(
      (p) => p.profile?.tagline ?? 'Senior Flutter & Mobile Developer',
    );
    final cvUrl = context.select<PortfolioProvider, String?>(
      (p) => p.profile?.cvUrl,
    );
    final location = context.select<PortfolioProvider, String>(
      (p) => p.profile?.location ?? 'Kerala, India',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final verticalPadding = isCompact ? 48.0 : 88.0;

        if (isCompact) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameWidget(location: location, isCompact: true),
                const SizedBox(height: 16),
                _HeroIntro(tagline: tagline, isCompact: true),
                const SizedBox(height: 28),
                _HeroActions(
                  cvUrl: cvUrl,
                  onViewProjects: onViewProjects,
                  isCompact: true,
                ),
                const SizedBox(height: 24),
                const SocialLinksBar(centered: false),
                const SizedBox(height: 40),
                const ProfileImageWidget(isCompact: true),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(vertical: verticalPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NameWidget(location: location, isCompact: false),
                    const SizedBox(height: 18),
                    _HeroIntro(tagline: tagline, isCompact: false),
                    const SizedBox(height: 32),
                    _HeroActions(
                      cvUrl: cvUrl,
                      onViewProjects: onViewProjects,
                      isCompact: false,
                    ),
                    const SizedBox(height: 28),
                    const SocialLinksBar(centered: false),
                  ],
                ),
              ),
              const SizedBox(width: 64),
              const Expanded(
                flex: 5,
                child: ProfileImageWidget(isCompact: false),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _HeroIntro extends StatelessWidget {
  final String tagline;
  final bool isCompact;

  const _HeroIntro({required this.tagline, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final roleLine = tagline.endsWith('.') ? tagline : '$tagline.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          roleLine,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: isCompact ? 19 : 23,
            fontWeight: FontWeight.w600,
            color: colors.accent,
            letterSpacing: -0.4,
            height: 1.3,
          ),
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Text(
            'I build cross-platform mobile and web applications with Flutter and Dart, focused on clean architecture, predictable state management, and dependable performance.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: isCompact ? 15.5 : 17,
              fontWeight: FontWeight.w400,
              color: colors.secondaryText,
              height: 1.62,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroActions extends StatelessWidget {
  final String? cvUrl;
  final VoidCallback? onViewProjects;
  final bool isCompact;

  const _HeroActions({
    required this.cvUrl,
    required this.onViewProjects,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 20,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (onViewProjects != null)
          EditorialButton(
            label: 'View Selected Work',
            variant: EditorialButtonVariant.primary,
            padding: EdgeInsets.symmetric(
              horizontal: isCompact ? 22 : 24,
              vertical: 14,
            ),
            onPressed: onViewProjects!,
          ),
        if (cvUrl != null && cvUrl!.isNotEmpty)
          EditorialTextLink(
            label: 'Download CV',
            onPressed: () => launchAppUrl(cvUrl!),
          ),
      ],
    );
  }
}
