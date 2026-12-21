import 'package:flutter/material.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:provider/provider.dart';

/// Clean editorial portrait frame with zero overlapping badges or glow rings.
class ProfileImageWidget extends StatelessWidget {
  final bool isCompact;

  const ProfileImageWidget({super.key, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);
    final profileImage = context.select<PortfolioProvider, String?>(
      (p) => p.profile?.profileImage,
    );

    final useNetwork = profileImage != null &&
        profileImage.isNotEmpty &&
        !profileImage.startsWith('assets/');

    return Align(
      alignment: isCompact ? Alignment.center : Alignment.centerRight,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isCompact ? 420 : 380),
        child: AspectRatio(
          aspectRatio: 4 / 5,
          child: Container(
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.border, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: useNetwork
                ? Image.network(
                    profileImage,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, __, ___) => _localPortrait(),
                  )
                : _localPortrait(),
          ),
        ),
      ),
    );
  }

  Widget _localPortrait() {
    return Image.asset(
      'assets/images/mydp.png',
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      semanticLabel: 'Portrait of Arjun P Shaji',
    );
  }
}
