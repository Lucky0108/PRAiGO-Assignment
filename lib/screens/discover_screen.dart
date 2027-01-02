import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout.dart';
import '../models/hangout_draft.dart';
import '../models/profile.dart';
import '../models/vibe.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../state/home_tabs.dart';
import '../state/profile_notifier.dart';
import '../state/providers.dart';
import '../widgets/hangout_card.dart';
import '../widgets/idea_deck.dart';
import '../widgets/look.dart';
import '../widgets/sparked_ideas.dart';
import '../widgets/your_plans.dart';

/// What's happening soon, and what people would like to happen.
class DiscoverScreen extends ConsumerWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(hangoutsProvider)) {
        AsyncValue(hasValue: true) => const _Discover(),
        AsyncError() => _LoadFailed(
          onRetry: () => ref.invalidate(hangoutsProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
}

class _Discover extends ConsumerWidget {
  const _Discover();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final side = ref.watch(discoverSideProvider);
    return SafeArea(
      bottom: false,
      child: ListView(
        // Each side remembers its own place in the list.
        key: PageStorageKey(side),
        padding: EdgeInsets.fromLTRB(16, 14, 16, bottomRoom(context)),
        children: [
          const _Hello(),
          const SizedBox(height: 18),
          _SideSwitch(side),
          const SizedBox(height: 18),
          if (side == DiscoverSide.plans)
            const _Plans()
          else ...const [IdeaDeck(), SparkedIdeas()],
        ],
      ),
    );
  }
}

/// Where you are and a greeting.
class _Hello extends ConsumerWidget {
  const _Hello();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(profileProvider).value ?? const Profile();
    final university = profile.university;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => ref.read(homeTabProvider.notifier).pick(HomeTab.profile),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, size: 8, color: gold),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    university.isEmpty ? 'Add your university' : university,
                    style: text.labelLarge?.copyWith(color: gold),
                  ),
                ),
              ],
            ),
          ),
        ),
        Text.rich(
          TextSpan(
            text: 'Free right now',
            children: [
              if (profile.hasName) ...[
                const TextSpan(text: ', '),
                TextSpan(
                  text: profile.firstName,
                  style: const TextStyle(color: mint),
                ),
              ],
              const TextSpan(text: '?'),
            ],
          ),
          style: text.headlineLarge,
        ),
      ],
    );
  }
}

/// Plans or Ideas.
class _SideSwitch extends ConsumerWidget {
  const _SideSwitch(this.side);

  final DiscoverSide side;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: panel,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      children: [
        for (final option in DiscoverSide.values)
          Expanded(
            child: Semantics(
              button: true,
              selected: option == side,
              child: Material(
                color: option == side ? cream : Colors.transparent,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      ref.read(discoverSideProvider.notifier).pick(option),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      option == DiscoverSide.plans ? 'Plans' : 'Ideas',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge
                          ?.copyWith(color: option == side ? ink : muted),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Plans extends ConsumerWidget {
  const _Plans();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(filteredFeedProvider);
    final inAnHour = ref.watch(nowProvider).add(const Duration(hours: 1));
    final soon = feed.where((h) => !h.startsAt.isAfter(inAnHour)).toList();
    final later = feed.where((h) => h.startsAt.isAfter(inAnHour)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const YourPlans(),
        const _Filters(),
        if (feed.isEmpty) const _NothingSoon(),
        ..._section(context, 'In the next hour', soon),
        ..._section(context, 'Later on', later),
      ],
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
        padding: const EdgeInsets.only(bottom: 14),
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
    const kinds = [null, ...Vibe.values];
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
            style: text.bodyMedium?.copyWith(color: muted),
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
