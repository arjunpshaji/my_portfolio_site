import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class BioWidget extends StatelessWidget {
  const BioWidget({super.key});

  static const _focusAreas = [
    (
      title: 'Cross-Platform Engineering',
      description:
          'Native iOS, Android, and Web applications shipped from a unified Flutter codebase.',
    ),
    (
      title: 'Architecture & State',
      description:
          'Modular codebases structured with Clean Architecture, Riverpod, and BLoC.',
    ),
    (
      title: 'IoT & Realtime Systems',
      description:
          'Bluetooth Low Energy (BLE), MQTT, and WebSocket communication for connected hardware.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final about = context.select<PortfolioProvider, String>(
      (p) =>
          p.profile?.about ??
          'Software developer with experience shipping cross-platform mobile and web applications for enterprise clients and startups. Comfortable owning the full lifecycle from architecture and reactive state management through API and IoT integrations and store releases.',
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
                const SectionRailHeader(index: '01', title: 'About'),
                const SizedBox(height: 24),
                _AboutNarrative(about: about),
                const SizedBox(height: 36),
                ..._focusAreas.map(
                  (area) => _FocusLedgerRow(
                    title: area.title,
                    description: area.description,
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
                child: SectionRailHeader(index: '01', title: 'About'),
              ),
              const SizedBox(width: 48),
              Expanded(
                flex: 8,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _AboutNarrative(about: about),
                    const SizedBox(height: 44),
                    ..._focusAreas.map(
                      (area) => _FocusLedgerRow(
                        title: area.title,
                        description: area.description,
                        isCompact: false,
                      ),
                    ),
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

class _AboutNarrative extends StatelessWidget {
  final String about;

  const _AboutNarrative({required this.about});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Text(
        about,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: colors.secondaryText,
          height: 1.65,
        ),
      ),
    );
  }
}

class _FocusLedgerRow extends StatelessWidget {
  final String title;
  final String description;
  final bool isCompact;

  const _FocusLedgerRow({
    required this.title,
    required this.description,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colors.border, width: 1),
        ),
      ),
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: colors.primaryText,
                    letterSpacing: -0.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    color: colors.secondaryText,
                    height: 1.55,
                  ),
                ),
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 4,
                  child: Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: colors.primaryText,
                      letterSpacing: -0.15,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 6,
                  child: Text(
                    description,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 14.5,
                      color: colors.secondaryText,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
