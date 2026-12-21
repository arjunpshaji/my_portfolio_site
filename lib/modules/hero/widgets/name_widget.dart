import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_colors.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:provider/provider.dart';

class NameWidget extends StatelessWidget {
  final bool isCompact;

  const NameWidget({super.key, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final name = context.select<PortfolioProvider, String>(
      (p) => p.profile?.fullName ?? 'Arjun P Shaji',
    );

    // Always use warm bone inside DifferenceBlend so BlendMode.difference
    // produces bone ink on obsidian (#0E0E0E) AND obsidian ink on bone
    // (#EDEAE3), while vividly inverting over the vermilion hero portrait.
    return EdgeToEdgeDisplay(
      text: name,
      color: AppColors.obsidian.bone,
      maxHeight: isCompact ? 110 : 250,
      alignment: Alignment.center,
    );
  }
}
