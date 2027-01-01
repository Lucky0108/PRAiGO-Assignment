import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import 'look.dart';
import 'poster.dart';
import 'seats.dart';
import 'time_label.dart';
import 'who_is_going.dart';

/// One hangout in the feed, with its Join, Leave or Cancel button.
class HangoutCard extends ConsumerWidget {
  const HangoutCard(this.hangout, {super.key});

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStudentProvider);
    final now = ref.watch(nowProvider);

    return Poster(
      title: hangout.title,
      when: startLabel(hangout.startsAt, now),
      clockTime: TimeOfDay.fromDateTime(hangout.startsAt).format(context),
      where: placeLine(hangout),
      faded: hangout.spotsLeft == 0 && !hangout.isGoing(me),
      onTap: () => showWhoIsGoing(context, hangout, me),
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
                _SpotsLeft(hangout, me: me),
                _ActionButton(hangout: hangout, me: me, now: now),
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

class _SpotsLeft extends StatelessWidget {
  const _SpotsLeft(this.hangout, {required this.me});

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

class _ActionButton extends ConsumerWidget {
  const _ActionButton({
    required this.hangout,
    required this.me,
    required this.now,
  });

  final Hangout hangout;
  final Student me;
  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (hangout.host == me) {
      return OutlinedButton(
        style: _outlined,
        onPressed: () => _cancel(context, ref),
        child: const Text('Cancel'),
      );
    }
    if (hangout.isGoing(me)) {
      return OutlinedButton(
        style: _outlined,
        onPressed: () => _leave(context, ref),
        child: const Text('Leave'),
      );
    }
    final block = hangout.joinBlock(me, now);
    return FilledButton(
      style: _filled,
      onPressed: block == null ? () => _join(context, ref) : null,
      child: Text(block == JoinBlock.full ? 'Full' : 'Join'),
    );
  }

  static final _filled = FilledButton.styleFrom(
    backgroundColor: ink,
    foregroundColor: Colors.white,
    disabledBackgroundColor: ink.withValues(alpha: 0.12),
    disabledForegroundColor: ink.withValues(alpha: 0.65),
  );

  static final _outlined = OutlinedButton.styleFrom(
    foregroundColor: ink,
    side: const BorderSide(color: ink, width: 1.5),
  );

  Future<void> _join(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final block = await ref.read(hangoutsProvider.notifier).join(hangout.id);
    if (block == null) HapticFeedback.mediumImpact().ignore();
    _showJoinProblem(messenger, block);
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(hangoutsProvider.notifier);
    final block = await notifier.leave(hangout.id);
    if (block == LeaveBlock.started) {
      _say(messenger, 'This one has already started');
      return;
    }
    if (block != null) return;
    _say(
      messenger,
      'You left ${hangout.title}',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () async =>
            _showJoinProblem(messenger, await notifier.join(hangout.id)),
      ),
    );
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(hangoutsProvider.notifier);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Call off ${hangout.title}?'),
        content: const Text('It will be removed for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Call it off'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await notifier.cancel(hangout.id);
  }
}

void _showJoinProblem(ScaffoldMessengerState messenger, JoinBlock? block) {
  switch (block) {
    case JoinBlock.full:
      _say(messenger, 'Someone just took the last spot');
    case JoinBlock.started:
      _say(messenger, 'This one has already started');
    case JoinBlock.alreadyGoing || null:
      break; // The card already shows that you're in.
  }
}

void _say(
  ScaffoldMessengerState messenger,
  String message, {
  SnackBarAction? action,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), action: action, persist: false),
    );
}
