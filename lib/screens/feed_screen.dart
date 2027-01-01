import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hangout_draft.dart';
import '../state/feed.dart';
import '../state/hangouts_notifier.dart';
import '../widgets/hangout_card.dart';
import '../widgets/your_plans.dart';
import 'create_hangout_screen.dart';

class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hangouts = ref.watch(hangoutsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Happening soon')),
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
    final feed = ref.watch(feedProvider);
    return ListView(
      // Room at the bottom so the button never covers the last card.
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 104),
      children: [
        const YourPlans(),
        if (feed.isEmpty) const _NothingSoon(),
        for (final hangout in feed)
          Padding(
            key: ValueKey(hangout.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: HangoutCard(hangout),
          ),
      ],
    );
  }
}

class _NothingSoon extends StatelessWidget {
  const _NothingSoon();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 64),
    child: Text(
      'Nothing in the next ${feedWindow.inHours} hours.\n'
      'Start something and others can join.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge,
    ),
  );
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
