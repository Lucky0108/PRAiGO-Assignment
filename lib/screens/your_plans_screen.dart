import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../state/feed.dart';
import '../state/providers.dart';
import '../widgets/hangout_card.dart';
import '../widgets/look.dart';
import '../widgets/plan_row.dart';
import '../widgets/time_label.dart';
import 'hangout_form_screen.dart';

/// What you're going to, and everything you've been to.
class YourPlansScreen extends ConsumerWidget {
  const YourPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final plans = ref.watch(plansProvider);
    final history = ref.watch(historyProvider);
    final now = ref.watch(nowProvider);

    final rows = <Widget>[];
    String? day;
    for (final hangout in history) {
      final heading = dayLabel(context, hangout.startsAt, now);
      if (heading != day) rows.add(_Heading(heading));
      day = heading;
      rows.add(_PastRow(hangout));
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, bottomRoom(context)),
        children: [
          Text('Your plans', style: text.headlineLarge),
          if (plans.isNotEmpty) const _Heading('Coming up'),
          for (final plan in plans)
            PlanRow(
              plan,
              title: plan.title,
              lines: [
                '${clockLabel(context, plan.startsAt, now)}, '
                    '${startLabel(plan.startsAt, now)}',
                placeLine(plan),
              ],
            ),
          ...rows,
          if (plans.isEmpty && history.isEmpty) const _NothingYet(),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 6),
    child: Text(label, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _PastRow extends ConsumerWidget {
  const _PastRow(this.hangout);

  final Hangout hangout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(currentStudentProvider);
    final time = clockLabel(context, hangout.startsAt, hangout.startsAt);
    return PlanRow(
      hangout,
      title: hangout.title,
      lines: [
        '$time, ${hangout.place}',
        if (hangout.calledOff)
          'Called off'
        else if (hangout.host == me)
          'You hosted'
        else
          '${hangout.host.name} hosted',
      ],
      trailing: TextButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => HangoutFormScreen(repeating: hangout),
          ),
        ),
        child: const Text('Again'),
      ),
    );
  }
}

class _NothingYet extends StatelessWidget {
  const _NothingYet();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: 72),
      child: Column(
        children: [
          Text('Nothing here yet', style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Plans you join or start will show up here.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}
