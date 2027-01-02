import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';

// The app borrows PRAiGO's colours: a warm, dark background with bright cards.

const night = Color(0xFF211A17);
const panel = Color(0xFF322820);
const line = Color(0xFF524338);
const cream = Color(0xFFFBF1E9);
const paper = Color(0xFFFFF2E6);
const muted = Color(0xFFC9BBB2);

/// Text on bright and cream cards.
const ink = Color(0xFF211A17);
const softInk = Color(0xFF715649);

/// The main action on any screen, and nothing else.
const green = Color(0xFF2BD37C);
const onGreen = Color(0xFF06351F);
const deepGreen = Color(0xFF146342);
const mint = Color(0xFFA8F2B5);

/// Small labels that should catch the eye.
const gold = Color(0xFFFFD45E);

const pastels = [
  mint,
  Color(0xFFDCD2F8),
  Color(0xFFFFCFDC),
  Color(0xFFFFE98F),
  Color(0xFFB8D8FB),
  Color(0xFFFFBBA6),
];

/// The same [id] always gets the same colour.
Color pastelFor(String id) =>
    pastels[id.codeUnits.fold(0, (sum, unit) => sum + unit) % pastels.length];

const appFont = 'Plus Jakarta Sans';

/// Space under a list, so that the floating bar never covers the last item.
double bottomRoom(BuildContext context) =>
    MediaQuery.paddingOf(context).bottom + 20;

/// How each kind of plan looks.
extension VibeLook on Vibe {
  String get label => switch (this) {
    Vibe.food => 'Food',
    Vibe.sport => 'Sport',
    Vibe.study => 'Study',
    Vibe.chill => 'Chill',
    Vibe.other => 'Other',
  };

  Color get color => switch (this) {
    Vibe.food => const Color(0xFFF2A24B),
    Vibe.sport => const Color(0xFFC3DD45),
    Vibe.study => const Color(0xFF8FC1F7),
    Vibe.chill => const Color(0xFFD95757),
    Vibe.other => const Color(0xFF64588F),
  };

  /// The text colour that is readable on [color].
  Color get onColor => switch (this) {
    Vibe.food || Vibe.sport || Vibe.study => ink,
    Vibe.chill || Vibe.other => const Color(0xFFFFF8F0),
  };

  IconData get icon => switch (this) {
    Vibe.food => Icons.restaurant_rounded,
    Vibe.sport => Icons.directions_run_rounded,
    Vibe.study => Icons.menu_book_rounded,
    Vibe.chill => Icons.weekend_rounded,
    Vibe.other => Icons.waving_hand_rounded,
  };
}

final _pictures =
    [
          ('football', Icons.sports_soccer_rounded),
          ('basketball', Icons.sports_basketball_rounded),
          ('cricket', Icons.sports_cricket_rounded),
          ('volleyball', Icons.sports_volleyball_rounded),
          ('badminton|tennis', Icons.sports_tennis_rounded),
          ('gym|workout', Icons.fitness_center_rounded),
          ('chess|carrom|ludo|cards|games?', Icons.casino_rounded),
          ('movies?|film', Icons.movie_rounded),
          ('music|guitar|singing|jam', Icons.music_note_rounded),
          ('mic', Icons.mic_rounded),
          ('sketch|sketching|painting', Icons.palette_rounded),
          ('stargazing', Icons.nights_stay_rounded),
          ('dsa|coding|code', Icons.code_rounded),
          ('maths?', Icons.calculate_rounded),
          ('lab|chemistry|physics', Icons.science_rounded),
          ('ice cream', Icons.icecream_rounded),
          ('pizza', Icons.local_pizza_rounded),
          ('momos|maggi|poha', Icons.ramen_dining_rounded),
          ('chai|tea|coffee', Icons.local_cafe_rounded),
          ('walk', Icons.park_rounded),
        ]
        .map(
          (row) =>
              (RegExp('\\b(?:${row.$1})\\b', caseSensitive: false), row.$2),
        )
        .toList();

/// A picture that suits the title, or the general one for its [vibe] when the
/// title says nothing useful or the host picked a different kind.
IconData pictureFor(String title, Vibe vibe) {
  if (vibeOf(title) != vibe) return vibe.icon;
  for (final (words, icon) in _pictures) {
    if (words.hasMatch(title)) return icon;
  }
  return vibe.icon;
}
