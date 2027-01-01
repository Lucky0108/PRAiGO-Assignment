import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../state/feed.dart';
import '../state/providers.dart';
import 'hangout_card.dart';
import 'time_label.dart';

/// What you've signed up for, so you never have to search the feed for it.
class YourPlans extends ConsumerWidget {
  const YourPlans({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(plansProvider);
    final now = ref.watch(nowProvider);
    if (plans.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final onColor = theme.colorScheme.onPrimaryContainer;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "You're going",
            style: theme.textTheme.titleSmall?.copyWith(color: onColor),
          ),
          for (final plan in plans)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: plan.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    TextSpan(
                      text:
                          ' ${startLabel(plan.startsAt, now)}\n'
                          '${placeLine(plan)}',
                    ),
                  ],
                ),
                style: theme.textTheme.bodyMedium?.copyWith(color: onColor),
              ),
            ),
        ],
      ),
    );
  }
}
