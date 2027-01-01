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
