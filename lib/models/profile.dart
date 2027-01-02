import 'hangout.dart';

const genders = ['Woman', 'Man', 'Non-binary', 'Prefer not to say'];
const years = [
  '1st year',
  '2nd year',
  '3rd year',
  '4th year',
  '5th year',
  'Postgrad',
];

/// What the student using this phone has said about themselves.
///
/// Kept apart from [Student], which is what everyone else sees. Age and gender
/// stay in here, so they can't reach another student by accident.
class Profile {
  const Profile({
    this.name = '',
    this.age,
    this.gender,
    this.university = '',
    this.course = '',
    this.year,
    this.about = '',
  });

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    name: json['name'] as String,
    age: json['age'] as int?,
    gender: json['gender'] as String?,
    // This came later, so older saved data doesn't have it.
    university: json['university'] as String? ?? '',
    course: json['course'] as String,
    year: json['year'] as String?,
    about: json['about'] as String,
  );

  final String name;
  final int? age;
  final String? gender;
  final String university;

  /// Class or course, such as "CSE".
  final String course;
  final String? year;
  final String about;

  bool get hasName => name.isNotEmpty;

  String get firstName => name.split(' ').first;

  /// The parts other students can see. The id never changes, so a new name
  /// doesn't turn you into a different person.
  Student asStudent() => Student(
    id: 'me',
    name: hasName ? name : 'You',
    details: [
      [if (course.isNotEmpty) course, ?year].join(', '),
      university,
      about,
    ].where((part) => part.isNotEmpty).join(' · '),
  );

  static String? nameError(String text) =>
      text.trim().isEmpty ? 'Add your name so people know who is coming' : null;

  static String? ageError(String text) {
    if (text.trim().isEmpty) return null;
    final age = int.tryParse(text.trim());
    return age == null || age < 16 || age > 99
        ? 'Enter an age from 16 to 99'
        : null;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'age': age,
    'gender': gender,
    'university': university,
    'course': course,
    'year': year,
    'about': about,
  };
}
