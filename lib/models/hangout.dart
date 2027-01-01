/// Someone on campus.
class Student {
  const Student({required this.id, required this.name});

  factory Student.fromJson(Map<String, dynamic> json) =>
      Student(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  /// Two records with the same id are the same person, even if one was loaded
  /// from storage and the other was created in code.
  @override
  bool operator ==(Object other) => other is Student && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Why a student can't join a hangout.
enum JoinBlock { full, started, alreadyGoing }

/// Why a student can't leave a hangout.
enum LeaveBlock { host, started, notGoing }

/// A plan that other students can join.
///
/// A hangout never changes in place. Joining or leaving makes a new copy,
/// which is how Riverpod knows that the screen needs to redraw.
class Hangout {
  const Hangout({
    required this.id,
    required this.title,
    required this.place,
    required this.startsAt,
    required this.maxPeople,
    required this.going,
    this.findUs = '',
  });

  factory Hangout.fromJson(Map<String, dynamic> json) => Hangout(
    id: json['id'] as String,
    title: json['title'] as String,
    place: json['place'] as String,
    findUs: json['findUs'] as String,
    startsAt: DateTime.parse(json['startsAt'] as String),
    maxPeople: json['maxPeople'] as int,
    going: [
      for (final student in json['going'] as List)
        Student.fromJson(student as Map<String, dynamic>),
    ],
  );

  final String id;
  final String title;
  final String place;

  /// How to spot the group at the place, such as "table by the window".
  final String findUs;

  final DateTime startsAt;

  /// The most people who can come, including the host.
  final int maxPeople;

  /// Everyone who is coming. The host is always first.
  final List<Student> going;

  Student get host => going.first;

  /// Worked out from [going] and never stored, so the two can't disagree.
  int get spotsLeft => maxPeople - going.length;

  bool isGoing(Student student) => going.contains(student);

  bool hasStarted(DateTime now) => !startsAt.isAfter(now);

  /// The reason [student] can't join, or null if they can.
  JoinBlock? joinBlock(Student student, DateTime now) {
    if (isGoing(student)) return JoinBlock.alreadyGoing;
    if (hasStarted(now)) return JoinBlock.started;
    if (spotsLeft <= 0) return JoinBlock.full;
    return null;
  }

  /// The reason [student] can't leave, or null if they can.
  LeaveBlock? leaveBlock(Student student, DateTime now) {
    if (!isGoing(student)) return LeaveBlock.notGoing;
    if (student == host) return LeaveBlock.host;
    if (hasStarted(now)) return LeaveBlock.started;
    return null;
  }

  Hangout withStudent(Student student) => _withGoing([...going, student]);

  Hangout withoutStudent(Student student) =>
      _withGoing([...going.where((other) => other != student)]);

  Hangout _withGoing(List<Student> going) => Hangout(
    id: id,
    title: title,
    place: place,
    findUs: findUs,
    startsAt: startsAt,
    maxPeople: maxPeople,
    going: going,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'place': place,
    'findUs': findUs,
    'startsAt': startsAt.toIso8601String(),
    'maxPeople': maxPeople,
    'going': [for (final student in going) student.toJson()],
  };
}
