import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/models/hangout_draft.dart';
import 'package:campus_hangouts/models/vibe.dart';
import 'package:campus_hangouts/state/feed.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  const minute = Duration(minutes: 1);
  List<String> ids(List<Hangout> hangouts) => [for (final h in hangouts) h.id];

  group('the feed', () {
    test('shows the soonest first', () {
      final feed = feedOf([
        hangout(id: 'later', startsIn: minute * 90),
        hangout(id: 'soon', startsIn: minute * 10),
      ], now);
      expect(ids(feed), ['soon', 'later']);
    });

    test('leaves out what has started or is too far away', () {
      final feed = feedOf([
        hangout(id: 'started', startsIn: Duration.zero),
        hangout(id: 'edge', startsIn: feedWindow),
        hangout(id: 'tooFar', startsIn: feedWindow + minute),
      ], now);
      expect(ids(feed), ['edge']);
    });

    test('still shows full hangouts, since a spot may open up', () {
      final full = hangout(maxPeople: 2, going: [priya, arjun]);
      expect(ids(feedOf([full], now)), ['chai']);
    });
  });

  group('filtering the feed', () {
    final feed = [
      hangout(id: 'food', title: 'Chai break'),
      hangout(id: 'sport', title: 'Frisbee'),
    ];

    test('no filter shows everything', () {
      expect(ids(filterFeed(feed, null)), ['food', 'sport']);
    });

    test('a filter shows only that kind of plan', () {
      expect(ids(filterFeed(feed, Vibe.sport)), ['sport']);
    });
  });

  group('your plans', () {
    test('has only hangouts you are in, soonest first', () {
      final plans = plansOf(
        [
          hangout(id: 'b', startsIn: minute * 60, going: [me]),
          hangout(id: 'a', startsIn: minute * 20, going: [priya, me]),
          hangout(id: 'notMine'),
        ],
        me,
        now,
      );
      expect(ids(plans), ['a', 'b']);
    });

    test('keeps a plan for 30 minutes after it starts, for latecomers', () {
      final plans = plansOf(
        [
          hangout(id: 'recent', startsIn: minute * -29, going: [me]),
          hangout(id: 'over', startsIn: minute * -30, going: [me]),
        ],
        me,
        now,
      );
      expect(ids(plans), ['recent']);
    });
  });

  test('a hangout that was called off leaves the feed and your plans', () {
    final off = hangout(going: [me, priya]).copyWith(calledOff: true);
    expect(feedOf([off], now), isEmpty);
    expect(plansOf([off], me, now), isEmpty);
  });

  group('history', () {
    test('has what you went to or hosted, newest first', () {
      final history = historyOf(
        [
          hangout(id: 'old', startsIn: minute * -3000, going: [me]),
          hangout(id: 'recent', startsIn: minute * -60, going: [priya, me]),
          hangout(id: 'notMine', startsIn: minute * -60),
          hangout(id: 'upcoming', going: [me]),
        ],
        me,
        now,
      );
      expect(ids(history), ['recent', 'old']);
    });

    test('picks up a plan exactly when it leaves your plans', () {
      final justOver = hangout(startsIn: minute * -30, going: [me]);
      expect(plansOf([justOver], me, now), isEmpty);
      expect(ids(historyOf([justOver], me, now)), ['chai']);
    });

    test('keeps one that was called off, even before its start time', () {
      final off = hangout(going: [me]).copyWith(calledOff: true);
      expect(ids(historyOf([off], me, now)), ['chai']);
    });
  });

  group('clashes', () {
    final chai = hangout(id: 'chai', going: [priya, me]);

    test('finds a plan of yours that starts within 30 minutes', () {
      final football = hangout(id: 'football', startsIn: minute * 50);
      expect(clashWith(football.startsAt, [chai])?.id, 'chai');
    });

    test('is fine with plans further apart', () {
      final later = hangout(id: 'later', startsIn: minute * 51);
      expect(clashWith(later.startsAt, [chai]), isNull);
    });

    test('a hangout never clashes with itself', () {
      expect(clashWith(chai.startsAt, [chai], ignoreId: 'chai'), isNull);
    });
  });

  test('spots who just joined a hangout you host', () {
    final before = [
      hangout(id: 'mine', title: 'Chai', going: [me]),
      hangout(id: 'theirs', going: [priya]),
    ];
    final after = [
      hangout(id: 'mine', title: 'Chai', going: [me, arjun]),
      hangout(id: 'theirs', going: [priya, meera]),
    ];
    expect(newGuests(before, after, me), ['Arjun joined Chai']);
    expect(newGuests(after, after, me), isEmpty);
  });

  test('popular places are the most used ones, busiest first', () {
    final places = popularPlacesOf([
      hangout(id: '1', place: 'Library'),
      hangout(id: '2', place: 'Canteen'),
      hangout(id: '3', place: 'Canteen'),
      hangout(id: '4', place: 'Track'),
    ], limit: 2);
    expect(places, ['Canteen', 'Library']);
  });
}
