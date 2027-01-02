import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import '../widgets/backdrop.dart';
import '../widgets/hangout_actions.dart';
import '../widgets/hangout_card.dart';
import '../widgets/look.dart';
import '../widgets/poster.dart';
import '../widgets/seats.dart';
import '../widgets/time_label.dart';
import 'hangout_form_screen.dart';

/// One hangout in full: when, where, who's going and what you can do.
class HangoutDetailsScreen extends ConsumerWidget {
  /// Takes the id and not the hangout, so the page keeps up with changes.
  const HangoutDetailsScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hangout = ref.watch(
      hangoutsProvider.select(
        (all) => all.value?.where((h) => h.id == id).firstOrNull,
      ),
    );
    if (hangout == null) {
      return Backdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(),
          body: const Center(child: Text('This plan is gone')),
        ),
      );
    }

    final text = Theme.of(context).textTheme;
    final me = ref.watch(currentStudentProvider);
    final now = ref.watch(nowProvider);
    final isOpen = !hangout.hasStarted(now) && !hangout.calledOff;

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            Poster(
              title: hangout.title,
              vibe: hangout.vibe,
              when: hangout.calledOff
                  ? 'Called off'
                  : startLabel(hangout.startsAt, now),
              clockTime: isOpen
                  ? clockLabel(context, hangout.startsAt, now)
                  : '${dayLabel(context, hangout.startsAt, now)}, '
                        '${clockLabel(context, hangout.startsAt, hangout.startsAt)}',
              where: placeLine(hangout),
              faded: !isOpen,
              footer: isOpen
                  ? SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        runSpacing: 10,
                        children: [
                          SpotsLeft(hangout, me: me),
                          if (hangout.host != me) HangoutButton(hangout),
                        ],
                      ),
                    )
                  : null,
            ),
            if (hangout.canEdit(me, now)) ...[
              const SizedBox(height: 12),
              _HostActions(hangout),
            ],
            const SizedBox(height: 28),
            Text("Who's going", style: text.titleLarge),
            const SizedBox(height: 4),
            for (final student in hangout.going)
              _Person(
                // Yours comes from the profile, so a new name shows everywhere.
                student == me ? me : student,
                isMe: student == me,
                isHost: student == hangout.host,
              ),
          ],
        ),
      ),
    );
  }
}

class _HostActions extends ConsumerWidget {
  const _HostActions(this.hangout);

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 12,
    runSpacing: 8,
    children: [
      FilledButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => HangoutFormScreen(editing: hangout),
          ),
        ),
        icon: const Icon(Icons.edit_rounded, size: 20),
        label: const Text('Edit'),
      ),
      OutlinedButton(
        onPressed: () => _callOff(context, ref),
        child: const Text('Call it off'),
      ),
    ],
  );

  Future<void> _callOff(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(hangoutsProvider.notifier);
    final navigator = Navigator.of(context);
    final others = hangout.going.length - 1;
    final sure = await ask(
      context,
      title: 'Call off ${hangout.title}?',
      message: switch (others) {
        0 => "Nobody has joined yet. You can't undo this.",
        1 => "1 person is coming. You can't undo this.",
        _ => "$others people are coming. You can't undo this.",
      },
      yes: 'Yes, call it off',
      no: 'Keep it',
    );
    if (!sure) return;
    await notifier.cancel(hangout.id);
    navigator.pop();
  }
}

class _Person extends StatelessWidget {
  const _Person(this.student, {required this.isMe, required this.isHost});

  final Student student;
  final bool isMe;
  final bool isHost;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Face(student, isMe: isMe, size: 42),
    title: Text(
      isMe && student.name != 'You' ? '${student.name} (you)' : student.name,
    ),
    subtitle: student.details.isEmpty ? null : Text(student.details),
    trailing: isHost
        ? Text(
            'Host',
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(color: gold),
          )
        : null,
  );
}
