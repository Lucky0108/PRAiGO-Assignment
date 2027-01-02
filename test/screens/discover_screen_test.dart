import 'package:campus_hangouts/data/sample_campus.dart';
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

    await tapOn(tester, find.text('Join'));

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

    await tapOn(tester, find.text('Leave'));
    expect(find.text('3 of 4 spots left'), findsOneWidget);

    await tapOn(tester, find.text('Undo'));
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

  testWidgets('asks first when it clashes with a plan of yours', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(going: [priya, me]),
      hangout(id: 'frisbee', title: 'Frisbee', maxPeople: 5),
    ]);

    Future<void> tapJoin() async {
      await tapOn(tester, find.text('Join'));
    }

    await tapJoin();
    expect(find.textContaining('Chai break'), findsWidgets);
    await tapOn(tester, find.text('Not now'));
    expect(find.text('4 of 5 spots left'), findsOneWidget);

    await tapJoin();
    await tapOn(tester, find.text('Join both'));
    expect(find.text('3 of 5 spots left'), findsOneWidget);
  });

  testWidgets('says so when a plan is tomorrow', (tester) async {
    final late = DateTime(2027, 1, 15, 23, 30);
    await openApp(tester, [
      hangout(startsIn: late.difference(now) + const Duration(hours: 1)),
    ], clock: () => late);
    expect(find.text('Tomorrow, 12:30 AM'), findsOneWidget);
  });

  testWidgets('a plan with no known kind can still be filtered', (
    tester,
  ) async {
    await openApp(tester, [hangout(title: 'Surprise')]);
    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Other'));
    expect(find.text('Surprise'), findsOneWidget);
  });

  testWidgets('warns when the phone could not save, and can try again', (
    tester,
  ) async {
    final store = FakeStore([hangout()])..failSaves = true;
    await openApp(tester, [], store: store);
    await tapOn(tester, find.text('Join'));
    expect(find.textContaining("couldn't be saved"), findsOneWidget);

    store.failSaves = false;
    await tapOn(tester, find.text('Try again'));
    expect(find.textContaining("couldn't be saved"), findsNothing);
  });

  testWidgets('tells the host when someone joins', (tester) async {
    await openApp(tester, [
      hangout(title: 'My chai', going: [me]),
    ], campus: const SampleCampus());
    await tester.pump(const Duration(seconds: 16));
    await tester.pump();
    expect(find.textContaining('joined My chai'), findsOneWidget);
  });

  testWidgets('a filter narrows the feed to one kind of plan', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai break'),
      hangout(id: 'frisbee', title: 'Frisbee'),
    ]);

    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Sport'));
    expect(find.text('Chai break'), findsNothing);
    expect(find.text('Frisbee'), findsOneWidget);

    await tapOn(tester, find.widgetWithText(ChoiceChip, 'All'));
    expect(find.text('Chai break'), findsOneWidget);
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
