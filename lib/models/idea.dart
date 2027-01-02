import 'dart:math';

import 'hangout.dart';
import 'hangout_draft.dart';
import 'vibe.dart';

/// Something a student would like to do, before it has a time or a place.
///
/// Once enough people are interested, anyone among them can turn it into a
/// [Hangout]. Like a hangout, an idea never changes in place.
class Idea {
  const Idea({
    required this.id,
    required this.title,
    required this.needed,
    required this.interested,
    this.passed = const [],
  });

  factory Idea.fromJson(Map<String, dynamic> json) => Idea(
    id: json['id'] as String,
    title: json['title'] as String,
    needed: json['needed'] as int,
    interested: _students(json['interested']),
    passed: _students(json['passed']),
  );

  final String id;
  final String title;

  /// How many people it takes before this is worth planning.
  final int needed;

  final List<Student> interested;

  /// Who said no, so that they aren't asked again.
  final List<Student> passed;

  Vibe get vibe => vibeOf(title);

  int get stillNeeded => max(0, needed - interested.length);

  bool get isReady => stillNeeded == 0;

  bool isInterested(Student student) => interested.contains(student);

  bool hasPassed(Student student) => passed.contains(student);

  Idea withInterest(Student student) =>
      withoutAnswer(student)
          ._copy(interested: [...interested.without(student), student]);

  Idea withPass(Student student) =>
      withoutAnswer(student)
          ._copy(passed: [...passed.without(student), student]);

  Idea withoutAnswer(Student student) => _copy(
    interested: interested.without(student),
    passed: passed.without(student),
  );

  Idea _copy({List<Student>? interested, List<Student>? passed}) => Idea(
    id: id,
    title: title,
    needed: needed,
    interested: interested ?? this.interested,
    passed: passed ?? this.passed,
  );

  static String? titleError(String text) {
    if (text.trim().isEmpty) return 'Say what you feel like doing';
    if (text.trim().length > maxTitleLength) return 'Keep it shorter';
    return null;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'needed': needed,
    'interested': [for (final student in interested) student.toJson()],
    'passed': [for (final student in passed) student.toJson()],
  };

  static List<Student> _students(Object? json) => [
    for (final student in json as List)
      Student.fromJson(student as Map<String, dynamic>),
  ];
}

extension on List<Student> {
  List<Student> without(Student student) => [
    for (final other in this)
      if (other != student) other,
  ];
}
