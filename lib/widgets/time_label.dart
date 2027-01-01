/// How far away a start time is, such as "in 20 min".
String startLabel(DateTime startsAt, DateTime now) {
  final gap = startsAt.difference(now);
  if (gap > Duration.zero) return 'in ${_short((gap.inSeconds / 60).ceil())}';
  if (gap.inMinutes == 0) return 'just started';
  return 'started ${_short(-gap.inMinutes)} ago';
}

String _short(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0 ? '$hours h' : '$hours h $rest min';
}
