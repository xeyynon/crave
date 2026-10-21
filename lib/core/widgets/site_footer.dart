import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

import '../../app/site_scaffold.dart';
import '../../app/theme.dart';
import 'golden_snitch.dart';

/// Bottom of every page: the Crave brand on the left; who made it, a
/// portfolio link and "Back to top" on the right. Stacks on phones.
class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  static const tagline = 'Campus food delivery by students, for students.';
  static const githubHandle = '@xeyynon';
  static final githubUri = Uri.parse('https://github.com/xeyynon');

  /// The website listed on the developer's GitHub profile (checked
  /// 2026-12-08).
  static final portfolioUri = Uri.parse('https://suryapratik.vercel.app/');

  /// Secondary text on the charcoal footer (about 7:1 contrast).
  static const muted = Color(0xFFC2C2C2);

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;

    final links = Wrap(
      alignment: wide ? WrapAlignment.end : WrapAlignment.start,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 8,
      children: [
        const _MadeBy(),
        _FooterLink(
          key: const ValueKey('footer-portfolio'),
          uri: portfolioUri,
          label: 'Portfolio',
          trailing: Icons.north_east,
          withSnitch: true,
        ),
        if (wide)
          const SizedBox(
            height: 24,
            child: VerticalDivider(color: Colors.white24, width: 1),
          ),
        const _BackToTop(),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: CraveColors.charcoal,
        border: Border(top: BorderSide(color: Colors.white24)),
      ),
      padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 24, vertical: 32),
      child: wide
          // The link group may wrap onto two lines rather than overflow.
          ? Row(
              children: [
                const Expanded(child: _Brand()),
                const SizedBox(width: 24),
                // Takes its share of the row and sits at the right edge.
                Flexible(
                  child: Align(alignment: Alignment.centerRight, child: links),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [const _Brand(), const SizedBox(height: 20), links],
            ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/brand/logo.png',
              width: 36,
              height: 36,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: 10),
            Text(
              'Crave',
              style: textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          SiteFooter.tagline,
          style: textTheme.bodyLarge?.copyWith(color: SiteFooter.muted),
        ),
      ],
    );
  }
}

/// "Made by [GitHub mark] @xeyynon", the handle linking to GitHub.
class _MadeBy extends StatelessWidget {
  const _MadeBy();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Made by',
          style: textTheme.bodyLarge?.copyWith(color: SiteFooter.muted),
        ),
        const SizedBox(width: 4),
        _FooterLink(
          key: const ValueKey('footer-github'),
          uri: SiteFooter.githubUri,
          label: SiteFooter.githubHandle,
          semanticsLabel: 'GitHub ${SiteFooter.githubHandle}',
          leading: Image.asset(
            'assets/brand/github-mark.png',
            width: 20,
            height: 20,
            color: Colors.white,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}

/// A real web link (opens in a new tab; right-click works) styled as text.
/// With [withSnitch], kindofUI's golden snitch sits under the label and
/// beats its wings while the link is hovered or focused.
class _FooterLink extends StatefulWidget {
  const _FooterLink({
    super.key,
    required this.uri,
    required this.label,
    this.semanticsLabel,
    this.leading,
    this.trailing,
    this.withSnitch = false,
  });

  final Uri uri;
  final String label;
  final String? semanticsLabel;
  final Widget? leading;
  final IconData? trailing;
  final bool withSnitch;

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final button = Link(
      uri: widget.uri,
      target: LinkTarget.blank,
      builder: (context, followLink) => TextButton(
        onPressed: followLink,
        onHover: (h) => setState(() => _hovered = h),
        onFocusChange: (f) => setState(() => _focused = f),
        style: TextButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        child: Semantics(
          label: widget.semanticsLabel ?? widget.label,
          excludeSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.leading != null) ...[
                widget.leading!,
                const SizedBox(width: 8),
              ],
              Flexible(child: Text(widget.label)),
              if (widget.trailing != null) ...[
                const SizedBox(width: 4),
                Icon(widget.trailing, size: 14),
              ],
            ],
          ),
        ),
      ),
    );
    if (!widget.withSnitch) return button;

    // Like the original: centred under the label, nudged 4 px left, just
    // below the text.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          left: 0,
          right: 0,
          // Hangs just below the label, as in kindofUI (bottom: -9px there
          // with a 6px-padded link; this button is 48px tall).
          bottom: -3,
          child: IgnorePointer(
            child: Center(
              child: Transform.translate(
                offset: const Offset(-4, 0),
                child: GoldenSnitch(
                  key: const ValueKey('footer-snitch'),
                  flapping: _hovered || _focused,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Scrolls the page back to the top (instantly when motion is reduced).
class _BackToTop extends StatelessWidget {
  const _BackToTop();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      key: const ValueKey('footer-back-to-top'),
      onPressed: () {
        final position = Scrollable.maybeOf(context)?.position;
        if (position == null) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          position.jumpTo(0);
        } else {
          position.animateTo(
            0,
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeOut,
          );
        }
      },
      style: TextButton.styleFrom(
        foregroundColor: SiteFooter.muted,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(fontSize: 16),
      ),
      iconAlignment: IconAlignment.end,
      icon: const Icon(Icons.arrow_upward, size: 18),
      label: const Text('Back to top'),
    );
  }
}
