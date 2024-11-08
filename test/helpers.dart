import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A link in the page header (not a button with the same words lower down).
Finder headerLink(String label) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(label));

/// Sets the test window to [width] x [height] logical pixels.
void useWidth(WidgetTester tester, double width, {double height = 800}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// Opens [path] as if typed in the browser's address bar.
abstract final class GoRouterHelper {
  static void go(WidgetTester tester, String path) =>
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(path);
}

/// The page's own scroll area. Pages can contain other scrollable widgets
/// (a text box scrolls internally), so scroll helpers must name this one.
Finder get pageScroll => find.byType(Scrollable).first;
