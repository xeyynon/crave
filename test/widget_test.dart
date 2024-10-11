import 'package:flutter_test/flutter_test.dart';

import 'package:crave/app/app.dart';

void main() {
  testWidgets('app opens on the home screen with the logo and headline',
      (tester) async {
    await tester.pumpWidget(const CraveApp());

    expect(find.bySemanticsLabel('Crave logo'), findsOneWidget);
    expect(find.text('Your campus food, delivered by peers'), findsOneWidget);
  });
}
