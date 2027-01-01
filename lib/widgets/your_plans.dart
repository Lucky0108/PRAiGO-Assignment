import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/vibe.dart';
import '../state/feed.dart';
import '../state/providers.dart';
import 'hangout_card.dart';
import 'look.dart';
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
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? ink
            : const Color(0xFF2B2544),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "You're going",
            style: text.titleSmall?.copyWith(color: Colors.white),
          ),
          for (final plan in plans)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: vibeOf(plan.title).color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(pictureFor(plan.title), color: ink, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${plan.title} ${startLabel(plan.startsAt, now)}',
                          style: text.titleMedium?.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          placeLine(plan),
                          style: text.bodyMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
