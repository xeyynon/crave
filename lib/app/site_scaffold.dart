import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'router.dart';
import 'theme.dart';

/// Below this width the header links move into a menu.
const wideLayoutMinWidth = 720.0;

/// Logo size in the header, in logical pixels.
const headerLogoSize = 44.0;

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
    final wide = MediaQuery.sizeOf(context).width >= wideLayoutMinWidth;

    return Scaffold(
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
                const SizedBox(width: 16),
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
            textStyle: TextStyle(
              fontSize: 16,
              fontWeight: current ? FontWeight.bold : FontWeight.normal,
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
