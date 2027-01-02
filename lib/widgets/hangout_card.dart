import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../state/providers.dart';
import 'hangout_actions.dart';
import 'look.dart';
import 'poster.dart';
import 'seats.dart';
import 'time_label.dart';

/// One hangout in the feed, with its Join, Leave or Manage button.
class HangoutCard extends ConsumerWidget {
  const HangoutCard(this.hangout, {super.key});

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStudentProvider);
    final now = ref.watch(nowProvider);

    return Poster(
      title: hangout.title,
      vibe: hangout.vibe,
      when: startLabel(hangout.startsAt, now),
      clockTime: clockLabel(context, hangout.startsAt, now),
      where: placeLine(hangout),
      faded: hangout.spotsLeft == 0 && !hangout.isGoing(me),
      onTap: () => openDetails(context, hangout),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Seats(going: hangout.going, maxPeople: hangout.maxPeople, me: me),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 10,
              children: [
                SpotsLeft(hangout, me: me),
                HangoutButton(hangout),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Main Canteen · Table by the window"
String placeLine(Hangout hangout) => hangout.findUs.isEmpty
    ? hangout.place
    : '${hangout.place} · ${hangout.findUs}';

/// How many spots are open, and who is hosting.
class SpotsLeft extends StatelessWidget {
  const SpotsLeft(this.hangout, {super.key, required this.me});

  final Hangout hangout;
  final Student me;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final left = hangout.spotsLeft;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          left == 0
              ? 'No spots left'
              : '$left of ${hangout.maxPeople} spots left',
          style: text.titleSmall?.copyWith(color: ink),
        ),
        Text(
          hangout.host == me
              ? "You're hosting"
              : '${hangout.host.name} is hosting',
          style: text.bodySmall?.copyWith(color: ink.withValues(alpha: 0.82)),
        ),
      ],
    );
  }
}
