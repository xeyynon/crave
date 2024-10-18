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
    expect(find.text('Your campus food, delivered by peers'), findsOneWidget);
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
    expect(
      find.text('The survey results page is being built.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Crave home'));
    await tester.pumpAndSettle();
    expect(find.text('Your campus food, delivered by peers'), findsOneWidget);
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
    expect(find.text('Your campus food, delivered by peers'), findsOneWidget);
  });

  test('every header link points to a page', () {
    expect(navItems.map((i) => i.path), [
      Routes.home,
      Routes.order,
      Routes.signup,
      Routes.survey,
    ]);
  });
}
