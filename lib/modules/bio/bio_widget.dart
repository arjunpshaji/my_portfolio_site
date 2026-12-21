import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/motion_primitives.dart';
import 'package:provider/provider.dart';

/// `[ INTRO ]` 3-column asymmetric editorial bio with staggered scroll reveals.
class BioWidget extends StatelessWidget {
  final ValueListenable<double>? scrollOffset;

  const BioWidget({super.key, this.scrollOffset});

  static const _disciplines = [
    (index: '01', name: 'CROSS-PLATFORM', detail: 'FLUTTER / DART'),
    (index: '02', name: 'ARCHITECTURE', detail: 'RIVERPOD / BLOC'),
    (index: '03', name: 'IOT & REALTIME', detail: 'BLE / GRAPHQL'),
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

    const sideBio =
        'Specializing in Clean Architecture, Riverpod and BLoC state management, GraphQL and REST APIs, Bluetooth Low Energy hardware integrations, and end-to-end Google Play and App Store releases.';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final isMedium = constraints.maxWidth < AppBreakpoints.expanded;

        final leftColumn = ScrollReveal(
          scrollOffset: scrollOffset,
          delay: Duration.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const BracketLabel(label: 'Intro'),
              const SizedBox(height: 16),
              Text(
                about,
                style: monoStyle(
                  context,
                  fontSize: 12,
                  color: colors.bone,
                  letterSpacing: 0.0,
                  height: 1.65,
                ),
              ),
            ],
          ),
        );

        final centerLedger = ScrollReveal(
          scrollOffset: scrollOffset,
          delay: const Duration(milliseconds: 90),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(color: colors.border, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _disciplines.asMap().entries.map((entry) {
                final i = entry.key;
                final d = entry.value;
                final isLast = i == _disciplines.length - 1;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    border: isLast
                        ? null
                        : Border(
                            bottom: BorderSide(color: colors.border, width: 1),
                          ),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            d.index,
                            style: monoStyle(
                              context,
                              fontSize: 10.5,
                              color: colors.mutedText,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            d.name,
                            style: monoStyle(
                              context,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: colors.bone,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        d.detail,
                        style: monoStyle(
                          context,
                          fontSize: 10,
                          color: colors.mutedText,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );

        final rightColumn = ScrollReveal(
          scrollOffset: scrollOffset,
          delay: const Duration(milliseconds: 170),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sideBio,
                style: monoStyle(
                  context,
                  fontSize: 12,
                  color: colors.bone,
                  letterSpacing: 0.0,
                  height: 1.65,
                ),
              ),
              if (cvUrl != null && cvUrl.isNotEmpty) ...[
                const SizedBox(height: 24),
                BrutalistButton(
                  label: 'Download CV',
                  variant: BrutalistButtonVariant.outlinedDark,
                  onPressed: () => launchAppUrl(cvUrl),
                ),
              ],
            ],
          ),
        );

        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppBreakpoints.gutter,
            vertical: isCompact ? 64 : 112,
          ),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    leftColumn,
                    const SizedBox(height: 28),
                    centerLedger,
                    const SizedBox(height: 28),
                    rightColumn,
                  ],
                )
              : isMedium
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: leftColumn),
                            const SizedBox(width: 32),
                            Expanded(child: rightColumn),
                          ],
                        ),
                        const SizedBox(height: 32),
                        centerLedger,
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 10, child: leftColumn),
                        const SizedBox(width: 32),
                        Expanded(flex: 9, child: centerLedger),
                        const SizedBox(width: 32),
                        Expanded(flex: 10, child: rightColumn),
                      ],
                    ),
        );
      },
    );
  }
}
