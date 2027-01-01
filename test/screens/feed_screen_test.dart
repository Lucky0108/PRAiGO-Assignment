import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  testWidgets('a card shows the title, place, start time and spots left', (
    tester,
  ) async {
    await openApp(tester, [hangout(maxPeople: 4)]);

    expect(find.text('Chai break'), findsOneWidget);
    expect(find.textContaining('Main Canteen'), findsOneWidget);
    expect(find.text('in 20 min'), findsOneWidget);
    expect(find.text('4:20 PM'), findsOneWidget);
    expect(find.text('3 of 4 spots left'), findsOneWidget);
  });

  testWidgets('joining updates the spots and adds it to your plans', (
    tester,
  ) async {
    await openApp(tester, [hangout(maxPeople: 4)]);
    expect(find.text("You're going"), findsNothing);

    await tester.tap(find.text('Join'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 4 spots left'), findsOneWidget);
    expect(find.text("You're going"), findsOneWidget);
    expect(find.text('Leave'), findsOneWidget);
    expect(find.text('Join'), findsNothing);
  });

  testWidgets('leaving gives the spot back, and Undo takes it again', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(maxPeople: 4, going: [priya, me]),
    ]);

    await tester.tap(find.text('Leave'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 4 spots left'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 4 spots left'), findsOneWidget);
  });

  testWidgets('a full hangout has a button that does nothing', (tester) async {
    await openApp(tester, [
      hangout(maxPeople: 2, going: [priya, arjun]),
    ]);

    expect(find.text('No spots left'), findsOneWidget);
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Full'),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('explains itself if the hangout started before you tapped', (
    tester,
  ) async {
    var clock = now;
    await openApp(tester, [hangout()], clock: () => clock);
    clock = now.add(const Duration(minutes: 20));

    await tester.tap(find.text('Join'));
    await tester.pump();

    expect(find.text('This one has already started'), findsOneWidget);
  });

  testWidgets('the host can cancel, after confirming', (tester) async {
    await openApp(tester, [
      hangout(going: [me]),
      hangout(id: 'other', title: 'Frisbee', going: [arjun]),
    ]);
    expect(find.text('Leave'), findsNothing);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Chai break'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Call it off'));
    await tester.pumpAndSettle();
    expect(find.text('Chai break'), findsNothing);
  });

  testWidgets('a filter narrows the feed to one kind of plan', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai break'),
      hangout(id: 'frisbee', title: 'Frisbee'),
    ]);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Sport'));
    await tester.pumpAndSettle();
    expect(find.text('Chai break'), findsNothing);
    expect(find.text('Frisbee'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();
    expect(find.text('Chai break'), findsOneWidget);
  });

  testWidgets('tapping a card shows who is going', (tester) async {
    await openApp(tester, [
      hangout(going: [priya, arjun]),
    ]);

    await tester.tap(find.text('Chai break'));
    await tester.pumpAndSettle();

    expect(find.text("Who's going"), findsOneWidget);
    expect(find.text('Priya'), findsOneWidget);
    expect(find.text('Arjun'), findsOneWidget);
    expect(find.text('Host'), findsOneWidget);
  });

  testWidgets('nothing overflows with long words and large text', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(
        title: 'Finishing the operating systems assignment before midnight',
        place: 'Block C Reading Room, second floor',
        going: [priya, arjun, meera],
      ),
      hangout(id: 'mine', going: [me]),
    ], textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
