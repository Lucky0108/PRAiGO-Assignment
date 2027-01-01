import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  final other = hangout(id: 'other', title: 'Frisbee', place: 'Library Lawn');

  Future<void> openForm(WidgetTester tester) async {
    await tester.tap(find.text('Start a hangout'));
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Post hangout'));
    await tester.tap(find.text('Post hangout'));
    await tester.pumpAndSettle();
  }

  testWidgets('a new hangout appears in the feed with you as host', (
    tester,
  ) async {
    await openApp(tester, [other]);
    await openForm(tester);

    await tester.enterText(
      find.widgetWithText(TextField, "What's the plan?"),
      'Chai break',
    );
    await tester.tap(find.widgetWithText(ActionChip, 'Library Lawn'));
    await tester.tap(find.byTooltip('More people'));
    await submit(tester);

    expect(find.text('Chai break'), findsWidgets);
    expect(find.text("You're hosting"), findsOneWidget);
    expect(find.text('4 of 5 spots left'), findsOneWidget);
  });

  testWidgets('an empty form says what is missing and stays open', (
    tester,
  ) async {
    await openApp(tester, [other]);
    await openForm(tester);
    await submit(tester);

    expect(find.text('Say what the plan is'), findsOneWidget);
    expect(find.text('Say where to meet'), findsOneWidget);
    expect(find.text('Post hangout'), findsOneWidget);
  });

  testWidgets('says so if the start time passes while the form is open', (
    tester,
  ) async {
    var clock = now;
    final later = hangout(id: 'later', startsIn: const Duration(hours: 5));
    await openApp(tester, [later], clock: () => clock);
    await openForm(tester);
    await tester.enterText(
      find.widgetWithText(TextField, "What's the plan?"),
      'Chai',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Where?'), 'Canteen');

    clock = now.add(const Duration(hours: 1));
    await submit(tester);

    expect(find.textContaining('That time has passed'), findsOneWidget);
  });

  testWidgets('nothing overflows with large text', (tester) async {
    await openApp(tester, [other], textScale: 2);
    await openForm(tester);
    expect(tester.takeException(), isNull);
  });
}
