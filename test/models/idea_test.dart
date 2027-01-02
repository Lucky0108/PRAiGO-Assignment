import 'package:campus_hangouts/models/idea.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('counts down to a plan as people show interest', () {
    final catan = idea(needed: 3, interested: [priya]);
    expect(catan.stillNeeded, 2);
    expect(catan.isReady, isFalse);

    final ready = catan.withInterest(me).withInterest(arjun);
    expect(ready.stillNeeded, 0);
    expect(ready.isReady, isTrue);
  });

  test('the same person only counts once', () {
    final catan = idea(interested: [priya]).withInterest(me).withInterest(me);
    expect(catan.interested, [priya, me]);
  });

  test('more people than needed never gives a negative number', () {
    final catan = idea(needed: 2, interested: [priya, arjun, me]);
    expect(catan.stillNeeded, 0);
  });

  test('passing takes your interest back, and showing interest undoes it', () {
    final passed = idea(interested: [priya, me]).withPass(me);
    expect(passed.isInterested(me), isFalse);
    expect(passed.hasPassed(me), isTrue);
    expect(passed.withInterest(me).hasPassed(me), isFalse);
  });

  test('can go back to having no answer from you', () {
    final catan = idea(interested: [priya]);
    for (final answered in [catan.withInterest(me), catan.withPass(me)]) {
      final cleared = answered.withoutAnswer(me);
      expect(cleared.isInterested(me), isFalse);
      expect(cleared.hasPassed(me), isFalse);
      expect(cleared.isInterested(priya), isTrue);
    }
  });

  test('a title is needed', () {
    expect(Idea.titleError('  '), isNotNull);
    expect(Idea.titleError('Catan night'), isNull);
    expect(Idea.titleError('a' * 61), isNotNull);
  });

  test('survives being turned into JSON and back', () {
    final catan = idea(interested: [priya]).withPass(me);
    expect(Idea.fromJson(catan.toJson()).toJson(), catan.toJson());
    expect(Idea.fromJson(catan.toJson()).hasPassed(me), isTrue);
  });
}
