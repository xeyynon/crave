import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'theme.dart';

/// Below this width page content switches to its one-column (phone) layout.
const wideLayoutMinWidth = 720.0;

/// Logo size in the header, in logical pixels.
const headerLogoSize = 44.0;

/// Room the logo button takes: the logo, the button's own padding (8 each
/// side) and the space before it.
const _logoSlot = headerLogoSize + 16 + 8;

/// A text button's padding on each side of its label (Material 3 default).
const _linkPadding = 12.0;

/// Space kept after the last link.
const _trailingGap = 16.0;

TextStyle _linkTextStyle(BuildContext context, {required bool current}) =>
    (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
      fontSize: 16,
      fontWeight: current ? FontWeight.bold : FontWeight.normal,
    );

/// Whether every header link fits on one line at the current window width
/// and text size. Measured rather than a fixed breakpoint, so a sixth link
/// or a reader's larger text setting switches to the menu instead of
/// overflowing.
bool headerLinksFit(BuildContext context) {
  final scaler = MediaQuery.textScalerOf(context);
  var needed = _logoSlot + _trailingGap;
  for (final item in navItems) {
    final painter = TextPainter(
      // Measured bold: the current page's link is bold and slightly wider.
      text: TextSpan(
        text: item.label,
        style: _linkTextStyle(context, current: true),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    needed += painter.width + 2 * _linkPadding;
    painter.dispose();
  }
  return MediaQuery.sizeOf(context).width >= needed;
}

/// Header with the logo and page links, shared by every page.
class SiteScaffold extends StatelessWidget {
  const SiteScaffold({
    super.key,
    required this.currentPath,
    required this.child,
  });

  /// The page being shown, or null when the address matched no page.
  final String? currentPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = headerLinksFit(context);

    return Title(
      title: pageTitle(currentPath),
      color: CraveColors.charcoal,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          automaticallyImplyLeading: false,
          titleSpacing: 8,
          title: IconButton(
            tooltip: 'Crave home',
            onPressed: () => context.go(Routes.home),
            icon: SizedBox.square(
              dimension: headerLogoSize,
              child: Image.asset(
                'assets/brand/logo.png',
                excludeFromSemantics: true,
              ),
            ),
          ),
          actions: wide
              ? [
                  for (final item in navItems)
                    _HeaderLink(
                      label: item.label,
                      current: isCurrentSection(item.path, currentPath),
                      onPressed: () => context.go(item.path),
                    ),
                  const SizedBox(width: _trailingGap),
                ]
              : null,
        ),
        // On narrow screens AppBar shows a menu button that opens this.
        endDrawer: wide
            ? null
            : Drawer(
                child: SafeArea(
                  child: ListView(
                    children: [
                      for (final item in navItems)
                        ListTile(
                          title: Text(
                            item.label,
                            style: isCurrentSection(item.path, currentPath)
                                ? const TextStyle(fontWeight: FontWeight.bold)
                                : null,
                          ),
                          selected: isCurrentSection(item.path, currentPath),
                          selectedColor: CraveColors.ink,
                          onTap: () {
                            Navigator.of(context).pop();
                            context.go(item.path);
                          },
                        ),
                    ],
                  ),
                ),
              ),
        body: child,
      ),
    );
  }
}

class _HeaderLink extends StatelessWidget {
  const _HeaderLink({
    required this.label,
    required this.current,
    required this.onPressed,
  });

  final String label;
  final bool current;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // MergeSemantics puts "selected" on the link itself; without it the
    // flag landed on the header bar and screen readers never heard it.
    return MergeSemantics(
      child: Semantics(
        selected: current,
        child: TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: current ? Colors.white : CraveColors.yellow,
            padding: const EdgeInsets.symmetric(horizontal: _linkPadding),
            textStyle: _linkTextStyle(context, current: current).copyWith(
              decoration: current ? TextDecoration.underline : null,
              decorationColor: Colors.white,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
