import 'package:campus_hangouts/models/profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const lakshay = Profile(
    name: 'Lakshay',
    age: 21,
    gender: 'Man',
    university: 'IIT Delhi',
    course: 'CSE',
    year: '3rd year',
    about: 'Always up for chai',
  );

  test(
    'others see your name, university, class, year and a line about you',
    () {
      final student = lakshay.asStudent();
      expect(student.name, 'Lakshay');
      expect(student.details, 'CSE, 3rd year · IIT Delhi · Always up for chai');
    },
  );

  test('others never see your age or gender', () {
    final shared = lakshay.asStudent().toJson().values.join(' ');
    expect(shared, isNot(contains('21')));
    expect(shared, isNot(contains('Man')));
  });

  test('you are "You" until you add a name', () {
    expect(const Profile().asStudent().name, 'You');
    expect(const Profile(course: 'CSE').asStudent().details, 'CSE');
  });

  test('the same person before and after changing their name', () {
    expect(const Profile().asStudent(), lakshay.asStudent());
  });

  test('a name is needed and cannot be only spaces', () {
    expect(Profile.nameError('  '), isNotNull);
    expect(Profile.nameError('Lakshay'), isNull);
  });

  test('age is optional, but has to make sense', () {
    expect(Profile.ageError(''), isNull);
    expect(Profile.ageError('21'), isNull);
    expect(Profile.ageError('7'), isNotNull);
    expect(Profile.ageError('abc'), isNotNull);
  });

  test('a profile saved before universities were added still opens', () {
    final old = lakshay.toJson()..remove('university');
    expect(Profile.fromJson(old).university, '');
    expect(Profile.fromJson(old).name, 'Lakshay');
  });

  test('survives being turned into JSON and back', () {
    final copy = Profile.fromJson(lakshay.toJson());
    expect(copy.toJson(), lakshay.toJson());
    expect(copy.age, 21);
  });
}
