import 'package:campus_hangouts/models/hangout_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

HangoutDraft draft({
  String title = 'Chai break',
  String place = 'Main Canteen',
  Duration startsIn = const Duration(minutes: 30),
  int maxPeople = 4,
}) => HangoutDraft(
  title: title,
  place: place,
  startsAt: now.add(startsIn),
  maxPeople: maxPeople,
);

void main() {
  test('a complete draft is valid', () {
    expect(draft().isValid(now), isTrue);
  });

  test('a title or place made only of spaces is rejected', () {
    expect(draft(title: '   ').titleError, isNotNull);
    expect(draft(place: '   ').placeError, isNotNull);
    expect(draft(title: '   ').isValid(now), isFalse);
    expect(draft(place: '   ').isValid(now), isFalse);
  });

  test('a start time that has passed is rejected', () {
    expect(draft(startsIn: Duration.zero).startError(now), isNotNull);
    expect(draft(startsIn: Duration.zero).isValid(now), isFalse);
  });

  test('a start time must be inside the feed window', () {
    expect(draft(startsIn: feedWindow).startError(now), isNull);
    final tooLate = draft(startsIn: feedWindow + const Duration(minutes: 1));
    expect(tooLate.startError(now), isNotNull);
  });

  test('the group must be between 2 and 30 people', () {
    expect(draft(maxPeople: 1).isValid(now), isFalse);
    expect(draft(maxPeople: 2).isValid(now), isTrue);
    expect(draft(maxPeople: 30).isValid(now), isTrue);
    expect(draft(maxPeople: 31).isValid(now), isFalse);
  });

  test('an edit cannot make the group smaller than who is already in', () {
    final full = hangout(maxPeople: 4, going: [me, priya, arjun]);
    HangoutDraft shrinkTo(int people) => HangoutDraft(
      title: full.title,
      place: full.place,
      startsAt: full.startsAt,
      maxPeople: people,
      alreadyGoing: full.going.length,
    );
    expect(shrinkTo(2).isValid(now), isFalse);
    expect(shrinkTo(3).isValid(now), isTrue);
  });

  group('a picked clock time', () {
    test('means today when it is still to come', () {
      expect(nextTimeAt(17, 30, now), DateTime(2027, 1, 15, 17, 30));
    });

    test('means tomorrow when it has passed, so 00:30 works at 23:00', () {
      final lateEvening = DateTime(2027, 1, 15, 23);
      expect(nextTimeAt(0, 30, lateEvening), DateTime(2027, 1, 16, 0, 30));
    });
  });
}
