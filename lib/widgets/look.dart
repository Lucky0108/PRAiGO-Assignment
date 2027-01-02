import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';

/// Text and buttons on a poster are always this dark colour, in both light
/// and dark mode, because the posters themselves stay bright.
const ink = Color(0xFF1C1830);

/// Headings and poster titles.
const displayFont = 'Gabarito';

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
    Vibe.food => const Color(0xFFFFC233),
    Vibe.sport => const Color(0xFF6FDC8C),
    Vibe.study => const Color(0xFF8CB8FF),
    Vibe.chill => const Color(0xFFFF9CC8),
    Vibe.other => const Color(0xFFC3B5FF),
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
