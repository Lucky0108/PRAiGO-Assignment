import 'dart:async';

import 'package:campus_hangouts/data/hangout_store.dart';
import 'package:campus_hangouts/data/idea_store.dart';
import 'package:campus_hangouts/data/profile_store.dart';
import 'package:campus_hangouts/data/sample_campus.dart';
import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/models/idea.dart';
import 'package:campus_hangouts/models/profile.dart';

/// A fixed "now" so no test depends on the real clock.
final now = DateTime(2027, 1, 15, 16);

const me = Student(id: 'me', name: 'You');
const priya = Student(id: 'priya', name: 'Priya');
const arjun = Student(id: 'arjun', name: 'Arjun');
const meera = Student(id: 'meera', name: 'Meera');

Hangout hangout({
  String id = 'chai',
  String title = 'Chai break',
  String place = 'Main Canteen',
  Duration startsIn = const Duration(minutes: 20),
  int maxPeople = 4,
  List<Student> going = const [priya],
}) {
  return Hangout(
    id: id,
    title: title,
    place: place,
    startsAt: now.add(startsIn),
    maxPeople: maxPeople,
    going: going,
  );
}

Idea idea({
  String id = 'idea',
  String title = 'Catan night',
  int needed = 4,
  List<Student> interested = const [priya],
}) => Idea(id: id, title: title, needed: needed, interested: interested);

/// Keeps hangouts in memory and can pretend that saving is slow.
class FakeStore implements HangoutStore {
  FakeStore(this.saved);

  List<Hangout>? saved;
  int saveCount = 0;
  bool holdSaves = false;
  bool failSaves = false;

  @override
  Future<List<Hangout>?> load() async => saved;

  @override
  Future<void> save(List<Hangout> hangouts) async {
    if (holdSaves) await Completer<void>().future;
    if (failSaves) throw Exception('disk full');
    saved = hangouts;
    saveCount++;
  }
}

/// A campus where nobody else does anything, so a test sees only its own data.
class QuietCampus extends SampleCampus {
  const QuietCampus();

  @override
  List<Hangout> catchUp(List<Hangout> all, Student me, DateTime now) => all;

  @override
  List<Hangout> nextMove(
    List<Hangout> all,
    Student me,
    DateTime now,
    int step,
  ) => all;

  @override
  List<Idea> nextIdeaMove(List<Idea> all, Student me, int step) => all;
}

class FakeIdeaStore implements IdeaStore {
  FakeIdeaStore([this.saved = const []]);

  List<Idea>? saved;

  @override
  Future<List<Idea>?> load() async => saved;

  @override
  Future<void> save(List<Idea> ideas) async => saved = ideas;
}

class FakeProfileStore implements ProfileStore {
  FakeProfileStore([this.saved]);

  Profile? saved;

  @override
  Future<Profile?> load() async => saved;

  @override
  Future<void> save(Profile profile) async => saved = profile;
}
