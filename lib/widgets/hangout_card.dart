import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import 'time_label.dart';

/// One hangout in the feed, with its Join, Leave or Cancel button.
class HangoutCard extends ConsumerWidget {
  const HangoutCard(this.hangout, {super.key});

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final me = ref.watch(currentStudentProvider);
    final now = ref.watch(nowProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              children: [
                Text(
                  startLabel(hangout.startsAt, now),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  TimeOfDay.fromDateTime(hangout.startsAt).format(context),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              hangout.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(placeLine(hangout), style: muted),
            const SizedBox(height: 2),
            Text(_peopleLine(hangout, me), style: muted),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  _SpotsLeft(hangout),
                  _ActionButton(hangout: hangout, me: me, now: now),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Main Canteen · Table by the window"
String placeLine(Hangout hangout) => hangout.findUs.isEmpty
    ? hangout.place
    : '${hangout.place} · ${hangout.findUs}';

String _peopleLine(Hangout hangout, Student me) {
  if (hangout.host == me) {
    final others = hangout.going.length - 1;
    return others == 0 ? "You're hosting" : "You're hosting, $others joined";
  }
  final others = hangout.going.length - 1;
  return others == 0
      ? '${hangout.host.name} is hosting'
      : '${hangout.host.name} is hosting, $others more going';
}

class _SpotsLeft extends StatelessWidget {
  const _SpotsLeft(this.hangout);

  final Hangout hangout;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final left = hangout.spotsLeft;
    return Text(
      left == 0 ? 'No spots left' : '$left of ${hangout.maxPeople} spots left',
      style: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: switch (left) {
          0 => colors.onSurfaceVariant,
          1 => colors.tertiary,
          _ => colors.onSurface,
        },
      ),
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
        onPressed: () => _cancel(context, ref),
        child: const Text('Cancel'),
      );
    }
    if (hangout.isGoing(me)) {
      return OutlinedButton(
        onPressed: () => _leave(context, ref),
        child: const Text('Leave'),
      );
    }
    final block = hangout.joinBlock(me, now);
    return FilledButton(
      onPressed: block == null ? () => _join(context, ref) : null,
      child: Text(block == JoinBlock.full ? 'Full' : 'Join'),
    );
  }

  Future<void> _join(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final block = await ref.read(hangoutsProvider.notifier).join(hangout.id);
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
