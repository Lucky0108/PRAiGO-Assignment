import 'package:campus_hangouts/data/sample_hangouts.dart';
import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/models/hangout_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  bool upcoming(Hangout h, DateTime at) => h.startsAt.isAfter(at);

  // Whoever opens the app, at any hour, should see a believable campus.
  for (var hour = 0; hour < 24; hour++) {
    test('at $hour:10 there is a week of history and plenty coming up', () {
      final at = DateTime(2027, 1, 15, hour, 10);
      final all = sampleWeek(at, me);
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

  group('keeping the campus busy', () {
    test('changes nothing while others still have plans coming up', () {
      final saved = [hangout()];
      expect(keepCampusBusy(saved, me, now), same(saved));
    });

    test('adds new hangouts when the app is opened a day later', () {
      final tomorrow = now.add(const Duration(days: 1));
      final result = keepCampusBusy([hangout()], me, tomorrow);

      expect(result.where((h) => upcoming(h, tomorrow)), isNotEmpty);
      expect(result.any((h) => h.id == 'chai'), isTrue, reason: 'history');
    });

    test('never signs you up for something you did not join', () {
      final result = keepCampusBusy([], me, now);
      expect(result.where((h) => h.isGoing(me)), isEmpty);
    });

    test('keeps your own upcoming hangout when topping up', () {
      final mine = hangout(id: 'mine', going: [me]);
      final result = keepCampusBusy([mine], me, now);
      expect(result, contains(mine));
      expect(result.length, greaterThan(1));
    });

    test('drops hangouts from more than a week ago', () {
      final old = hangout(id: 'old', startsIn: const Duration(days: -8));
      final result = keepCampusBusy([old], me, now);
      expect(result.any((h) => h.id == 'old'), isFalse);
    });
  });
}
