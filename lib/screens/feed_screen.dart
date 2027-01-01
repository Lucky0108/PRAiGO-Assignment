import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../models/hangout_draft.dart';
import '../models/vibe.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/providers.dart';
import '../widgets/hangout_card.dart';
import '../widgets/look.dart';
import '../widgets/your_plans.dart';
import 'create_hangout_screen.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hangouts = ref.watch(hangoutsProvider);
    return Scaffold(
      body: switch (hangouts) {
        AsyncValue(hasValue: true) => const _Feed(),
        AsyncError() => _LoadFailed(
          onRetry: () => ref.invalidate(hangoutsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
      floatingActionButton: hangouts.hasValue
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const CreateHangoutScreen(),
                ),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Start a hangout'),
            )
          : null,
    );
  }
}

class _Feed extends ConsumerWidget {
  const _Feed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final feed = ref.watch(filteredFeedProvider);
    final inAnHour = ref.watch(nowProvider).add(const Duration(hours: 1));
    final soon = feed.where((h) => !h.startsAt.isAfter(inAnHour)).toList();
    final later = feed.where((h) => h.startsAt.isAfter(inAnHour)).toList();

    return SafeArea(
      bottom: false,
      child: ListView(
        // Room at the bottom so the button never covers the last card.
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 104),
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 20),
            child: Text('Free right now?', style: text.headlineLarge),
          ),
          const YourPlans(),
          const _Filters(),
          if (feed.isEmpty) const _NothingSoon(),
          ..._section(context, 'In the next hour', soon),
          ..._section(context, 'Later on', later),
        ],
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    String heading,
    List<Hangout> hangouts,
  ) => [
    if (hangouts.isNotEmpty)
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
        child: Text(heading, style: Theme.of(context).textTheme.titleLarge),
      ),
    for (final hangout in hangouts)
      Padding(
        key: ValueKey(hangout.id),
        padding: const EdgeInsets.only(bottom: 12),
        child: HangoutCard(hangout),
      ),
  ];
}

/// Chips for narrowing the feed to one kind of plan.
class _Filters extends ConsumerWidget {
  const _Filters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(feedFilterProvider);
    const kinds = [null, Vibe.food, Vibe.sport, Vibe.study, Vibe.chill];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final vibe in kinds)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(vibe?.label ?? 'All'),
                selected: selected == vibe,
                selectedColor:
                    vibe?.color ?? Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  fontFamily: 'Figtree',
                  fontWeight: FontWeight.w600,
                  color: selected != vibe
                      ? Theme.of(context).colorScheme.onSurface
                      : vibe == null
                      ? Theme.of(context).colorScheme.onPrimary
                      : ink,
                ),
                onSelected: (_) =>
                    ref.read(feedFilterProvider.notifier).show(vibe),
              ),
            ),
        ],
      ),
    );
  }
}

class _NothingSoon extends ConsumerWidget {
  const _NothingSoon();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final vibe = ref.watch(feedFilterProvider);
    final kind = vibe == null ? '' : '${vibe.label.toLowerCase()} ';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 16),
      child: Column(
        children: [
          Text(
            'No ${kind}plans in the next ${feedWindow.inHours} hours',
            textAlign: TextAlign.center,
            style: text.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Start one and others can join.',
            textAlign: TextAlign.center,
            style: text.bodyLarge,
          ),
        ],
      ),
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text("Couldn't load hangouts"),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
