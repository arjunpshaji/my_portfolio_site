import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:provider/provider.dart';

class NameWidget extends StatelessWidget {
  final String location;
  final bool isCompact;

  const NameWidget({
    super.key,
    required this.location,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.accent,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Available for select roles · $location',
                style: monoStyle(
                  context,
                  fontSize: 11.5,
                  color: colors.mutedText,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Text(
          name,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: isCompact ? 38 : 56,
            fontWeight: FontWeight.w800,
            color: colors.primaryText,
            letterSpacing: isCompact ? -1.2 : -1.9,
            height: 1.05,
          ),
        ),
      ],
    );
  }
}
