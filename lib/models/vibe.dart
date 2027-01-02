/// The kind of plan, which decides its colour and lets students filter.
enum Vibe { food, sport, study, chill, other }

// Checked from top to bottom, so "Chess over coffee" counts as chess. "Run"
// comes after the food words, so a "momos run" counts as food.
final _words =
    [
          (
            Vibe.study,
            'study|studying|library|exam|assignment|homework|maths?|physics|chemistry|lab|dsa|coding|code|project|interviews?|revision|notes|reading|placements?|gate prep|hackathon|presentation|book|thesis|quiz',
          ),
          (
            Vibe.sport,
            'football|basketball|badminton|cricket|tennis|volleyball|frisbee|gym|workout|swim|swimming|yoga|cycling|kabaddi|hockey|bike|ride|garba|zumba|skating|trek|hike',
          ),
          (
            Vibe.chill,
            'games?|catan|chess|carrom|ludo|cards|uno|movies?|film|music|guitar|singing|jam|mic|dance|sketch|sketching|painting|stargazing|photography|netflix|series|anime|fifa|poker|gaming|party|karaoke|jamming|shopping|gossip|thrift|derby|screening',
          ),
          (
            Vibe.food,
            'chai|tea|coffee|breakfast|lunch|dinner|snacks?|food|momos|maggi|poha|dosa|pizza|biryani|ice cream|cake|eat|eating|samosas?|juice|maggie|noodles|cook|cooking|burgers?|rolls?|thali|paratha|canteen|mess',
          ),
          (Vibe.sport, 'run|running|jog|jogging|match'),
          (Vibe.chill, 'walk|hang|chill|sunset|picnic'),
        ]
        .map(
          (row) =>
              (row.$1, RegExp('\\b(?:${row.$2})\\b', caseSensitive: false)),
        )
        .toList();

/// Works out the kind of plan from its [title], so nobody has to pick one.
Vibe vibeOf(String title) {
  for (final (vibe, words) in _words) {
    if (words.hasMatch(title)) return vibe;
  }
  return Vibe.other;
}
