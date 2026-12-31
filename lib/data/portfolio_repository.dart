import 'package:my_portfolio/models/projects.dart';
import 'package:my_portfolio/models/social_links.dart';
import 'package:my_portfolio/models/experience.dart';
import 'package:my_portfolio/models/metric.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

class PortfolioRepository {
  SupabaseClient? get _client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  Future<Profile> getProfile() async {
    try {
      final client = _client;
      if (client != null) {
        final data = await client.from('profile').select().single();
        return Profile.fromMap(data);
      }
    } catch (_) {}
    return Profile(
      fullName: 'Arjun P Shaji',
      tagline: 'Senior Flutter & Mobile Developer',
      about:
          'Software developer with experience shipping cross-platform mobile and web applications for enterprise clients and startups. Comfortable owning the full lifecycle from architecture and reactive state management through API and IoT integrations and store releases.',
      email: 'imarjunpshaji@gmail.com',
      location: 'Kerala, India',
      profileImage: 'assets/images/mydp.png',
      cvUrl:
          'https://drive.google.com/uc?export=download&id=1DqUoGPaGqfPc3JDIQuF3uisKeUzSnAEB',
    );
  }

  Future<List<SocialLink>> getSocialLinks() async {
    try {
      final client = _client;
      if (client != null) {
        final data = await client
            .from('social_links')
            .select()
            .order('sort', ascending: true);

        final list = data as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => SocialLink.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return [
      SocialLink(
        label: 'LinkedIn',
        url: 'https://www.linkedin.com/in/arjun-p-shaji-336712213/',
        sort: 1,
      ),
      SocialLink(
        label: 'GitHub',
        url: 'https://github.com/arjunpshaji',
        sort: 2,
      ),
      SocialLink(
        label: 'Gmail',
        url: 'mailto:imarjunpshaji@gmail.com',
        sort: 3,
      ),
      SocialLink(
        label: 'Instagram',
        url: 'https://www.instagram.com/arjun_p_shaji',
        sort: 4,
      ),
    ];
  }

  Future<List<Project>> getProjects() async {
    try {
      final client = _client;
      if (client != null) {
        final data = await client
            .from('projects')
            .select()
            .order('sort', ascending: true);

        final list = data as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => Project.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return [
      Project(
        title: 'PDF Invoice Generator',
        description:
            'A modern web application built with Flutter for seamless invoice generation and PDF export. Leverages Riverpod for state management along with the PDF and printing packages for responsive document creation.',
        projectUrl: 'https://arjunpshaji.github.io/invoice_builder_pdf/',
        techStack: 'Flutter, Riverpod, PDF, Dart',
        sort: 1,
        imageUrl: 'assets/images/invoice_builder_thumbnail.png',
      ),
      Project(
        title: 'SimplyDate',
        description:
            'A published Flutter package designed to simplify date formatting in mobile & web apps. Provides human-readable formats, custom styles, ordinal suffixes, and relative time calculations.',
        projectUrl: 'https://pub.dev/packages/simply_date',
        techStack: 'Dart, Flutter, Pub.dev, Open Source',
        sort: 2,
        imageUrl: 'assets/images/pub_dev_bg.png',
      ),
      Project(
        title: 'Lazy Games',
        description:
            'A collection of 9 classic mind and board games — including Sudoku, Tic Tac Toe, Memory Match, Connect Four, and Checkers — with pass-and-play, local Wi-Fi, and online multiplayer support.',
        projectUrl: 'https://lazyygames.netlify.app/',
        techStack: 'Flutter, Dart, Supabase, Netlify',
        sort: 3,
        imageUrl: 'assets/images/lazyy_games_thumbnail.jpg',
      ),
    ];
  }

  Future<List<Experience>> getExperiences() async {
    try {
      final client = _client;
      if (client != null) {
        final data = await client
            .from('experiences')
            .select()
            .order('sort', ascending: true);

        final list = data as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => Experience.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return [
      Experience(
        title: 'Software Developer - Techwarelab',
        period: 'Jul 2023 - Present',
        description:
            '• Engineered and shipped scalable cross-platform mobile apps for enterprise clients using Flutter and Dart.\n• Implemented Clean Architecture patterns and reactive state management utilizing Riverpod and BLoC.\n• Integrated GraphQL and RESTful microservices, WebSocket channels, and Bluetooth IoT device communication.\n• Managed complete release cycles and CI/CD automated deployments to Google Play Store and Apple App Store.',
        sort: 1,
      ),
      Experience(
        title: 'Freelance Mobile Developer',
        period: 'Jan 2023 - Jun 2023',
        description:
            '• Partnered with startups and entrepreneurs to build custom Flutter applications and open-source packages.\n• Implemented payment gateway integrations (Stripe, Razorpay), Firebase authentication, and Cloud Firestore.\n• Optimized rendering performance and frame rates across diverse Android and iOS screen form factors.',
        sort: 2,
      ),
      Experience(
        title: 'Flutter Developer Intern - Techfriar',
        period: 'Jul 2022 - Dec 2022',
        description:
            '• Contributed to core mobile feature modules using Flutter and Dart in an agile sprint environment.\n• Collaborated on responsive UI component libraries, unit testing, and Git version control workflows.',
        sort: 3,
      ),
    ];
  }

  Future<List<Metric>> getMetrics() async {
    try {
      final client = _client;
      if (client != null) {
        final data = await client
            .from('metrics')
            .select()
            .order('sort', ascending: true);

        final list = data as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => Metric.fromMap(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {}
    return [
      Metric(value: "3+", label: "Years Experience", sort: 1),
      Metric(value: "10+", label: "Projects & Packages", sort: 2),
      Metric(value: "100%", label: "Clean Architecture", sort: 3),
      Metric(value: "2", label: "Stores (Play & App Store)", sort: 4),
    ];
  }
}
