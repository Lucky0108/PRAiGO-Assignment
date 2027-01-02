import 'dart:math';

import 'vibe.dart';

/// How far ahead the feed looks. New hangouts must start inside it too, so
/// whatever a student creates always shows up in the feed.
const feedWindow = Duration(hours: 6);

const minPeople = 2;
const maxPeopleLimit = 30;
const maxTitleLength = 60;

/// What a student has typed into the create form, and the rules for it.
///
/// Each rule returns the message to show, or null when the value is fine. The
/// form and the notifier both use these, so they always agree.
class HangoutDraft {
  const HangoutDraft({
    required this.title,
    required this.place,
    required this.startsAt,
    required this.maxPeople,
    this.findUs = '',
    this.chosenVibe,
    this.alreadyGoing = 1,
  });

  final String title;
  final String place;
  final String findUs;
  final DateTime startsAt;
  final int maxPeople;

  /// The kind the student picked, or null to go by the title.
  final Vibe? chosenVibe;

  /// How many people are in already. Just the host for a new hangout.
  final int alreadyGoing;

  Vibe get vibe => chosenVibe ?? vibeOf(title);

  /// An edit can't make the group smaller than the people who have joined.
  int get fewestPeople => max(minPeople, alreadyGoing);

  String? get titleError {
    if (title.trim().isEmpty) return 'Say what the plan is';
    if (title.trim().length > maxTitleLength) return 'Keep it shorter';
    return null;
  }

  String? get placeError => place.trim().isEmpty ? 'Say where to meet' : null;

  String? startError(DateTime now) {
    if (!startsAt.isAfter(now)) return 'That time has passed. Pick a later one';
    if (startsAt.isAfter(now.add(feedWindow))) {
      return 'Pick a time in the next ${feedWindow.inHours} hours';
    }
    return null;
  }

  bool isValid(DateTime now) =>
      titleError == null &&
      placeError == null &&
      startError(now) == null &&
      maxPeople >= fewestPeople &&
      maxPeople <= maxPeopleLimit;
}

/// The next moment the clock shows [hour]:[minute], today or tomorrow.
DateTime nextTimeAt(int hour, int minute, DateTime now) {
  final today = DateTime(now.year, now.month, now.day, hour, minute);
  if (today.isAfter(now)) return today;
  return DateTime(now.year, now.month, now.day + 1, hour, minute);
}
