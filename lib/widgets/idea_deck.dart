import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/idea.dart';
import '../state/ideas_notifier.dart';
import '../state/providers.dart';
import 'look.dart';

/// A pile of ideas. Swipe right if you're interested, left to pass, or use
/// the buttons, which do the same.
class IdeaDeck extends ConsumerStatefulWidget {
  const IdeaDeck({super.key});

  @override
  ConsumerState<IdeaDeck> createState() => _IdeaDeckState();
}

class _IdeaDeckState extends ConsumerState<IdeaDeck>
    with SingleTickerProviderStateMixin {
  static const _far = 110.0;
  static const _fast = 700.0;

  late final _slide = AnimationController.unbounded(vsync: this);

  /// The idea answered last, which Undo brings back.
  String? _last;
  bool _busy = false;

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  Duration get _time => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 220);

  Future<void> _answer(Idea idea, {required bool interested}) async {
    if (_busy) return;
    _busy = true;
    final notifier = ref.read(ideasProvider.notifier);
    final away = MediaQuery.sizeOf(context).width * 1.3;
    await _slide.animateTo(
      interested ? away : -away,
      duration: _time,
      curve: Curves.easeIn,
    );
    _busy = false;
    if (!mounted) return;
    HapticFeedback.lightImpact().ignore();
    final saving = interested
        ? notifier.showInterest(idea.id)
        : notifier.pass(idea.id);
    setState(() => _last = idea.id);
    _slide.value = 0;
    await saving;
  }

  void _letGo(Idea idea, DragEndDetails drag) {
    final speed = drag.primaryVelocity ?? 0;
    final goes = _slide.value.abs() > _far || speed.abs() > _fast;
    if (goes) {
      final right = speed.abs() > _fast ? speed > 0 : _slide.value > 0;
      _answer(idea, interested: right);
    } else {
      _slide.animateTo(0, duration: _time, curve: Curves.easeOutBack);
    }
  }

  void _undo() {
    ref.read(ideasProvider.notifier).clearAnswer(_last!);
    setState(() => _last = null);
  }

  @override
  Widget build(BuildContext context) {
    final deck = ref.watch(deckProvider);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deck.isEmpty)
          const _EmptyDeck()
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 14),
            child: Stack(
              children: [
                for (final (depth, idea)
                    in deck.take(3).indexed.toList().reversed)
                  if (depth == 0)
                    _front(idea)
                  else
                    Positioned.fill(
                      child: Transform.rotate(
                        angle: depth.isOdd ? 0.05 : -0.055,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color.lerp(pastelFor(idea.id), night, 0.15),
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        SizedBox(
          height: 44 * max(1, MediaQuery.textScalerOf(context).scale(1)),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  deck.isEmpty ? '' : 'Swipe, or use the buttons',
                  style: text.bodySmall?.copyWith(color: muted),
                ),
              ),
              if (_last != null)
                TextButton(onPressed: _undo, child: const Text('Undo')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _front(Idea idea) => GestureDetector(
    onHorizontalDragStart: (_) => _slide.stop(),
    onHorizontalDragUpdate: (drag) {
      if (!_busy) _slide.value += drag.delta.dx;
    },
    onHorizontalDragEnd: (drag) => _letGo(idea, drag),
    child: AnimatedBuilder(
      animation: _slide,
      builder: (_, child) => Transform.translate(
        offset: Offset(_slide.value, 0),
        child: Transform.rotate(angle: _slide.value / 1800, child: child),
      ),
      child: _IdeaCard(
        idea,
        onPass: () => _answer(idea, interested: false),
        onInterested: () => _answer(idea, interested: true),
      ),
    ),
  );
}

class _IdeaCard extends StatelessWidget {
  const _IdeaCard(
    this.idea, {
    required this.onPass,
    required this.onInterested,
  });

  final Idea idea;
  final VoidCallback onPass;
  final VoidCallback onInterested;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final quiet = TextButton.styleFrom(
      foregroundColor: ink,
      minimumSize: const Size(88, 46),
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 340),
      padding: const EdgeInsets.fromLTRB(22, 20, 16, 14),
      decoration: BoxDecoration(
        color: pastelFor(idea.id),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  idea.vibe.label,
                  style: text.labelLarge?.copyWith(color: ink),
                ),
              ),
              HowManyIn(idea),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              idea.title,
              style: text.headlineMedium?.copyWith(color: ink),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TextButton.icon(
                style: quiet,
                onPressed: onPass,
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
                label: const Text('Pass'),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: ink,
                  foregroundColor: cream,
                ),
                onPressed: onInterested,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 20),
                label: const Text('Interested'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "3 of 4 in"
class HowManyIn extends StatelessWidget {
  const HowManyIn(this.idea, {super.key});

  final Idea idea;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8F0),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '${idea.interested.length} of ${idea.needed} in',
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: ink, fontWeight: FontWeight.w700),
    ),
  );
}

class _EmptyDeck extends ConsumerWidget {
  const _EmptyDeck();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final ideas = ref.watch(ideasProvider).value ?? const [];
    final me = ref.watch(currentStudentProvider);
    final anyPassed = ideas.any((idea) => idea.hasPassed(me));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Text("That's every idea", style: text.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Got one of your own? Tap + and pop it.',
            textAlign: TextAlign.center,
            style: text.bodyMedium?.copyWith(color: muted),
          ),
          if (anyPassed)
            TextButton(
              onPressed: ref.read(ideasProvider.notifier).bringBackPassed,
              child: const Text('See the ones I passed'),
            ),
        ],
      ),
    );
  }
}
