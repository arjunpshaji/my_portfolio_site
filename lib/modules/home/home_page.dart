import 'package:flutter/material.dart';
import 'package:my_portfolio/modules/bio/bio_widget.dart';
import 'package:my_portfolio/modules/contact/view/contacts_section.dart';
import 'package:my_portfolio/modules/experience/view/experience_section.dart';
import 'package:my_portfolio/modules/footer/view/footer_section.dart';
import 'package:my_portfolio/modules/hero/view/hero_section.dart';
import 'package:my_portfolio/modules/home/widgets/navbar_widget.dart';
import 'package:my_portfolio/modules/projects/view/project_section.dart';
import 'package:my_portfolio/modules/skills/view/skills_section.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  void _scrollToSection(int index) {
    final targetKey = switch (index) {
      0 => _heroKey,
      1 => _aboutKey,
      2 => _experienceKey,
      3 => _skillsKey,
      4 => _projectsKey,
      5 => _contactKey,
      _ => _heroKey,
    };

    if (index == 0 && _scrollController.hasClients) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
      );
      return;
    }

    final targetContext = targetKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 560),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final isLoading = context.select<PortfolioProvider, bool>(
      (p) => p.isLoading,
    );

    if (isLoading) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: SizedBox(
            width: 160,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const MonogramMark(size: 36),
                const SizedBox(height: 20),
                LinearProgressIndicator(
                  minHeight: 2,
                  backgroundColor: colors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: Column(
        children: [
          NavbarWidget(onSectionSelected: _scrollToSection),
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact =
                      constraints.maxWidth < AppBreakpoints.compact;
                  final horizontalPadding = isCompact ? 24.0 : 48.0;

                  return Column(
                    children: [
                      _SectionShell(
                        key: _heroKey,
                        horizontalPadding: horizontalPadding,
                        child: HeroSection(
                          onViewProjects: () => _scrollToSection(4),
                          onContact: () => _scrollToSection(5),
                        ),
                      ),
                      _SectionShell(
                        key: _aboutKey,
                        horizontalPadding: horizontalPadding,
                        showTopRule: true,
                        child: const BioWidget(),
                      ),
                      _SectionShell(
                        key: _experienceKey,
                        horizontalPadding: horizontalPadding,
                        showTopRule: true,
                        child: const ExperienceSection(),
                      ),
                      _SectionShell(
                        key: _skillsKey,
                        horizontalPadding: horizontalPadding,
                        showTopRule: true,
                        child: const SkillsSection(),
                      ),
                      _SectionShell(
                        key: _projectsKey,
                        horizontalPadding: horizontalPadding,
                        showTopRule: true,
                        child: const ProjectsSection(),
                      ),
                      _SectionShell(
                        key: _contactKey,
                        horizontalPadding: horizontalPadding,
                        showTopRule: true,
                        child: const ContactSection(),
                      ),
                      FooterSection(
                        onBackToTop: () => _scrollToSection(0),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  final Widget child;
  final double horizontalPadding;
  final bool showTopRule;

  const _SectionShell({
    super.key,
    required this.child,
    required this.horizontalPadding,
    this.showTopRule = false,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.contentMaxWidth,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showTopRule) const SectionHairlineRule(),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
