import 'package:flutter/material.dart';

import 'site_footer.dart';

/// A scrolling page that ends with the footer. On short pages the footer
/// still sits at the bottom of the window.
class ScrollPage extends StatelessWidget {
  const ScrollPage({super.key, required this.child, this.centered = false});

  final Widget child;

  /// Centre [child] vertically when the page is shorter than the window.
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (centered) const SizedBox.shrink(),
              child,
              const SiteFooter(),
            ],
          ),
        ),
      ),
    );
  }
}
