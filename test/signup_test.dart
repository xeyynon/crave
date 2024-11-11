import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';
import 'package:crave/app/router.dart';
import 'package:crave/features/signup/signup_screen.dart';
import 'package:crave/features/signup/signup_validation.dart';

import 'helpers.dart';

Future<void> openSignup(WidgetTester tester, {double width = 390}) async {
  useWidth(tester, width, height: 844);
  await tester.pumpWidget(const CraveApp(initialLocation: Routes.signup));
  await tester.pumpAndSettle();
}

Future<void> type(WidgetTester tester, String key, String text) async {
  final field = find.byKey(ValueKey('signup-$key'));
  await tester.scrollUntilVisible(field, 200, scrollable: pageScroll);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> submit(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('signup-submit'));
  await tester.scrollUntilVisible(button, 200, scrollable: pageScroll);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> pickHostel(WidgetTester tester, String hostel) async {
  final field = find.byKey(const ValueKey('signup-hostel'));
  await tester.scrollUntilVisible(field, 200, scrollable: pageScroll);
  await tester.tap(field);
  await tester.pumpAndSettle();
  await tester.tap(find.text(hostel).last);
  await tester.pumpAndSettle();
}

Future<void> fillValid(WidgetTester tester) async {
  await type(tester, 'name', 'Asha Rao');
  await type(tester, 'email', 'asha@example.com');
  await type(tester, 'roll', '23BCE7123');
  await pickHostel(tester, 'LH 2');
  await type(tester, 'password', 'not-my-real-one');
  await type(tester, 'confirm', 'not-my-real-one');
}

void main() {
  group('sign-up rules', () {
    test('name', () {
      expect(SignupRules.name(''), isNotNull);
      expect(SignupRules.name('   '), isNotNull);
      expect(SignupRules.name('A'), isNotNull);
      expect(SignupRules.name('x' * 61), isNotNull);
      expect(SignupRules.name('Asha Rao'), isNull);
    });

    test('email: any valid address is fine', () {
      expect(SignupRules.email(''), isNotNull);
      expect(SignupRules.email('asha'), isNotNull);
      expect(SignupRules.email('asha@college'), isNotNull);
      expect(SignupRules.email('asha @x.in'), isNotNull);
      expect(SignupRules.email('asha@gmail.com'), isNull);
      expect(SignupRules.email(' asha@vitap.ac.in '), isNull);
    });

    test('roll number: letters and digits, 5 to 15 long', () {
      expect(SignupRules.rollNumber(''), isNotNull);
      expect(SignupRules.rollNumber('23 BCE'), isNotNull);
      expect(SignupRules.rollNumber('23-BCE-7123'), isNotNull);
      expect(SignupRules.rollNumber('23BC'), isNotNull);
      expect(SignupRules.rollNumber('X' * 16), isNotNull);
      expect(SignupRules.rollNumber('23BCE7123'), isNull);
      expect(SignupRules.rollNumber('22mic0001'), isNull);
    });

    test('password: at least 8 characters, nothing fussier', () {
      expect(SignupRules.password(''), isNotNull);
      expect(SignupRules.password('abc'), isNotNull);
      expect(SignupRules.password('x' * 7), isNotNull);
      expect(SignupRules.password('x' * 8), isNull);
      expect(SignupRules.password('all lower case words'), isNull);
      expect(SignupRules.password('x' * 65), isNotNull);
    });

    test('hostel: one of the blocks', () {
      expect(SignupRules.hostel(null), isNotNull);
      expect(SignupRules.hostel('MH 9'), isNotNull);
      expect(SignupRules.hostel('CB'), isNull);
      expect(SignupRules.hostel('LH 4'), isNull);
    });

    test('passwords must match', () {
      expect(SignupRules.confirmPassword('', 'abc'), isNotNull);
      expect(SignupRules.confirmPassword('abd', 'abc'), isNotNull);
      expect(SignupRules.confirmPassword('abc', 'abc'), isNull);
    });
  });

  group('sign-up page', () {
    testWidgets('says up front that it is a demo', (tester) async {
      await openSignup(tester);
      expect(find.text(SignupScreen.demoNote), findsOneWidget);
    });

    testWidgets('no errors show before the button is pressed', (tester) async {
      await openSignup(tester);
      await type(tester, 'email', 'not-an-email');
      expect(
        find.text('Enter an email like name@college.ac.in.'),
        findsNothing,
      );
    });

    testWidgets('an empty form lists an error under every field', (
      tester,
    ) async {
      await openSignup(tester);
      await submit(tester);
      for (final message in [
        'Enter your full name.',
        'Enter your email.',
        'Enter your roll number.',
        'Choose your hostel block.',
        'Enter a password.',
        'Enter the password again.',
      ]) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(find.byKey(const ValueKey('signup-done')), findsNothing);
    });

    testWidgets('after pressing, errors clear as each field is fixed', (
      tester,
    ) async {
      await openSignup(tester);
      await submit(tester);
      await type(tester, 'name', 'Asha Rao');
      expect(find.text('Enter your full name.'), findsNothing);
      expect(find.text('Enter your email.'), findsOneWidget);
    });

    testWidgets('mismatched passwords are caught', (tester) async {
      await openSignup(tester);
      await fillValid(tester);
      await type(tester, 'confirm', 'something-else');
      await submit(tester);
      expect(find.text('Passwords don\'t match.'), findsOneWidget);
      expect(find.byKey(const ValueKey('signup-done')), findsNothing);
    });

    testWidgets('a valid form ends in an honest demo message', (tester) async {
      await openSignup(tester);
      await fillValid(tester);
      await submit(tester);

      expect(find.text('Thanks, Asha. Demo sign-up complete.'), findsOneWidget);
      expect(find.textContaining('No account was created'), findsOneWidget);
      expect(find.textContaining('successfully signed up'), findsNothing);
    });

    testWidgets('"Fill in the form again" gives an empty form', (tester) async {
      await openSignup(tester);
      await fillValid(tester);
      await submit(tester);
      await tester.tap(find.byKey(const ValueKey('signup-again')));
      await tester.pumpAndSettle();

      final name = tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('signup-name')),
          matching: find.byType(EditableText),
        ),
      );
      expect(name.controller.text, isEmpty);
      expect(find.text('Enter your full name.'), findsNothing);
    });

    testWidgets('the password can be shown and hidden', (tester) async {
      await openSignup(tester);
      EditableText password() => tester.widget<EditableText>(
        find.descendant(
          of: find.byKey(const ValueKey('signup-password')),
          matching: find.byType(EditableText),
        ),
      );
      expect(password().obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(password().obscureText, isFalse);
    });

    testWidgets('a short password is caught with a clear reason', (
      tester,
    ) async {
      await openSignup(tester);
      await fillValid(tester);
      await type(tester, 'password', 'short');
      await type(tester, 'confirm', 'short');
      await submit(tester);
      expect(find.text('Use at least 8 characters.'), findsOneWidget);
      expect(find.byKey(const ValueKey('signup-done')), findsNothing);
    });

    testWidgets('the hostel list is grouped and the group names are not '
        'choices', (tester) async {
      await openSignup(tester);
      final field = find.byKey(const ValueKey('signup-hostel'));
      await tester.scrollUntilVisible(field, 200, scrollable: pageScroll);
      await tester.tap(field);
      await tester.pumpAndSettle();

      expect(find.text("Men's hostels"), findsOneWidget);
      expect(find.text("Women's hostels"), findsOneWidget);
      await tester.tap(find.text("Women's hostels"));
      await tester.pumpAndSettle();
      // Still open: a group name can't be chosen.
      expect(find.text('LH 1'), findsWidgets);
      await tester.tap(find.text('LH 1').last);
      await tester.pumpAndSettle();
      expect(find.text("Women's hostels"), findsNothing);
      expect(find.text('LH 1'), findsOneWidget);
    });

    testWidgets('screen readers hear each hostel with its group, and the '
        'group names are not offered as choices', (tester) async {
      await openSignup(tester);
      final handle = tester.ensureSemantics();
      final field = find.byKey(const ValueKey('signup-hostel'));
      await tester.scrollUntilVisible(field, 200, scrollable: pageScroll);
      await tester.tap(field);
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel("LH 3, women's hostel"), findsOneWidget);
      expect(find.bySemanticsLabel("CB, men's hostel"), findsOneWidget);
      expect(find.bySemanticsLabel("Women's hostels"), findsNothing);
      handle.dispose();
    });

    testWidgets('the password hint is shown in full on a small phone', (
      tester,
    ) async {
      await openSignup(tester, width: 360);
      final hint = find.textContaining('At least 8 characters');
      await tester.scrollUntilVisible(hint, 200, scrollable: pageScroll);
      final paragraph = tester.renderObject<RenderParagraph>(
        find.descendant(of: hint, matching: find.byType(RichText)),
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'hint was cut off');
    });

    testWidgets('no gender question is asked', (tester) async {
      await openSignup(tester);
      expect(find.textContaining('Gender'), findsNothing);
    });

    testWidgets('"Fill in the form again" also clears the hostel', (
      tester,
    ) async {
      await openSignup(tester);
      await fillValid(tester);
      await submit(tester);
      await tester.tap(find.byKey(const ValueKey('signup-again')));
      await tester.pumpAndSettle();
      expect(find.text('LH 2'), findsNothing);
    });

    for (final width in const [1280.0, 360.0]) {
      testWidgets('no layout overflow at ${width}px with every error shown', (
        tester,
      ) async {
        await openSignup(tester, width: width);
        await submit(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
