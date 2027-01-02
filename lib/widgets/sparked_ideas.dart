import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/idea.dart';
import '../screens/hangout_form_screen.dart';
import '../state/ideas_notifier.dart';
import 'idea_deck.dart';
import 'look.dart';

/// The ideas you're interested in, and how close each is to happening.
class SparkedIdeas extends ConsumerWidget {
  const SparkedIdeas({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ideas = ref.watch(sparkedProvider);
    if (ideas.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text('You like these', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final idea in ideas)
          Padding(
            key: ValueKey(idea.id),
            padding: const EdgeInsets.only(bottom: 10),
            child: _SparkedIdea(idea),
          ),
      ],
    );
  }
}

class _SparkedIdea extends ConsumerWidget {
  const _SparkedIdea(this.idea);

  final Idea idea;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
      decoration: BoxDecoration(
        color: pastelFor(idea.id),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  idea.title,
                  style: text.titleMedium?.copyWith(color: ink),
                ),
              ),
              IconButton(
                tooltip: 'Not interested any more',
                onPressed: () =>
                    ref.read(ideasProvider.notifier).clearAnswer(idea.id),
                icon: const Icon(Icons.close_rounded, color: ink, size: 20),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              HowManyIn(idea),
              if (idea.isReady)
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: ink,
                    foregroundColor: cream,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => HangoutFormScreen(idea: idea),
                    ),
                  ),
                  child: const Text('Make it a plan'),
                )
              else
                Text(
                  '${idea.stillNeeded} more and it can be a plan',
                  style: text.bodySmall?.copyWith(color: ink),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
