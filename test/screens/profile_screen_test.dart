import 'package:campus_hangouts/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  Future<void> openProfile(WidgetTester tester) async {
    await tapOn(tester, find.text('Profile'));
  }

  Future<void> fill(WidgetTester tester, String label, String text) async {
    final field = find.widgetWithText(TextField, label);
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
    // The page scrolls to keep the cursor in view. Let that finish first.
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tapOn(tester, find.text('Save profile'));
  }

  testWidgets('saves what you enter', (tester) async {
    final profiles = FakeProfileStore();
    await openApp(tester, [hangout()], profiles: profiles);
    await openProfile(tester);

    await fill(tester, 'Name', ' Lakshay ');
    await fill(tester, 'University or college', 'IIT Delhi');
    await fill(tester, 'Age', '21');
    await tapOn(tester, find.text('Man'));
    await fill(tester, 'Class or course', 'CSE');
    await tapOn(tester, find.text('3rd year'));
    await save(tester);

    expect(profiles.saved!.name, 'Lakshay');
    expect(profiles.saved!.university, 'IIT Delhi');
    expect(profiles.saved!.age, 21);
    expect(profiles.saved!.gender, 'Man');
    expect(profiles.saved!.course, 'CSE');
    expect(profiles.saved!.year, '3rd year');
  });

  testWidgets('suggests universities as you type, and takes any other', (
    tester,
  ) async {
    final profiles = FakeProfileStore();
    await openApp(tester, [hangout()], profiles: profiles);
    await openProfile(tester);
    await fill(tester, 'Name', 'Lakshay');

    await fill(tester, 'University or college', 'delhi univ');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delhi University').last);
    await save(tester);
    expect(profiles.saved!.university, 'Delhi University');
    expect(find.text('Saved'), findsOneWidget);

    await fill(tester, 'University or college', 'My Local College');
    await save(tester);
    expect(profiles.saved!.university, 'My Local College');
  });

  testWidgets('your university shows above the feed', (tester) async {
    await openApp(
      tester,
      [hangout()],
      profiles: FakeProfileStore(
        const Profile(name: 'Lakshay', university: 'IIT Delhi'),
      ),
    );
    expect(find.text('IIT Delhi'), findsWidgets);
  });

  testWidgets('without one, the feed leads you to add it', (tester) async {
    await openApp(tester, [hangout()]);
    await tapOn(tester, find.text('Add your university'));
    expect(find.text('Save profile'), findsOneWidget);
  });

  testWidgets('needs a name and a sensible age', (tester) async {
    final profiles = FakeProfileStore();
    await openApp(tester, [hangout()], profiles: profiles);
    await openProfile(tester);
    await fill(tester, 'Age', '5');
    await save(tester);

    expect(find.textContaining('Add your name'), findsWidgets);
    expect(find.text('Enter an age from 16 to 99'), findsOneWidget);
    expect(profiles.saved, isNull);
  });

  testWidgets('a saved profile is there to edit, with your numbers', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(startsIn: const Duration(days: -1), going: [priya, me]),
      hangout(id: 'b', startsIn: const Duration(days: -2), going: [me]),
    ], profiles: FakeProfileStore(const Profile(name: 'Lakshay', age: 21)));
    await openProfile(tester);

    expect(find.widgetWithText(TextField, 'Lakshay'), findsOneWidget);
    expect(find.widgetWithText(TextField, '21'), findsOneWidget);
    expect(find.text('1 joined, 1 hosted'), findsOneWidget);
  });

  testWidgets('your name shows in hangouts you joined before adding it', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(going: [priya, me]),
    ], profiles: FakeProfileStore(const Profile(name: 'Lakshay')));
    await tapOn(tester, find.text('Chai break'));
    expect(find.text('Lakshay (you)'), findsOneWidget);
  });

  testWidgets('nothing overflows with large text', (tester) async {
    await openApp(tester, [hangout()], textScale: 2);
    await openProfile(tester);
    expect(tester.takeException(), isNull);
  });
}
