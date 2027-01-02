import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/hangout.dart';
import '../models/hangout_draft.dart';
import '../models/vibe.dart';
import 'hangouts_notifier.dart';
import 'providers.dart';

// These providers hold no data of their own. Each works its answer out from
// the one list in hangoutsProvider, so they can never be out of date.

final feedProvider = Provider<List<Hangout>>((ref) {
  final hangouts = ref.watch(hangoutsProvider).value ?? const [];
  return feedOf(hangouts, ref.watch(nowProvider));
});

/// The kind of plan the student wants to see, or null for everything.
final feedFilterProvider = NotifierProvider<FeedFilter, Vibe?>(FeedFilter.new);

class FeedFilter extends Notifier<Vibe?> {
  @override
  Vibe? build() => null;

  void show(Vibe? vibe) => state = vibe;
}

final filteredFeedProvider = Provider<List<Hangout>>(
  (ref) => filterFeed(ref.watch(feedProvider), ref.watch(feedFilterProvider)),
);

final plansProvider = Provider<List<Hangout>>((ref) {
  final hangouts = ref.watch(hangoutsProvider).value ?? const [];
  return plansOf(
    hangouts,
    ref.watch(currentStudentProvider),
    ref.watch(nowProvider),
  );
});

final historyProvider = Provider<List<Hangout>>((ref) {
  final hangouts = ref.watch(hangoutsProvider).value ?? const [];
  return historyOf(
    hangouts,
    ref.watch(currentStudentProvider),
    ref.watch(nowProvider),
  );
});

final popularPlacesProvider = Provider<List<String>>((ref) {
  return popularPlacesOf(ref.watch(hangoutsProvider).value ?? const []);
});

/// How long your plan stays on screen after it starts, so that a student who
/// is running late can still check where to go.
const latecomerWindow = Duration(minutes: 30);

/// The order of the feed. Change this one function to rank it differently.
int compareForFeed(Hangout a, Hangout b) => a.startsAt.compareTo(b.startsAt);

/// Hangouts that start within the next few hours.
List<Hangout> feedOf(List<Hangout> hangouts, DateTime now) {
  final end = now.add(feedWindow);
  return hangouts
      .where(
        (h) => !h.calledOff && !h.hasStarted(now) && !h.startsAt.isAfter(end),
      )
      .toList()
    ..sort(compareForFeed);
}

/// Only the plans of one kind, or all of them when [vibe] is null.
List<Hangout> filterFeed(List<Hangout> feed, Vibe? vibe) => vibe == null
    ? feed
    : feed.where((hangout) => hangout.vibe == vibe).toList();

/// What [me] is going to, including anything that started a moment ago.
List<Hangout> plansOf(List<Hangout> hangouts, Student me, DateTime now) {
  final cutoff = now.subtract(latecomerWindow);
  return hangouts
      .where((h) => h.isGoing(me) && !h.calledOff && h.startsAt.isAfter(cutoff))
      .toList()
    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
}

/// What [me] went to, hosted or called off, newest first. A plan moves here
/// at the moment it leaves [plansOf].
List<Hangout> historyOf(List<Hangout> hangouts, Student me, DateTime now) {
  final cutoff = now.subtract(latecomerWindow);
  return hangouts
      .where(
        (h) => h.isGoing(me) && (h.calledOff || !h.startsAt.isAfter(cutoff)),
      )
      .toList()
    ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
}

/// Two plans this close together probably can't both happen.
const clashWindow = Duration(minutes: 30);

/// The plan in [plans] that starts around the same time, or null.
Hangout? clashWith(
  DateTime startsAt,
  List<Hangout> plans, {
  String? ignoreId,
}) => plans
    .where(
      (plan) =>
          plan.id != ignoreId &&
          plan.startsAt.difference(startsAt).abs() <= clashWindow,
    )
    .firstOrNull;

/// A line for each person who joined a hangout that [me] is hosting.
List<String> newGuests(List<Hangout> before, List<Hangout> after, Student me) {
  final earlier = {for (final hangout in before) hangout.id: hangout};
  return [
    for (final hangout in after)
      if (hangout.host == me)
        for (final student in hangout.going)
          if (!(earlier[hangout.id]?.isGoing(student) ?? true))
            '${student.name} joined ${hangout.title}',
  ];
}

/// The places used most over the past week, offered as shortcuts.
List<String> popularPlacesOf(List<Hangout> hangouts, {int limit = 5}) {
  final uses = <String, int>{};
  for (final hangout in hangouts) {
    uses[hangout.place] = (uses[hangout.place] ?? 0) + 1;
  }
  final places = uses.keys.toList()
    ..sort((a, b) {
      final byUse = uses[b]!.compareTo(uses[a]!);
      return byUse != 0 ? byUse : a.compareTo(b);
    });
  return places.take(limit).toList();
}
