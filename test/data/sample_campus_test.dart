import 'package:campus_hangouts/data/sample_campus.dart';
import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/models/hangout_draft.dart';
import 'package:campus_hangouts/state/feed.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  const campus = SampleCampus();

  bool upcoming(Hangout h, DateTime at) => h.startsAt.isAfter(at);

  // Whoever opens the app, at any hour, should see a believable campus.
  for (var hour = 0; hour < 24; hour++) {
    test('at $hour:10 there is a week of history and plenty coming up', () {
      final at = DateTime(2027, 1, 15, hour, 10);
      final all = campus.firstWeek(at, me);
      final next = all.where((h) => upcoming(h, at)).toList();
      final past = all.where((h) => !upcoming(h, at)).toList();

      expect(next.length, greaterThanOrEqualTo(4));
      expect(
        next.every((h) => h.startsAt.difference(at) <= feedWindow),
        isTrue,
      );
      expect(next.any((h) => h.spotsLeft == 0), isTrue, reason: 'one full');
      expect(next.any((h) => h.spotsLeft == 1), isTrue, reason: 'one nearly');
      expect(next.map((h) => h.title).toSet(), hasLength(next.length));

      final daysWithHangouts = past.map((h) => h.startsAt.day).toSet();
      expect(daysWithHangouts.length, greaterThanOrEqualTo(7));

      expect(all.map((h) => h.id).toSet(), hasLength(all.length));
      for (final h in all) {
        expect(h.spotsLeft, greaterThanOrEqualTo(0), reason: h.title);
        expect(h.going.toSet(), hasLength(h.going.length), reason: h.title);
      }
    });
  }

  test('your own week has things you joined and things you hosted', () {
    final past = campus.firstWeek(now, me).where((h) => h.hasStarted(now));
    final mine = past.where((h) => h.isGoing(me));
    expect(mine.length, greaterThanOrEqualTo(4));
    expect(mine.where((h) => h.host == me), isNotEmpty);
  });

  group('catching up', () {
    test('changes nothing when the campus is already busy', () {
      final busy = campus.firstWeek(now, me);
      expect(campus.catchUp(busy, me, now), same(busy));
    });

    test('the feed never runs dry, at any hour of the day', () {
      var all = campus.firstWeek(now, me);
      for (var minutes = 0; minutes <= 24 * 60; minutes += 15) {
        final at = now.add(Duration(minutes: minutes));
        all = campus.catchUp(all, me, at);
        expect(feedOf(all, at).length, greaterThanOrEqualTo(4), reason: '$at');
        expect(all.map((h) => h.id).toSet(), hasLength(all.length));
      }
    });

    test('fills in the days you were away, without signing you up', () {
      final later = now.add(const Duration(days: 10));
      final result = campus.catchUp(campus.firstWeek(now, me), me, later);

      final recent = result.where(
        (h) =>
            h.hasStarted(later) &&
            h.startsAt.isAfter(later.subtract(const Duration(days: 7))),
      );
      expect(recent.length, greaterThan(30));
      expect(recent.where((h) => h.isGoing(me)), isEmpty);
    });

    test('never forgets what you went to, but drops old ones of others', () {
      final mine = hangout(
        id: 'mine',
        startsIn: const Duration(days: -60),
        going: [priya, me],
      );
      final theirs = hangout(id: 'theirs', startsIn: const Duration(days: -8));
      final result = campus.catchUp([mine, theirs], me, now);
      expect(result, contains(mine));
      expect(result, isNot(contains(theirs)));
    });
  });

  group('other students', () {
    List<Hangout> play(List<Hangout> all, int steps) {
      for (var step = 0; step < steps; step++) {
        all = campus.nextMove(all, me, now, step);
      }
      return all;
    }

    test('join a hangout you host, until it is full', () {
      final mine = hangout(id: 'mine', maxPeople: 3, going: [me]);
      expect(play([mine], 1).single.going, hasLength(2));
      final full = play([mine], 40).single;
      expect(full.spotsLeft, 0);
      expect(full.host, me);
      expect(full.going.toSet(), hasLength(3));
    });

    test('never move you, never remove a host and never overfill', () {
      final all = play(campus.firstWeek(now, me), 400);
      final before = campus.firstWeek(now, me);
      for (final (i, h) in all.indexed) {
        expect(h.isGoing(me), before[i].isGoing(me), reason: h.title);
        expect(h.host, before[i].host);
        expect(h.spotsLeft, greaterThanOrEqualTo(0));
        expect(h.going.toSet(), hasLength(h.going.length));
      }
    });

    test('both join and leave, so spots open up as well as fill', () {
      var all = campus.firstWeek(now, me);
      var joined = 0, left = 0;
      int people() => all.fold(0, (sum, h) => sum + h.going.length);
      for (var step = 0; step < 40; step++) {
        final before = people();
        all = campus.nextMove(all, me, now, step);
        if (people() > before) joined++;
        if (people() < before) left++;
      }
      expect(joined, greaterThan(3));
      expect(left, greaterThan(3));
    });

    test('leave started and called-off hangouts alone', () {
      final started = hangout(startsIn: Duration.zero, going: [me]);
      final off = hangout(id: 'off', going: [me]).copyWith(calledOff: true);
      final all = [started, off];
      expect(play(all, 10), all);
    });
  });
}
