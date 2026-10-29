import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/app/site_scaffold.dart';

import 'helpers.dart';

void main() {
  testWidgets('home page shows the logo and headline', (tester) async {
    useWidth(tester, 1200);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Crave logo'), findsOneWidget);
    expect(find.byKey(const ValueKey('hero-headline')), findsOneWidget);
  });

  testWidgets('header logo stays small enough to fit the header', (
    tester,
  ) async {
    useWidth(tester, 1200);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    final logo = tester.getSize(
      find.descendant(
        of: find.byTooltip('Crave home'),
        matching: find.byType(Image),
      ),
    );
    expect(logo.width, lessThanOrEqualTo(headerLogoSize));
    expect(logo.height, lessThanOrEqualTo(headerLogoSize));
  });

  testWidgets('wide screen: header links open each page', (tester) async {
    useWidth(tester, 1200);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    await tester.tap(headerLink('Order now'));
    await tester.pumpAndSettle();
    expect(find.text('Place your order'), findsOneWidget);

    await tester.tap(headerLink('Join as delivery partner'));
    await tester.pumpAndSettle();
    expect(find.text('Join as a delivery partner'), findsOneWidget);

    await tester.tap(headerLink('Survey results'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('survey-not-published')), findsOneWidget);

    await tester.tap(find.byTooltip('Crave home'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hero-headline')), findsOneWidget);
  });

  testWidgets('narrow screen: links are in a menu', (tester) async {
    useWidth(tester, 360);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    expect(headerLink('Order now'), findsNothing);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Order now'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Place your order'), findsOneWidget);
    expect(find.byType(Drawer), findsNothing);
  });

  testWidgets('unknown address shows page not found', (tester) async {
    useWidth(tester, 1200);
    await tester.pumpWidget(const CraveApp(initialLocation: '/no-such-page'));
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);

    await tester.tap(find.text('Go to the home page'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('hero-headline')), findsOneWidget);
  });

  for (final scale in const [1.0, 1.5, 2.0]) {
    for (final width in const [720.0, 900.0, 1280.0, 1600.0]) {
      testWidgets('header never overflows: ${width}px at text size $scale', (
        tester,
      ) async {
        useWidth(tester, width);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await tester.pumpWidget(const CraveApp());
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        // Either all links are in the header, or the menu button is there.
        final links = headerLink('My orders').evaluate().isNotEmpty;
        final menu = find
            .byTooltip('Open navigation menu')
            .evaluate()
            .isNotEmpty;
        expect(links != menu, isTrue, reason: 'exactly one way to navigate');
      });
    }
  }

  testWidgets('large text on a desktop moves the links into the menu', (
    tester,
  ) async {
    useWidth(tester, 1280);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();
    expect(headerLink('My orders'), findsNothing);
    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
  });

  test('every header link points to a page', () {
    expect(navItems.map((i) => i.path), [
      Routes.home,
      Routes.order,
      Routes.signup,
      Routes.survey,
      Routes.orders,
    ]);
  });

  testWidgets('current header link is bold and white, not underlined', (
    tester,
  ) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    TextStyle styleOf(String label) => tester
        .widget<DefaultTextStyle>(
          find
              .ancestor(
                of: headerLink(label),
                matching: find.byType(DefaultTextStyle),
              )
              .first,
        )
        .style;

    final home = styleOf('Home');
    expect(home.fontWeight, FontWeight.bold);
    expect(home.color, Colors.white);
    expect(home.decoration, anyOf(isNull, TextDecoration.none));

    final other = styleOf('Order now');
    expect(other.fontWeight, isNot(FontWeight.bold));
    expect(other.decoration, anyOf(isNull, TextDecoration.none));
  });
}
