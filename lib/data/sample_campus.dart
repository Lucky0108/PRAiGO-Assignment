import '../models/hangout.dart';
import '../models/idea.dart';
import 'sample_activities.dart';

/// Stands in for everyone else on campus, because there is no backend yet.
///
/// Nothing here is random, so the same moment always gives the same campus and
/// the tests can rely on it. With a real server, this class goes away.
class SampleCampus {
  const SampleCampus();

  /// New plans are posted when fewer than this many are coming up.
  static const _fewestUpcoming = 6;
  static const _mostUpcoming = 8;
  static const _historyDays = 7;

  /// What the app starts with: a week of hangouts, and some coming up.
  List<Hangout> firstWeek(DateTime now, Student me) => [
    for (var day = _historyDays; day >= 1; day--) ..._pastDay(now, day, me: me),
    ..._comingUp(now, const [], guest: me),
  ];

  /// Brings the campus up to date after time has passed: new plans, any days
  /// the student was away, and no clutter from long ago.
  ///
  /// Returns [all] itself when there is nothing to do.
  List<Hangout> catchUp(List<Hangout> all, Student me, DateTime now) {
    final weekAgo = DateTime(now.year, now.month, now.day - _historyDays);
    final kept = all
        .where((h) => h.isGoing(me) || !h.startsAt.isBefore(weekAgo))
        .toList();

    final daysWithPlans = {
      for (final hangout in kept)
        if (hangout.host != me) _dateOf(hangout.startsAt),
    };
    final missedDays = [
      for (var day = _historyDays; day >= 1; day--)
        if (!daysWithPlans.contains(
          DateTime(now.year, now.month, now.day - day),
        ))
          ..._pastDay(now, day),
    ];

    final upcoming = kept.where((h) => _isOpen(h, now)).toList();
    final fromOthers = upcoming.where((h) => h.host != me).length;
    final newPlans = fromOthers < _fewestUpcoming
        ? _comingUp(now, upcoming)
        : const <Hangout>[];

    final nothingToDo =
        kept.length == all.length && missedDays.isEmpty && newPlans.isEmpty;
    return nothingToDo ? all : [...kept, ...missedDays, ...newPlans];
  }

  /// One small thing another student does. Call it again with the next [step].
  ///
  /// Steps repeat in fours: someone joins you, someone joins another hangout,
  /// someone joins you, someone drops out of another hangout.
  List<Hangout> nextMove(
    List<Hangout> all,
    Student me,
    DateTime now,
    int step,
  ) {
    final open = all.where((h) => _isOpen(h, now));
    final mine = open.where((h) => h.host == me && h.spotsLeft > 0).toList();
    // The last spot is left for the student, so there's always one to take.
    final joinable = open
        .where((h) => h.host != me && h.spotsLeft > 1)
        .toList();
    final leavable = open
        .where((h) => h.host != me && h.going.skip(1).any((s) => s != me))
        .toList();

    final options = switch (step % 4) {
      0 || 2 => mine,
      1 => joinable,
      _ => leavable,
    };
    if (options.isEmpty) return all;
    final hangout = options[(step ~/ 4) % options.length];

    final Hangout changed;
    if (step % 4 == 3) {
      final guest = hangout.going.skip(1).lastWhere((s) => s != me);
      changed = hangout.withoutStudent(guest);
    } else {
      final newcomers = students.where((s) => !hangout.isGoing(s)).toList();
      if (newcomers.isEmpty) return all;
      changed = hangout.withStudent(newcomers[step % newcomers.length]);
    }
    return [
      for (final other in all)
        if (other.id == changed.id) changed else other,
    ];
  }

  /// Things people feel like doing but haven't planned yet.
  List<Idea> firstIdeas() => [
    for (final (index, idea) in sampleIdeas.indexed)
      Idea(
        id: 'sample-idea-$index',
        title: idea.title,
        needed: idea.needed,
        interested: [
          for (var i = 0; i < idea.interested; i++)
            students[(index * 2 + i) % students.length],
        ],
      ),
  ];

  /// Another student shows interest in something, mostly in what you like.
  ///
  /// Ideas you haven't answered are left one person short, so that your answer
  /// can be the one that makes it happen.
  List<Idea> nextIdeaMove(List<Idea> all, Student me, int step) {
    final yours = all.where((i) => i.isInterested(me) && !i.isReady).toList();
    final others = all
        .where((i) => !i.isInterested(me) && i.stillNeeded > 1)
        .toList();
    final options = step.isEven ? yours : others;
    if (options.isEmpty) return all;
    final idea = options[(step ~/ 2) % options.length];
    final newcomers = students.where((s) => !idea.isInterested(s)).toList();
    if (newcomers.isEmpty) return all;
    final changed = idea.withInterest(newcomers[step % newcomers.length]);
    return [
      for (final other in all)
        if (other.id == idea.id) changed else other,
    ];
  }

  static bool _isOpen(Hangout hangout, DateTime now) =>
      !hangout.hasStarted(now) && !hangout.calledOff;
}

DateTime _dateOf(DateTime time) => DateTime(time.year, time.month, time.day);

/// Upcoming hangouts: minutes from now, and how many spots are still open.
const _slots = [
  (minutes: 10, spotsLeft: 1),
  (minutes: 20, spotsLeft: 2),
  (minutes: 35, spotsLeft: 0),
  (minutes: 60, spotsLeft: 3),
  (minutes: 100, spotsLeft: 2),
  (minutes: 150, spotsLeft: 1),
  (minutes: 210, spotsLeft: 4),
  (minutes: 300, spotsLeft: 3),
];

/// New plans that fit around what is already [upcoming].
List<Hangout> _comingUp(
  DateTime now,
  List<Hangout> upcoming, {
  Student? guest,
}) {
  // People pick times like 4:15, not 4:13.
  final base = now.add(Duration(minutes: (5 - now.minute % 5) % 5));
  final from = DateTime(
    base.year,
    base.month,
    base.day,
    base.hour,
    base.minute,
  );

  // With plans already on the feed, new ones are posted a little ahead.
  final slots = upcoming.isEmpty ? _slots : _slots.skip(2);
  final titles = {for (final hangout in upcoming) hangout.title};
  final result = <Hangout>[];
  for (final (index, slot) in slots.indexed) {
    if (upcoming.length + result.length >= SampleCampus._mostUpcoming) break;
    final startsAt = from.add(Duration(minutes: slot.minutes));
    final crowded = upcoming.any(
      (h) => h.startsAt.difference(startsAt).inMinutes.abs() < 10,
    );
    final unused = activitiesAt(startsAt)
        .where((activity) => !titles.contains(activity.title));
    if (crowded || unused.isEmpty) continue;

    final activity = unused.first;
    titles.add(activity.title);
    result.add(
      _hangout(
        activity,
        startsAt: startsAt,
        people: activity.max - slot.spotsLeft,
        // Different people each hour, so refills don't look copied.
        firstStudent: index * 3 + startsAt.hour,
        guest: index == 1 ? guest : null,
      ),
    );
  }
  return result;
}

/// Everything that happened [daysAgo]. With [me], some of it includes you.
List<Hangout> _pastDay(DateTime now, int daysAgo, {Student? me}) {
  const hours = [8, 11, 13, 16, 18, 20, 22];
  final date = DateTime.utc(now.year, now.month, now.day - daysAgo);
  final dayNumber = date.difference(DateTime.utc(2020)).inDays;
  return [
    for (final (index, hour) in hours.indexed)
      () {
        final startsAt = DateTime(date.year, date.month, date.day, hour, 15);
        final activities = activitiesAt(startsAt);
        final pick = dayNumber * 3 + index;
        final activity = activities[pick % activities.length];
        return _hangout(
          activity,
          startsAt: startsAt,
          people: activity.max - pick % 3,
          firstStudent: pick,
          host: pick % 16 == 5 ? me : null,
          guest: pick % 5 == 0 ? me : null,
        );
      }(),
  ];
}

Hangout _hangout(
  Activity activity, {
  required DateTime startsAt,
  required int people,
  required int firstStudent,
  Student? host,
  Student? guest,
}) {
  final count = people.clamp(1, activity.max);
  final going = [
    for (var i = 0; i < count; i++)
      students[(firstStudent + i) % students.length],
  ];
  // You take someone's place, so the number of people stays the same.
  if (host != null) {
    going.first = host;
  } else if (guest != null && going.length > 1) {
    going.last = guest;
  }

  return Hangout(
    id: 'sample-${startsAt.millisecondsSinceEpoch}-${activity.title}',
    title: activity.title,
    place: activity.place,
    findUs: activity.findUs,
    startsAt: startsAt,
    maxPeople: activity.max,
    going: going,
  );
}
