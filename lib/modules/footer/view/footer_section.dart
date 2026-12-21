import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:provider/provider.dart';

class FooterSection extends StatelessWidget {
  final VoidCallback? onBackToTop;

  const FooterSection({super.key, this.onBackToTop});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );
    final year = DateTime.now().year;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(
          top: BorderSide(color: colors.border, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.contentMaxWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isCompact = constraints.maxWidth < AppBreakpoints.compact;
              final horizontalPadding = isCompact ? 24.0 : 48.0;

              final copyright = Text(
                '© $year $name',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  color: colors.mutedText,
                ),
              );

              final builtWith = Text(
                'Built with Flutter & Dart',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  color: colors.mutedText,
                ),
              );

              final backToTop = onBackToTop != null
                  ? InkWell(
                      onTap: onBackToTop,
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Back to top',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.primaryText,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(
                              Icons.arrow_upward_rounded,
                              size: 14,
                              color: colors.primaryText,
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink();

              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 28,
                ),
                child: isCompact
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              copyright,
                              backToTop,
                            ],
                          ),
                          const SizedBox(height: 6),
                          builtWith,
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          copyright,
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              builtWith,
                              const SizedBox(width: 28),
                              backToTop,
                            ],
                          ),
                        ],
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}
