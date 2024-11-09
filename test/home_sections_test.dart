import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/features/home/widgets/benefits_section.dart';
import 'package:crave/features/home/widgets/features_section.dart';
import 'package:crave/features/home/widgets/how_it_works_section.dart';

import 'helpers.dart';

/// [text] inside the section of type [T] (some words appear in two sections).
Finder inSection<T>(String text) =>
    find.descendant(of: find.byType(T), matching: find.text(text));

Future<void> openHome(
  WidgetTester tester,
  double width, {
  double height = 800,
}) async {
  useWidth(tester, width, height: height);
  await tester.pumpWidget(const CraveApp());
  await tester.pumpAndSettle();
}

void main() {
  for (final width in const [1280.0, 390.0, 360.0]) {
    testWidgets('all three sections show their content at ${width}px', (
      tester,
    ) async {
      await openHome(tester, width);

      await tester.scrollUntilVisible(
        find.text('How it works'),
        300,
        scrollable: pageScroll,
      );
      for (final step in HowItWorksSection.steps) {
        expect(inSection<HowItWorksSection>(step), findsOneWidget);
      }

      await tester.scrollUntilVisible(
        find.text('Features'),
        300,
        scrollable: pageScroll,
      );
      for (final f in FeaturesSection.features) {
        await tester.scrollUntilVisible(
          find.text(f.label),
          200,
          scrollable: pageScroll,
        );
        expect(find.text(f.label), findsOneWidget);
      }

      for (final g in BenefitsSection.groups) {
        await tester.scrollUntilVisible(
          find.text(g.title),
          200,
          scrollable: pageScroll,
        );
        for (final p in g.points) {
          await tester.scrollUntilVisible(
            inSection<BenefitsSection>(p),
            200,
            scrollable: pageScroll,
          );
          expect(inSection<BenefitsSection>(p), findsOneWidget);
        }
      }

      // No layout overflow at this width.
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('steps are numbered in order for screen readers', (tester) async {
    await openHome(tester, 1280);
    final handle = tester.ensureSemantics();

    await tester.scrollUntilVisible(
      find.text('How it works'),
      300,
      scrollable: pageScroll,
    );
    for (var i = 0; i < HowItWorksSection.steps.length; i++) {
      expect(
        find.bySemanticsLabel('Step ${i + 1}: ${HowItWorksSection.steps[i]}'),
        findsOneWidget,
      );
    }
    handle.dispose();
  });

  testWidgets('wide screen shows the steps side by side, left to right', (
    tester,
  ) async {
    await openHome(tester, 1280);
    await tester.scrollUntilVisible(
      find.text('How it works'),
      300,
      scrollable: pageScroll,
    );

    final xs = [
      for (final s in HowItWorksSection.steps)
        tester.getCenter(inSection<HowItWorksSection>(s)).dx,
    ];
    expect(xs, orderedEquals([...xs]..sort()));
    final ys = {
      for (final s in HowItWorksSection.steps)
        tester.getTopLeft(inSection<HowItWorksSection>(s)).dy.round(),
    };
    expect(ys.length, 1, reason: 'steps should share one row');
  });

  testWidgets('phone shows features two per row', (tester) async {
    await openHome(tester, 390, height: 844);
    final first = FeaturesSection.features[0].label;
    final second = FeaturesSection.features[1].label;
    final third = FeaturesSection.features[2].label;
    await tester.scrollUntilVisible(
      find.text(third),
      300,
      scrollable: pageScroll,
    );

    final y1 = tester
        .getTopLeft(find.byIcon(FeaturesSection.features[0].icon))
        .dy;
    final y2 = tester
        .getTopLeft(find.byIcon(FeaturesSection.features[1].icon))
        .dy;
    final y3 = tester
        .getTopLeft(find.byIcon(FeaturesSection.features[2].icon))
        .dy;
    expect(y1, y2, reason: '$first and $second share a row');
    expect(y3, greaterThan(y1), reason: '$third starts the next row');
    expect(find.byType(Icon), findsWidgets);
  });
}
