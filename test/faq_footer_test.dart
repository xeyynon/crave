import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/core/widgets/golden_snitch.dart';
import 'package:crave/core/widgets/site_footer.dart';
import 'package:crave/features/home/widgets/faq_section.dart';
import 'package:crave/features/home/widgets/join_section.dart';

import 'helpers.dart';

Future<void> openAt(
  WidgetTester tester,
  String path, {
  double width = 390,
}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(CraveApp(initialLocation: path));
  await tester.pumpAndSettle();
}

Finder question(int i) => find.text(FaqSection.faqs[i].question);
Finder answer(int i) => find.text(FaqSection.faqs[i].answer);

void main() {
  testWidgets('FAQ: answers start closed', (tester) async {
    await openAt(tester, '/');
    await tester.scrollUntilVisible(question(2), 300, scrollable: pageScroll);

    for (var i = 0; i < FaqSection.faqs.length; i++) {
      expect(question(i), findsOneWidget);
      expect(answer(i), findsNothing);
    }
  });

  testWidgets('FAQ: opening one question closes the other', (tester) async {
    await openAt(tester, '/');
    await tester.scrollUntilVisible(question(2), 300, scrollable: pageScroll);

    await tester.tap(question(0));
    await tester.pumpAndSettle();
    expect(answer(0), findsOneWidget);

    await tester.tap(question(1));
    await tester.pumpAndSettle();
    expect(answer(1), findsOneWidget);
    expect(
      answer(0),
      findsNothing,
      reason: 'the website bug: both stayed shut',
    );

    await tester.tap(question(1));
    await tester.pumpAndSettle();
    expect(answer(1), findsNothing, reason: 'tapping again closes it');
  });

  testWidgets('FAQ: screen readers hear whether a question is open', (
    tester,
  ) async {
    await openAt(tester, '/');
    final handle = tester.ensureSemantics();
    await tester.scrollUntilVisible(question(2), 300, scrollable: pageScroll);

    Finder header() =>
        find.ancestor(of: question(0), matching: find.byType(Semantics)).first;
    expect(
      tester.getSemantics(header()),
      isSemantics(hasExpandedState: true, isExpanded: false),
    );

    await tester.tap(question(0));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(header()),
      isSemantics(hasExpandedState: true, isExpanded: true),
    );
    handle.dispose();
  });

  testWidgets('"Sign up to deliver" opens the sign-up page', (tester) async {
    await openAt(tester, '/');
    final button = find.byKey(const ValueKey('join-signup'));
    await tester.scrollUntilVisible(button, 300, scrollable: pageScroll);
    expect(find.text(JoinSection.body), findsOneWidget);

    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('Join as a delivery partner'), findsOneWidget);
  });

  for (final path in ['/', '/order', '/signup', '/survey', '/no-such-page']) {
    for (final width in const [1280.0, 360.0]) {
      testWidgets('footer is on $path at ${width}px with brand and links', (
        tester,
      ) async {
        await openAt(tester, path, width: width);
        final footer = find.byType(SiteFooter);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('footer-back-to-top')),
          300,
          scrollable: pageScroll,
        );
        Finder inFooter(Finder f) => find.descendant(of: footer, matching: f);
        expect(inFooter(find.text('Crave')), findsOneWidget);
        expect(inFooter(find.text(SiteFooter.tagline)), findsOneWidget);
        expect(inFooter(find.text('Made by')), findsOneWidget);
        expect(inFooter(find.text(SiteFooter.githubHandle)), findsOneWidget);
        expect(inFooter(find.text('Portfolio')), findsOneWidget);
        expect(inFooter(find.text('Back to top')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('footer sits at the bottom of the window on a short page', (
    tester,
  ) async {
    await openAt(tester, '/order', width: 1280);
    final footerBottom = tester.getRect(find.byType(SiteFooter)).bottom;
    expect(footerBottom, 844);
  });

  testWidgets('footer stays slim on desktop (one row, under 100 px)', (
    tester,
  ) async {
    // 1600 px: the test font is far wider than Roboto, so at 1280 the links
    // wrap in tests while they fit on one row in a real browser (about 84 px
    // tall at 1280, measured 2026-12-08).
    await openAt(tester, '/order', width: 1600);
    expect(tester.getSize(find.byType(SiteFooter)).height, lessThan(100));
  });

  testWidgets('"Back to top" scrolls the page to the top', (tester) async {
    await openAt(tester, '/');
    final back = find.byKey(const ValueKey('footer-back-to-top'));
    await tester.scrollUntilVisible(back, 300, scrollable: pageScroll);
    final position = tester.state<ScrollableState>(pageScroll).position;
    expect(position.pixels, greaterThan(0));

    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(position.pixels, 0);
  });

  testWidgets('screen readers hear "GitHub @xeyynon" for the profile link', (
    tester,
  ) async {
    await openAt(tester, '/');
    final handle = tester.ensureSemantics();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('footer-github')),
      300,
      scrollable: pageScroll,
    );
    expect(find.bySemanticsLabel('GitHub @xeyynon'), findsOneWidget);
    handle.dispose();
  });

  test('footer links go to GitHub and the portfolio over https', () {
    expect(SiteFooter.githubUri.toString(), 'https://github.com/xeyynon');
    expect(
      SiteFooter.portfolioUri.toString(),
      'https://suryapratik.vercel.app/',
    );
  });

  group('golden snitch under Portfolio', () {
    Future<void> openToFooter(WidgetTester tester) async {
      await openAt(tester, '/', width: 1280);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('footer-portfolio')),
        300,
        scrollable: pageScroll,
      );
    }

    bool beating(WidgetTester tester) =>
        (tester.state(
              find.byKey(const ValueKey('footer-snitch')),
            ) as dynamic).isBeating
            as bool;

    testWidgets('sits under the Portfolio link', (tester) async {
      await openToFooter(tester);
      final snitch = tester.getRect(
        find.byKey(const ValueKey('footer-snitch')),
      );
      final label = tester.getRect(
        find.descendant(
          of: find.byKey(const ValueKey('footer-portfolio')),
          matching: find.text('Portfolio'),
        ),
      );
      expect(snitch.size, GoldenSnitch.size);
      expect(snitch.top, greaterThanOrEqualTo(label.center.dy));
      // Like kindofUI: centred under the whole link, 4 px left of centre.
      final link = tester.getRect(
        find.byKey(const ValueKey('footer-portfolio')),
      );
      expect((snitch.center.dx - (link.center.dx - 4)).abs(), lessThan(1));
    });

    testWidgets('beats its wings while hovered, then stops', (tester) async {
      await openToFooter(tester);
      expect(beating(tester), isFalse);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('footer-portfolio'))),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(beating(tester), isTrue);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(beating(tester), isFalse);
    });

    testWidgets('stays still when reduced motion is on', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openToFooter(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(
        tester.getCenter(find.byKey(const ValueKey('footer-portfolio'))),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(beating(tester), isFalse);
    });

    testWidgets('is hidden from screen readers', (tester) async {
      await openToFooter(tester);
      final handle = tester.ensureSemantics();
      final node = tester.getSemantics(
        find.byKey(const ValueKey('footer-snitch')),
      );
      expect(node.label, isNot(contains('snitch')));
      handle.dispose();
    });
  });
}
