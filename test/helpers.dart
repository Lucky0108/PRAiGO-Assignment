import 'package:campus_hangouts/models/hangout.dart';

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
