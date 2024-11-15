import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/features/home/widgets/about_section.dart';
import 'package:crave/features/home/widgets/hero_section.dart';

import 'helpers.dart';

const _order = ValueKey('hero-order');
const _join = ValueKey('hero-join');

void main() {
  testWidgets('hero shows the headline, line and both actions', (tester) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('hero-headline')), findsOneWidget);
    expect(find.text(HeroSection.subline), findsOneWidget);
    expect(find.byKey(_order), findsOneWidget);
    expect(find.byKey(_join), findsOneWidget);
  });

  testWidgets('"Order now" opens the order page', (tester) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(_order));
    await tester.pumpAndSettle();
    expect(find.text('Place your order'), findsOneWidget);
  });

  testWidgets('"Become a delivery partner" opens sign-up', (tester) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(_join));
    await tester.pumpAndSettle();
    expect(find.text('Join as a delivery partner'), findsOneWidget);
  });

  // The website pushed its buttons below the first screen; this must not.
  for (final size in const [
    (name: 'desktop', width: 1280.0, height: 800.0),
    (name: 'laptop', width: 1024.0, height: 640.0),
    (name: 'phone', width: 390.0, height: 844.0),
    (name: 'small phone', width: 360.0, height: 640.0),
  ]) {
    testWidgets('both hero buttons fit on the first screen (${size.name})', (
      tester,
    ) async {
      useWidth(tester, size.width, height: size.height);
      await tester.pumpWidget(const CraveApp());
      await tester.pumpAndSettle();

      for (final key in [_order, _join]) {
        final rect = tester.getRect(find.byKey(key));
        expect(
          rect.bottom,
          lessThanOrEqualTo(size.height),
          reason: '$key bottom is ${rect.bottom}',
        );
        expect(rect.right, lessThanOrEqualTo(size.width));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('About section shows its heading and text', (tester) async {
    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text(AboutSection.body),
      200,
      scrollable: pageScroll,
    );
    expect(find.text('About Crave'), findsOneWidget);
    expect(find.text(AboutSection.body), findsOneWidget);
  });

  testWidgets('desktop headline breaks after the comma; phones wrap freely', (
    tester,
  ) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('hero-headline'))).data,
      HeroSection.headlineWide,
    );

    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('hero-headline'))).data,
      HeroSection.headline,
    );
  });

  testWidgets('screen readers hear the headline as one sentence', (
    tester,
  ) async {
    useWidth(tester, 1280);
    await tester.pumpWidget(const CraveApp());
    await tester.pumpAndSettle();
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel(HeroSection.headline), findsOneWidget);
    handle.dispose();
  });
}
