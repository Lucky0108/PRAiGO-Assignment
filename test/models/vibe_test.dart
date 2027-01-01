import 'package:campus_hangouts/data/sample_hangouts.dart';
import 'package:campus_hangouts/models/vibe.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  test('reads the kind of plan from its title', () {
    expect(vibeOf('Chai break'), Vibe.food);
    expect(vibeOf('5-a-side football'), Vibe.sport);
    expect(vibeOf('Finish the OS assignment'), Vibe.study);
    expect(vibeOf('Board games'), Vibe.chill);
  });

  test('picks the main point when a title mentions two things', () {
    expect(vibeOf('Chess over coffee'), Vibe.chill);
    expect(vibeOf('Coffee and lab reports'), Vibe.study);
    expect(vibeOf('Badminton after dinner'), Vibe.sport);
    expect(vibeOf('Momos run'), Vibe.food);
  });

  test('ignores capitals and only matches whole words', () {
    expect(vibeOf('CHAI?'), Vibe.food);
    expect(vibeOf('Team meetup'), Vibe.other, reason: 'not "tea"');
  });

  test('anything it does not recognise still gets a look', () {
    expect(vibeOf(''), Vibe.other);
    expect(vibeOf('Surprise!'), Vibe.other);
  });

  test('recognises every plan in the sample week', () {
    for (final hangout in sampleWeek(now, me)) {
      expect(vibeOf(hangout.title), isNot(Vibe.other), reason: hangout.title);
    }
  });
}
