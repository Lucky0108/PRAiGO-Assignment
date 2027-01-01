import '../models/hangout.dart';

/// Sample data for one campus that has been using the app for a week.
///
/// Everything is placed around the current time, so the feed looks alive
/// whenever the app is opened. Nothing is random, which keeps it testable.
List<Hangout> sampleWeek(DateTime now, Student me) => [
  ..._pastWeek(now, me),
  ..._comingUp(now, alreadyJoinedBy: me),
];

/// Stands in for other students posting new plans.
///
/// Returns [saved] untouched while someone else has a hangout coming up.
/// Otherwise it adds a new set and drops anything older than a week.
List<Hangout> keepCampusBusy(List<Hangout> saved, Student me, DateTime now) {
  final othersHavePlans = saved.any(
    (hangout) => !hangout.hasStarted(now) && hangout.host != me,
  );
  if (othersHavePlans) return saved;

  final weekAgo = now.subtract(const Duration(days: 7));
  return [
    ...saved.where((hangout) => hangout.startsAt.isAfter(weekAgo)),
    ..._comingUp(now),
  ];
}

typedef _Activity = ({String title, String place, String findUs, int max});

const _morning = <_Activity>[
  (
    title: 'Poha and chai',
    place: 'Main Canteen',
    findUs: 'Long table near the juice counter',
    max: 5,
  ),
  (
    title: 'Badminton doubles',
    place: 'Sports Complex',
    findUs: 'Court 2, bring a racket',
    max: 4,
  ),
  (
    title: 'Quiet study, phones away',
    place: 'Central Library',
    findUs: 'First floor, by the window',
    max: 6,
  ),
  (
    title: 'Coffee and lab reports',
    place: 'Coffee Kiosk',
    findUs: 'Steps outside',
    max: 4,
  ),
  (
    title: 'Morning run, easy pace',
    place: 'Athletics Track',
    findUs: 'Starting line',
    max: 8,
  ),
  (
    title: 'DSA practice',
    place: 'Block C Reading Room',
    findUs: 'Whiteboard corner',
    max: 5,
  ),
  (
    title: 'Sketching outdoors',
    place: 'Library Lawn',
    findUs: 'Under the big neem tree',
    max: 6,
  ),
  (
    title: 'Table tennis, winner stays',
    place: 'Student Centre',
    findUs: 'Ground floor',
    max: 6,
  ),
];

const _afternoon = <_Activity>[
  (
    title: 'Chai break',
    place: 'Main Canteen',
    findUs: 'Table by the window',
    max: 5,
  ),
  (
    title: 'Maths problem set together',
    place: 'Central Library',
    findUs: 'Group room 3',
    max: 6,
  ),
  (
    title: 'Half-court basketball',
    place: 'Sports Complex',
    findUs: 'Outdoor court',
    max: 6,
  ),
  (
    title: 'Momos run',
    place: 'North Gate',
    findUs: 'Next to the cycle stand',
    max: 4,
  ),
  (
    title: 'Frisbee, beginners welcome',
    place: 'Library Lawn',
    findUs: 'Look for the orange disc',
    max: 10,
  ),
  (
    title: 'Mock interviews',
    place: 'Block C Reading Room',
    findUs: 'Back row',
    max: 4,
  ),
  (
    title: 'Guitar and singing',
    place: 'Amphitheatre',
    findUs: 'Top steps',
    max: 8,
  ),
  (
    title: 'Chess over coffee',
    place: 'Coffee Kiosk',
    findUs: 'I have the board',
    max: 4,
  ),
];

const _evening = <_Activity>[
  (
    title: 'Evening chai',
    place: 'Main Canteen',
    findUs: 'Outside tables',
    max: 6,
  ),
  (
    title: '5-a-side football',
    place: 'Football Ground',
    findUs: 'Goal nearest the hostel',
    max: 10,
  ),
  (
    title: 'Finish the OS assignment',
    place: 'Central Library',
    findUs: 'Group room 1',
    max: 5,
  ),
  (
    title: 'Dinner, anyone?',
    place: 'North Gate',
    findUs: 'By the dosa stall',
    max: 6,
  ),
  (
    title: 'Board games',
    place: 'Student Centre',
    findUs: 'First floor lounge',
    max: 6,
  ),
  (
    title: 'Walk around campus',
    place: 'Library Lawn',
    findUs: 'Main steps',
    max: 5,
  ),
  (
    title: 'Open mic practice',
    place: 'Amphitheatre',
    findUs: 'Stage left',
    max: 8,
  ),
  (
    title: 'Badminton after dinner',
    place: 'Sports Complex',
    findUs: 'Court 1',
    max: 4,
  ),
];

const _night = <_Activity>[
  (title: 'Maggi run', place: 'Night Canteen', findUs: 'Front counter', max: 5),
  (
    title: 'Late study group',
    place: 'Block C Reading Room',
    findUs: 'Near the charging points',
    max: 6,
  ),
  (
    title: 'Carrom',
    place: 'Hostel 4 Common Room',
    findUs: 'Corner table',
    max: 4,
  ),
  (
    title: 'Movie on the projector',
    place: 'Hostel 4 Common Room',
    findUs: 'Bring a pillow',
    max: 12,
  ),
  (
    title: 'Stargazing',
    place: 'Library Lawn',
    findUs: 'Away from the lamps',
    max: 8,
  ),
  (
    title: 'Ludo tournament',
    place: 'Student Centre',
    findUs: 'First floor lounge',
    max: 6,
  ),
];

List<_Activity> _activitiesAt(DateTime time) => switch (time.hour) {
  >= 6 && < 12 => _morning,
  >= 12 && < 17 => _afternoon,
  >= 17 && < 22 => _evening,
  _ => _night,
};

const _students = [
  Student(id: 'priya', name: 'Priya'),
  Student(id: 'arjun', name: 'Arjun'),
  Student(id: 'meera', name: 'Meera'),
  Student(id: 'kabir', name: 'Kabir'),
  Student(id: 'ananya', name: 'Ananya'),
  Student(id: 'rohan', name: 'Rohan'),
  Student(id: 'zoya', name: 'Zoya'),
  Student(id: 'dev', name: 'Dev'),
  Student(id: 'ishita', name: 'Ishita'),
  Student(id: 'farhan', name: 'Farhan'),
  Student(id: 'neha', name: 'Neha'),
  Student(id: 'tenzin', name: 'Tenzin'),
  Student(id: 'sara', name: 'Sara'),
];

/// Upcoming hangouts: minutes from now, and how many spots are still open.
const _upcomingSlots = [
  (minutes: 10, spotsLeft: 1),
  (minutes: 20, spotsLeft: 2),
  (minutes: 35, spotsLeft: 0),
  (minutes: 60, spotsLeft: 3),
  (minutes: 100, spotsLeft: 2),
  (minutes: 150, spotsLeft: 1),
  (minutes: 210, spotsLeft: 4),
  (minutes: 300, spotsLeft: 3),
];

List<Hangout> _comingUp(DateTime now, {Student? alreadyJoinedBy}) {
  // People pick times like 4:15, not 4:13.
  final base = now.add(Duration(minutes: (5 - now.minute % 5) % 5));
  final from = DateTime(
    base.year,
    base.month,
    base.day,
    base.hour,
    base.minute,
  );

  final used = <_Activity>{};
  final result = <Hangout>[];
  for (final (index, slot) in _upcomingSlots.indexed) {
    final startsAt = from.add(Duration(minutes: slot.minutes));
    final unused = _activitiesAt(startsAt).where((a) => !used.contains(a));
    if (unused.isEmpty) continue;
    final activity = unused.first;
    used.add(activity);
    result.add(
      _hangout(
        activity,
        startsAt: startsAt,
        people: activity.max - slot.spotsLeft,
        firstStudent: index * 3,
        guest: index == 1 ? alreadyJoinedBy : null,
      ),
    );
  }
  return result;
}

List<Hangout> _pastWeek(DateTime now, Student me) {
  const hours = [8, 11, 13, 16, 18, 20, 22];
  final result = <Hangout>[];
  for (var day = 1; day <= 7; day++) {
    for (final (index, hour) in hours.indexed) {
      final startsAt = DateTime(now.year, now.month, now.day - day, hour, 15);
      final activities = _activitiesAt(startsAt);
      final pick = day * 3 + index;
      final activity = activities[pick % activities.length];
      result.add(
        _hangout(
          activity,
          startsAt: startsAt,
          people: activity.max - pick % 3,
          firstStudent: pick,
          guest: pick % 9 == 0 ? me : null,
        ),
      );
    }
  }
  return result;
}

Hangout _hangout(
  _Activity activity, {
  required DateTime startsAt,
  required int people,
  required int firstStudent,
  Student? guest,
}) {
  final count = people.clamp(1, activity.max);
  final students = [
    for (var i = 0; i < count; i++)
      _students[(firstStudent + i) % _students.length],
  ];
  // The guest takes someone's place, so the number of people stays the same.
  if (guest != null && students.length > 1) students.last = guest;

  return Hangout(
    id: 'sample-${startsAt.millisecondsSinceEpoch}-${activity.title}',
    title: activity.title,
    place: activity.place,
    findUs: activity.findUs,
    startsAt: startsAt,
    maxPeople: activity.max,
    going: students,
  );
}
