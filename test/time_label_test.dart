import 'package:campus_hangouts/widgets/time_label.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  String label(Duration startsIn) => startLabel(now.add(startsIn), now);

  test('counts down in words a student would use', () {
    expect(label(const Duration(minutes: 20)), 'in 20 min');
    expect(label(const Duration(minutes: 60)), 'in 1 h');
    expect(label(const Duration(minutes: 95)), 'in 1 h 35 min');
  });

  test('rounds up, so it never says "in 0 min"', () {
    expect(label(const Duration(seconds: 10)), 'in 1 min');
  });

  test('says how long ago something started', () {
    expect(label(Duration.zero), 'just started');
    expect(label(const Duration(minutes: -5)), 'started 5 min ago');
  });
}
