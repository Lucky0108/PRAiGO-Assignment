import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../widgets_helper.dart';

void main() {
  final catan = idea(id: 'catan', needed: 3, interested: [priya]);
  final run = idea(id: 'run', title: 'Sunrise run', interested: [arjun]);

  Future<void> openIdeas(
    WidgetTester tester,
    FakeIdeaStore ideas, {
    double textScale = 1,
  }) async {
    await openApp(tester, [hangout()], ideas: ideas, textScale: textScale);
    await tapOn(tester, find.text('Ideas'));
  }

  testWidgets('tapping Interested keeps the idea and shows the next one', (
    tester,
  ) async {
    final store = FakeIdeaStore([catan, run]);
    await openIdeas(tester, store);
    expect(find.text('Catan night'), findsOneWidget);
    expect(find.text('1 of 3 in'), findsOneWidget);

    await tapOn(tester, find.text('Interested'));

    expect(store.saved!.first.isInterested(me), isTrue);
    expect(find.text('You like these'), findsOneWidget);
    expect(find.text('2 of 3 in'), findsOneWidget);
    expect(find.text('Sunrise run'), findsOneWidget);
  });

  testWidgets('swiping right is interested and swiping left is a pass', (
    tester,
  ) async {
    final store = FakeIdeaStore([catan, run]);
    await openIdeas(tester, store);

    await tester.drag(find.text('Catan night'), const Offset(220, 0));
    await tester.pumpAndSettle();
    expect(store.saved![0].isInterested(me), isTrue);

    await tester.drag(find.text('Sunrise run'), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(store.saved![1].hasPassed(me), isTrue);
  });

  testWidgets('a small drag springs back and answers nothing', (tester) async {
    final store = FakeIdeaStore([catan, run]);
    await openIdeas(tester, store);
    await tester.timedDrag(
      find.text('Catan night'),
      const Offset(50, 0),
      const Duration(seconds: 1),
    );
    await tester.pumpAndSettle();
    expect(store.saved![0].isInterested(me), isFalse);
    expect(store.saved![0].hasPassed(me), isFalse);
  });

  testWidgets('Undo brings the last idea back', (tester) async {
    final store = FakeIdeaStore([catan, run]);
    await openIdeas(tester, store);
    await tapOn(tester, find.text('Pass'));
    await tapOn(tester, find.text('Undo'));
    expect(store.saved!.first.hasPassed(me), isFalse);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('at the end of the deck, passed ideas can come back', (
    tester,
  ) async {
    await openIdeas(tester, FakeIdeaStore([catan]));
    await tapOn(tester, find.text('Pass'));
    expect(find.text("That's every idea"), findsOneWidget);
    await tapOn(tester, find.text('See the ones I passed'));
    expect(find.text('Catan night'), findsOneWidget);
  });

  testWidgets('popping an idea puts it on your list', (tester) async {
    final store = FakeIdeaStore([catan]);
    await openIdeas(tester, store);
    await tapOn(tester, find.byTooltip('Pop an idea'));

    await tapOn(tester, find.text('Pop it'));
    expect(find.text('Say what you feel like doing'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, 'Kite flying');
    await tapOn(tester, find.text('Pop it'));
    expect(find.text('Kite flying'), findsOneWidget);
    expect(find.text('1 of 4 in'), findsOneWidget);
  });

  testWidgets('a ready idea becomes a plan, with its title filled in', (
    tester,
  ) async {
    final store = FakeIdeaStore([
      idea(needed: 2, interested: [priya, me]),
    ]);
    await openIdeas(tester, store);
    await tapOn(tester, find.text('Make it a plan'));

    expect(find.widgetWithText(TextField, 'Catan night'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'Where?'), 'Lounge');
    await tapOn(tester, find.text('Post plan'));

    expect(store.saved, isEmpty);
    expect(find.text("You're going"), findsOneWidget);
    expect(find.textContaining('Catan night'), findsWidgets);
  });

  testWidgets('leaving the form without posting keeps the idea', (
    tester,
  ) async {
    final store = FakeIdeaStore([
      idea(needed: 2, interested: [priya, me]),
    ]);
    await openIdeas(tester, store);
    await tapOn(tester, find.text('Make it a plan'));
    await tapOn(tester, find.byType(BackButton));
    expect(find.text('Make it a plan'), findsOneWidget);
  });

  testWidgets('says so when your answer is the one that was missing', (
    tester,
  ) async {
    await openIdeas(
      tester,
      FakeIdeaStore([
        idea(needed: 2, interested: [priya]),
      ]),
    );
    await tapOn(tester, find.text('Interested'));
    expect(find.text('Catan night has enough people'), findsOneWidget);
    await tapOn(tester, find.text('Plan it'));
    expect(find.widgetWithText(TextField, 'Catan night'), findsOneWidget);
  });

  testWidgets('nothing overflows with large text', (tester) async {
    await openIdeas(
      tester,
      FakeIdeaStore([
        idea(title: 'Finish the operating systems assignment before midnight'),
        idea(id: 'b', needed: 2, interested: [priya, me]),
      ]),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
