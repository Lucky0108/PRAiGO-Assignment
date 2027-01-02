import 'package:campus_hangouts/models/hangout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  Future<void> openDetails(WidgetTester tester, String title) async {
    await tapOn(tester, find.text(title));
  }

  testWidgets('shows the time and who is going, and lets you join', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(
        going: const [
          Student(id: 'priya', name: 'Priya', details: 'Design, 3rd year'),
          arjun,
        ],
      ),
    ]);
    await openDetails(tester, 'Chai break');

    expect(find.text('4:20 PM'), findsOneWidget);
    expect(find.text('Priya'), findsOneWidget);
    expect(find.text('Design, 3rd year'), findsOneWidget);
    expect(find.text('Arjun'), findsOneWidget);
    expect(find.text('Host'), findsOneWidget);

    await tapOn(tester, find.text('Join'));
    expect(find.text('You'), findsWidgets);
    expect(find.text('Leave'), findsOneWidget);
  });

  testWidgets('the host can edit, and everyone who joined stays', (
    tester,
  ) async {
    await openApp(tester, [
      hangout(title: 'Chai', going: [me, priya]),
    ]);
    await tapOn(tester, find.text('Manage'));
    await tapOn(tester, find.text('Edit'));

    await tester.enterText(
      find.widgetWithText(TextField, 'Main Canteen'),
      'Coffee Kiosk',
    );
    await tapOn(tester, find.text('Save changes'));

    expect(find.textContaining('Coffee Kiosk'), findsOneWidget);
    expect(find.text('Priya'), findsOneWidget);
  });

  testWidgets('the host can call it off, after confirming', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai', going: [me]),
      hangout(id: 'other', title: 'Frisbee', going: [arjun]),
    ]);
    await tapOn(tester, find.text('Manage'));

    await tapOn(tester, find.text('Call it off'));
    await tapOn(tester, find.text('Keep it'));
    expect(find.text('Edit'), findsOneWidget);

    await tapOn(tester, find.text('Call it off'));
    await tapOn(tester, find.text('Yes, call it off'));
    expect(find.text('Manage'), findsNothing);
    expect(find.text('Chai'), findsNothing);
  });

  testWidgets('a guest has no edit button', (tester) async {
    await openApp(tester, [
      hangout(going: [priya, me]),
    ]);
    await openDetails(tester, 'Chai break');
    expect(find.text('Edit'), findsNothing);
    expect(find.text('Call it off'), findsNothing);
  });

  testWidgets('nothing overflows with large text', (tester) async {
    await openApp(tester, [
      hangout(title: 'Chai', going: [me, priya]),
    ], textScale: 2);
    await tapOn(tester, find.text('Manage'));
    expect(tester.takeException(), isNull);
  });
}
