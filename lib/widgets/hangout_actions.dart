import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../screens/hangout_details_screen.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import 'look.dart';
import 'time_label.dart';

// What a student can do with a hangout. The card and the details page share
// these, so both behave the same.

void openDetails(BuildContext context, Hangout hangout) => Navigator.push(
  context,
  MaterialPageRoute<void>(builder: (_) => HangoutDetailsScreen(hangout.id)),
);

/// Join, Leave or Manage, whichever fits. Made to sit on a bright poster.
class HangoutButton extends ConsumerWidget {
  const HangoutButton(this.hangout, {super.key});

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStudentProvider);
    if (hangout.host == me) {
      return OutlinedButton(
        style: _outlined,
        onPressed: () => openDetails(context, hangout),
        child: const Text('Manage'),
      );
    }
    if (hangout.isGoing(me)) {
      return OutlinedButton(
        style: _outlined,
        onPressed: () => leaveHangout(context, ref, hangout),
        child: const Text('Leave'),
      );
    }
    final block = hangout.joinBlock(me, ref.watch(nowProvider));
    return FilledButton(
      style: _filled,
      onPressed: block == null
          ? () => joinHangout(context, ref, hangout)
          : null,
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
}

Future<void> joinHangout(
  BuildContext context,
  WidgetRef ref,
  Hangout hangout,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(hangoutsProvider.notifier);
  final clash = clashWith(hangout.startsAt, ref.read(plansProvider));
  if (clash != null) {
    final time = clockLabel(context, clash.startsAt, ref.read(nowProvider));
    final joinBoth = await ask(
      context,
      title: 'Two plans at once?',
      message: "You're already going to ${clash.title} at $time.",
      yes: 'Join both',
      no: 'Not now',
    );
    if (!joinBoth) return;
  }
  final block = await notifier.join(hangout.id);
  if (block == null) HapticFeedback.mediumImpact().ignore();
  _showJoinProblem(messenger, block);
}

Future<void> leaveHangout(
  BuildContext context,
  WidgetRef ref,
  Hangout hangout,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final notifier = ref.read(hangoutsProvider.notifier);
  final block = await notifier.leave(hangout.id);
  if (block == LeaveBlock.started) {
    say(messenger, 'This one has already started');
    return;
  }
  if (block != null) return;
  say(
    messenger,
    'You left ${hangout.title}',
    action: SnackBarAction(
      label: 'Undo',
      onPressed: () async =>
          _showJoinProblem(messenger, await notifier.join(hangout.id)),
    ),
  );
}

void _showJoinProblem(ScaffoldMessengerState messenger, JoinBlock? block) {
  switch (block) {
    case JoinBlock.full:
      say(messenger, 'Someone just took the last spot');
    case JoinBlock.started:
      say(messenger, 'This one has already started');
    case JoinBlock.calledOff:
      say(messenger, 'This one was called off');
    case JoinBlock.alreadyGoing || null:
      break; // The card already shows that you're in.
  }
}

/// Shows a short message at the bottom of the screen.
void say(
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

/// Asks a yes or no question. Closing it any other way counts as no.
Future<bool> ask(
  BuildContext context, {
  required String title,
  required String message,
  required String yes,
  required String no,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(no),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(yes),
        ),
      ],
    ),
  );
  return answer ?? false;
}
