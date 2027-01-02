import '../models/hangout.dart';

// The raw material for the sample campus: what people do, where, and who.

typedef Activity = ({String title, String place, String findUs, int max});

const _morning = <Activity>[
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

const _afternoon = <Activity>[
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

const _evening = <Activity>[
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

const _night = <Activity>[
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

List<Activity> activitiesAt(DateTime time) => switch (time.hour) {
  >= 6 && < 12 => _morning,
  >= 12 && < 17 => _afternoon,
  >= 17 && < 22 => _evening,
  _ => _night,
};

typedef SampleIdea = ({String title, int needed, int interested});

const sampleIdeas = <SampleIdea>[
  (title: 'Catan night, beginners welcome', needed: 4, interested: 3),
  (title: 'Sunrise run, then poha', needed: 3, interested: 1),
  (title: 'Learn to cook one proper dinner', needed: 5, interested: 3),
  (title: 'Jam session. I play bad bass', needed: 4, interested: 2),
  (title: 'Mock interviews before placements', needed: 4, interested: 3),
  (title: 'Old city photo walk', needed: 5, interested: 2),
  (title: 'Watch the derby somewhere loud', needed: 6, interested: 4),
  (title: 'Thrift shopping on Saturday', needed: 3, interested: 2),
  (title: 'Finish one book together', needed: 4, interested: 1),
  (title: 'Night cycling when it cools down', needed: 5, interested: 3),
];

const students = [
  Student(id: 'priya', name: 'Priya', details: 'Design, 3rd year'),
  Student(id: 'arjun', name: 'Arjun', details: 'Mechanical, 2nd year'),
  Student(id: 'meera', name: 'Meera', details: 'CSE, 2nd year'),
  Student(id: 'kabir', name: 'Kabir', details: 'Economics, 4th year'),
  Student(id: 'ananya', name: 'Ananya', details: 'Biotech, 1st year'),
  Student(id: 'rohan', name: 'Rohan', details: 'CSE, 3rd year'),
  Student(id: 'zoya', name: 'Zoya', details: 'English, 2nd year'),
  Student(id: 'dev', name: 'Dev', details: 'Electrical, 4th year'),
  Student(id: 'ishita', name: 'Ishita', details: 'Maths, 1st year'),
  Student(id: 'farhan', name: 'Farhan', details: 'Civil, 3rd year'),
  Student(id: 'neha', name: 'Neha', details: 'Physics, Postgrad'),
  Student(id: 'tenzin', name: 'Tenzin', details: 'Architecture, 5th year'),
  Student(id: 'sara', name: 'Sara', details: 'Psychology, 2nd year'),
];
