import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/feed.dart';
import '../state/providers.dart';
import 'hangout_card.dart';
import 'look.dart';
import 'plan_row.dart';
import 'time_label.dart';

/// What you've signed up for, so you never have to search the feed for it.
class YourPlans extends ConsumerWidget {
  const YourPlans({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);
    final now = ref.watch(nowProvider);
    if (plans.isEmpty) return const SizedBox.shrink();

    final text = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      decoration: BoxDecoration(
        color: panel,
        border: Border.all(color: line),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("You're going", style: text.titleSmall?.copyWith(color: gold)),
          const SizedBox(height: 7),
          Material(
            type: MaterialType.transparency,
            child: Column(
              children: [
                for (final plan in plans)
                  PlanRow(
                    plan,
                    title: '${plan.title}, ${startLabel(plan.startsAt, now)}',
                    lines: [placeLine(plan)],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
