import 'package:campus_hangouts/widgets/hangout_card.dart';
import 'package:campus_hangouts/widgets/poster.dart';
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

  /// Scrolls the feed until the card with [title] is on screen.
  Future<void> scrollToCard(WidgetTester tester, String title) =>
      tester.scrollUntilVisible(
        find.descendant(
          of: find.byType(HangoutCard),
          matching: find.text(title),
        ),
        200,
        scrollable: find.byType(Scrollable).first,
      );

  testWidgets('a new hangout appears in the feed with you as host', (
    tester,
  ) async {
    await openApp(tester, [other]);
    await openForm(tester);

    await tester.enterText(
      find.widgetWithText(TextField, "What's the plan?"),
      'Chai break',
    );
    await tester.ensureVisible(find.byType(ActionChip));
    await tester.tap(find.byType(ActionChip));
    await tester.ensureVisible(find.byTooltip('More people'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More people'));
    await submit(tester);

    await scrollToCard(tester, 'Chai break');
    await tester.pumpAndSettle();
    expect(find.text("You're hosting"), findsOneWidget);
    expect(find.text('4 of 5 spots left'), findsOneWidget);
  });

  testWidgets('the poster at the top fills in as you type', (tester) async {
    await openApp(tester, [other]);
    await openForm(tester);
    expect(find.text('Your plan'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, "What's the plan?"),
      'Football',
    );
    await tester.pump();

    expect(find.text('Your plan'), findsNothing);
    expect(
      find.descendant(of: find.byType(Poster), matching: find.text('Football')),
      findsOneWidget,
    );
  });

  testWidgets('a new hangout shows even if the feed was filtered', (
    tester,
  ) async {
    await openApp(tester, [other]);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Sport'));
    await tester.pumpAndSettle();
    await openForm(tester);
    await tester.enterText(
      find.widgetWithText(TextField, "What's the plan?"),
      'Chai break',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Where?'), 'Canteen');
    await submit(tester);

    await scrollToCard(tester, 'Chai break');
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
