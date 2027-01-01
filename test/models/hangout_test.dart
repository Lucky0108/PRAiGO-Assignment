import 'package:campus_hangouts/models/hangout.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  group('spots left', () {
    test('counts the host as one of the people', () {
      expect(hangout(maxPeople: 4, going: [priya]).spotsLeft, 3);
    });

    test('goes down by one when someone joins and back up when they leave', () {
      final before = hangout(maxPeople: 4, going: [priya]);
      final joined = before.withStudent(me);

      expect(joined.spotsLeft, 2);
      expect(joined.withoutStudent(me).spotsLeft, 3);
    });
  });

  group('joining', () {
    test('is allowed when there is a spot and it has not started', () {
      expect(hangout().joinBlock(me, now), isNull);
    });

    test('is allowed for the very last spot', () {
      final oneLeft = hangout(maxPeople: 3, going: [priya, arjun]);
      expect(oneLeft.joinBlock(me, now), isNull);
    });

    test('is blocked when the hangout is full', () {
      final full = hangout(maxPeople: 2, going: [priya, arjun]);
      expect(full.joinBlock(me, now), JoinBlock.full);
    });

    test('is blocked from the moment it starts', () {
      final starting = hangout(startsIn: Duration.zero);
      expect(starting.joinBlock(me, now), JoinBlock.started);
    });

    test('is blocked when you are already going', () {
      final joined = hangout(going: [priya, me]);
      expect(joined.joinBlock(me, now), JoinBlock.alreadyGoing);
    });

    test('says "already going" rather than "full" to someone who is in', () {
      final full = hangout(maxPeople: 2, going: [priya, me]);
      expect(full.joinBlock(me, now), JoinBlock.alreadyGoing);
    });
  });

  group('leaving', () {
    test('is allowed for a guest before it starts', () {
      expect(hangout(going: [priya, me]).leaveBlock(me, now), isNull);
    });

    test('is blocked for the host, who has to cancel instead', () {
      expect(hangout(going: [me]).leaveBlock(me, now), LeaveBlock.host);
    });

    test('is blocked once it has started', () {
      final started = hangout(startsIn: Duration.zero, going: [priya, me]);
      expect(started.leaveBlock(me, now), LeaveBlock.started);
    });

    test('is blocked for someone who never joined', () {
      expect(hangout().leaveBlock(me, now), LeaveBlock.notGoing);
    });
  });

  test('survives being turned into JSON and back', () {
    final original = Hangout(
      id: 'chai',
      title: 'Chai break',
      place: 'Main Canteen',
      findUs: 'Table by the window',
      startsAt: now,
      maxPeople: 4,
      going: const [priya, me],
    );

    final copy = Hangout.fromJson(original.toJson());

    expect(copy.toJson(), original.toJson());
    expect(copy.startsAt, now);
    expect(copy.host, priya);
    expect(copy.isGoing(me), isTrue);
  });
}
