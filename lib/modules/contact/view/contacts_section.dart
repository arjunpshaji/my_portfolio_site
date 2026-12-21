import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_portfolio/models/social_links.dart';
import 'package:my_portfolio/providers/portfolio_provider.dart';
import 'package:my_portfolio/support/helper.dart';
import 'package:my_portfolio/theme/app_theme.dart';
import 'package:my_portfolio/theme/widgets/editorial_widgets.dart';
import 'package:my_portfolio/theme/widgets/image_button.dart';
import 'package:provider/provider.dart';

class SocialLinksBar extends StatelessWidget {
  final bool centered;

  const SocialLinksBar({super.key, this.centered = false});

  @override
  Widget build(BuildContext context) {
    final socialLinks = context.select<PortfolioProvider, List<SocialLink>>(
      (p) => p.socialLinks,
    );

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      alignment: centered ? WrapAlignment.center : WrapAlignment.start,
      children: socialLinks.map((link) {
        final label = link.label.toLowerCase();
        final String assetPath;
        if (label.contains('linkedin')) {
          assetPath = 'assets/icons/linkedin_icon.png';
        } else if (label.contains('github')) {
          assetPath = 'assets/icons/github_logo.png';
        } else if (label.contains('instagram')) {
          assetPath = 'assets/icons/instagram_icon.png';
        } else if (label.contains('gmail') || label.contains('email')) {
          assetPath = 'assets/icons/gmail_icon.png';
        } else {
          return const SizedBox.shrink();
        }

        return ImageButton(
          assetPath: assetPath,
          tooltip: link.label,
          onTap: () => launchAppUrl(link.url),
        );
      }).toList(),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final email = context.select<PortfolioProvider, String>(
      (p) => p.profile?.email ?? 'imarjunpshaji@gmail.com',
    );
    final location = context.select<PortfolioProvider, String>(
      (p) => p.profile?.location ?? 'Kerala, India',
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < AppBreakpoints.compact;
        final verticalPadding = isCompact ? 56.0 : 88.0;

        final body = _ContactContent(
          email: email,
          location: location,
          isCompact: isCompact,
        );

        if (isCompact) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: verticalPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionRailHeader(index: '05', title: 'Contact'),
                const SizedBox(height: 24),
                body,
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
                child: SectionRailHeader(index: '05', title: 'Contact'),
              ),
              const SizedBox(width: 48),
              Expanded(
                flex: 8,
                child: body,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContactContent extends StatelessWidget {
  final String email;
  final String location;
  final bool isCompact;

  const _ContactContent({
    required this.email,
    required this.location,
    required this.isCompact,
  });

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start a conversation.',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: isCompact ? 30 : 40,
            fontWeight: FontWeight.w800,
            color: colors.primaryText,
            letterSpacing: -1.1,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'Open to senior Flutter roles, architecture consulting, or freelance builds. Write directly or connect on GitHub and LinkedIn.',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 16,
              color: colors.secondaryText,
              height: 1.6,
            ),
          ),
        ),
        const SizedBox(height: 28),
        _EmailBox(email: email, isCompact: isCompact),
        const SizedBox(height: 18),
        Text(
          '$location · Available for remote work',
          style: monoStyle(
            context,
            fontSize: 12,
            color: colors.mutedText,
          ),
        ),
      ],
    );
  }
}

class _EmailBox extends StatefulWidget {
  final String email;
  final bool isCompact;

  const _EmailBox({required this.email, required this.isCompact});

  @override
  State<_EmailBox> createState() => _EmailBoxState();
}

class _EmailBoxState extends State<_EmailBox> {
  bool _isCopied = false;

  void _copyEmail() {
    Clipboard.setData(ClipboardData(text: widget.email));
    setState(() => _isCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = appColor(context);

    final emailText = SelectableText(
      widget.email,
      style: monoStyle(
        context,
        fontSize: 13.5,
        fontWeight: FontWeight.w500,
        color: colors.primaryText,
        letterSpacing: 0.1,
      ),
    );

    final copyButton = EditorialButton(
      label: _isCopied ? 'Copied' : 'Copy',
      leadingIcon: _isCopied ? Icons.check_rounded : Icons.copy_rounded,
      variant: _isCopied
          ? EditorialButtonVariant.subtle
          : EditorialButtonVariant.secondary,
      minHeight: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      onPressed: _copyEmail,
    );

    final sendButton = EditorialButton(
      label: 'Send Email',
      variant: EditorialButtonVariant.primary,
      minHeight: 40,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      onPressed: () => launchAppUrl('mailto:${widget.email}'),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(widget.isCompact ? 16 : 14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: _isCopied ? colors.accent : colors.border,
            width: 1,
          ),
        ),
        child: widget.isCompact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'DIRECT EMAIL',
                    style: monoStyle(
                      context,
                      fontSize: 10.5,
                      color: colors.mutedText,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  emailText,
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: copyButton),
                      const SizedBox(width: 10),
                      Expanded(child: sendButton),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  const SizedBox(width: 8),
                  Expanded(child: emailText),
                  const SizedBox(width: 12),
                  copyButton,
                  const SizedBox(width: 8),
                  sendButton,
                ],
              ),
      ),
    );
  }
}
