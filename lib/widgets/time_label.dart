import 'package:material_ui/material_ui.dart';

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

/// The time on the clock, with "Tomorrow" when it is past midnight.
String clockLabel(BuildContext context, DateTime startsAt, DateTime now) {
  final time = TimeOfDay.fromDateTime(startsAt).format(context);
  return _daysFromToday(startsAt, now) == 1 ? 'Tomorrow, $time' : time;
}

/// A heading for a day, such as "Yesterday" or "Fri, Jan 1".
String dayLabel(BuildContext context, DateTime day, DateTime now) =>
    switch (_daysFromToday(day, now)) {
      0 => 'Today',
      1 => 'Tomorrow',
      -1 => 'Yesterday',
      _ => MaterialLocalizations.of(context).formatMediumDate(day),
    };

int _daysFromToday(DateTime day, DateTime now) => DateTime.utc(
  day.year,
  day.month,
  day.day,
).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
