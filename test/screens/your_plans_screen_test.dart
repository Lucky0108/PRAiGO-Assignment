import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  const day = Duration(days: 1);

  Future<void> openMine(WidgetTester tester) async {
    await tapOn(tester, find.text('My hangouts'));
  }

  testWidgets('has what is coming up and what you went to', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai', going: [priya, me]),
      hangout(id: 'past', title: 'Football', startsIn: -day, going: [me]),
      hangout(id: 'not', title: 'Chess', startsIn: -day),
    ]);
    await openMine(tester);

    expect(find.text('Coming up'), findsOneWidget);
    expect(find.text('Chai'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Football'), findsOneWidget);
    expect(find.text('You hosted'), findsOneWidget);
    expect(find.text('Chess'), findsNothing);
  });

  testWidgets('shows one you called off as called off', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai', going: [me]).copyWith(calledOff: true),
    ]);
    await openMine(tester);
    expect(find.text('Called off'), findsOneWidget);
  });

  testWidgets('"Again" opens the form filled in, with a new time', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(title: 'Chai', startsIn: -day, maxPeople: 7, going: [priya, me]),
    ]);
    await openMine(tester);
    await tapOn(tester, find.text('Again'));

    expect(find.widgetWithText(TextField, 'Chai'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Main Canteen'), findsOneWidget);
    expect(find.text('4:30 PM'), findsOneWidget);

    await tapOn(tester, find.text('Post hangout'));
    expect(find.text('Coming up'), findsOneWidget);
  });

  testWidgets('says what to do when there is nothing yet', (tester) async {
    await openApp(tester, [hangout()]);
    await openMine(tester);
    expect(find.text('Nothing here yet'), findsOneWidget);
  });
}
