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

}\n