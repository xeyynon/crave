import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher/link.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/features/survey/survey_screen.dart';

import 'helpers.dart';

void main() {
  testWidgets('survey page explains the PDF and links to it in a new tab', (
    tester,
  ) async {
    useWidth(tester, 390, height: 844);
    await tester.pumpWidget(const CraveApp(initialLocation: Routes.survey));
    await tester.pumpAndSettle();

    expect(find.text(SurveyScreen.intro), findsOneWidget);
    expect(find.text(SurveyScreen.sizeNote), findsOneWidget);
    expect(find.byKey(const ValueKey('survey-pdf')), findsOneWidget);

    final link = tester.widget<Link>(
      find.ancestor(
        of: find.byKey(const ValueKey('survey-pdf')),
        matching: find.byType(Link),
      ),
    );
    expect(link.uri.toString(), 'https://crave-self.vercel.app/survey.pdf');
    expect(link.target, LinkTarget.blank);
  });

  test('the PDF is linked, not bundled into the app', () {
    // Its contents haven't been checked for personal details (DEC-012).
    expect(SurveyScreen.pdfUri.scheme, 'https');
  });
}
