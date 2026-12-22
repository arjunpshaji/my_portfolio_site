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
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey<SmoothWheelScrollState> _smoothScrollKey =
      GlobalKey<SmoothWheelScrollState>();
  final ValueNotifier<double> _scrollOffset = ValueNotifier<double>(0.0);
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);

  final GlobalKey _heroKey = GlobalKey();
  final GlobalKey _aboutKey = GlobalKey();
  final GlobalKey _projectsKey = GlobalKey();
  final GlobalKey _skillsKey = GlobalKey();
  final GlobalKey _experienceKey = GlobalKey();
  final GlobalKey _contactKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final offset = _scrollController.offset;
      final maxExtent = _scrollController.position.maxScrollExtent;
      if ((_scrollOffset.value - offset).abs() >= 0.1) {
        _scrollOffset.value = offset;
      }
      final nextProgress =
          maxExtent > 0 ? (offset / maxExtent).clamp(0.0, 1.0) : 0.0;
      if ((_scrollProgress.value - nextProgress).abs() >= 0.0005) {
        _scrollProgress.value = nextProgress;
      }
    }
  }

  void _scrollToSection(int index) {
    // Cancel active wheel momentum so anchor glides never fight the ticker
    _smoothScrollKey.currentState?.stop();
    final glideDuration = resolveMotion(context, MotionTokens.navGlide);

    final targetKey = switch (index) {
      0 => _heroKey,
      1 => _aboutKey,
      2 => _projectsKey,
      3 => _skillsKey,
      4 => _experienceKey,
      5 => _contactKey,
      _ => _heroKey,
    };

    if (index == 0 && _scrollController.hasClients) {
      if (glideDuration == Duration.zero) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.animateTo(
          0,
          duration: glideDuration,
          curve: MotionTokens.easeOutExpo,
        );
      }
      return;
    }

    final targetContext = targetKey.currentContext;
    if (targetContext != null && _scrollController.hasClients) {
      final renderObject = targetContext.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        final navHeight = 64.0 + MediaQuery.paddingOf(context).top;
        final desiredOffset = (_scrollController.offset +
                renderObject.localToGlobal(Offset.zero).dy -
                navHeight)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
        if (glideDuration == Duration.zero) {
          _scrollController.jumpTo(desiredOffset);
        } else {
          _scrollController.animateTo(
            desiredOffset,
            duration: glideDuration,
            curve: MotionTokens.easeOutExpo,
          );
        }
        return;
      }
      Scrollable.ensureVisible(
        targetContext,
        duration: glideDuration,
        curve: MotionTokens.easeOutExpo,
        alignment: 0.08,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _scrollOffset.dispose();
    _scrollProgress.dispose();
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
            width: 180,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'ARJUN P SHAJI',
                  style: displayStyle(context, fontSize: 28, letterSpacing: 0.2),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  minHeight: 1.5,
                  backgroundColor: colors.border,
                  valueColor: AlwaysStoppedAnimation<Color>(colors.bone),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Smooth weighted Lenis-feel scrollable page beneath fixed navbar.
          // SmoothWheelScroll sits *inside* SingleChildScrollView so it wins
          // pointerSignalResolver ahead of ScrollableState for true slow glide.
          SingleChildScrollView(
            controller: _scrollController,
            physics: const ClampingScrollPhysics(),
            child: SmoothWheelScroll(
              key: _smoothScrollKey,
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Offset below fixed 64px frosted navbar
                  SizedBox(height: 64 + MediaQuery.paddingOf(context).top),

                  // Hero with sticky BlendMode.difference masthead
                  KeyedSubtree(
                    key: _heroKey,
                    child: HeroSection(scrollOffset: _scrollOffset),
                  ),

                  // [ INTRO ] 3-column asymmetric bio
                  KeyedSubtree(
                    key: _aboutKey,
                    child: BioWidget(scrollOffset: _scrollOffset),
                  ),

                  // SELECTED WORK brutalist cinema slabs
                  KeyedSubtree(
                    key: _projectsKey,
                    child: ProjectsSection(scrollOffset: _scrollOffset),
                  ),

                  // Continuous Ticker Marquee + Toolkit hairline matrix
                  KeyedSubtree(
                    key: _skillsKey,
                    child: SkillsSection(scrollOffset: _scrollOffset),
                  ),

                  // Full-width Warm Bone polarity-flip Experience section
                  KeyedSubtree(
                    key: _experienceKey,
                    child: ExperienceSection(scrollOffset: _scrollOffset),
                  ),

                  // Signature sweeping Framer-style slope cut from Experience back into canvas
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact =
                          constraints.maxWidth < AppBreakpoints.compact;
                      return DiagonalPolarityCut(
                        topColor: colors.bone,
                        bottomColor: colors.background,
                        accentEdgeColor: colors.accent,
                        height: isCompact ? 104 : 168,
                        scrollOffset: _scrollOffset,
                      );
                    },
                  ),

                  // Monumental centered LET'S TALK CTA
                  KeyedSubtree(
                    key: _contactKey,
                    child: ContactSection(scrollOffset: _scrollOffset),
                  ),

                  // 64px architectural hairline footer
                  FooterSection(
                    onBackToTop: () => _scrollToSection(0),
                  ),
                ],
              ),
            ),
          ),

          // Fixed 64px frosted-glass architectural navbar + progress rail
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavbarWidget(
              onSectionSelected: _scrollToSection,
              scrollProgress: _scrollProgress,
            ),
          ),
        ],
      ),
    );
  }
}
