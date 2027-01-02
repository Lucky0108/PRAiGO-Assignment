import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/idea_store.dart';
import '../data/sample_campus.dart';
import '../models/hangout.dart';
import '../models/idea.dart';
import 'providers.dart';

/// Every idea on campus. This is the only place that changes them.
final ideasProvider = AsyncNotifierProvider<IdeasNotifier, List<Idea>>(
  IdeasNotifier.new,
);

class IdeasNotifier extends AsyncNotifier<List<Idea>> {
  IdeaStore get _store => ref.read(ideaStoreProvider);
  Student get _me => ref.read(currentStudentProvider);
  SampleCampus get _campus => ref.read(sampleCampusProvider);

  @override
  Future<List<Idea>> build() async {
    final saved = await _store.load();
    if (saved != null) return saved;
    final ideas = _campus.firstIdeas();
    await _save(ideas);
    return ideas;
  }

  Future<void> showInterest(String id) =>
      _change(id, (idea) => idea.withInterest(_me));

  Future<void> pass(String id) => _change(id, (idea) => idea.withPass(_me));

  /// Takes your answer back. An idea that nobody wants any more goes away.
  Future<void> clearAnswer(String id) =>
      _change(id, (idea) => idea.withoutAnswer(_me));

  Future<void> bringBackPassed() async {
    await future;
    await _update([
      for (final idea in state.requireValue)
        idea.hasPassed(_me) ? idea.withoutAnswer(_me) : idea,
    ]);
  }

  /// Puts a new idea out there, with you as the first one interested.
  Future<void> pop(String title, {required int needed}) async {
    await future;
    if (Idea.titleError(title) != null) {
      throw ArgumentError.value(title, 'title', 'breaks the idea rules');
    }
    final now = ref.read(clockProvider)();
    await _update([
      Idea(
        id: '${_me.id}-${now.microsecondsSinceEpoch}',
        title: title.trim(),
        needed: needed,
        interested: [_me],
      ),
      ...state.requireValue,
    ]);
  }

  /// Takes an idea off the board, once it has become a plan.
  Future<void> remove(String id) async {
    await future;
    await _update(state.requireValue.where((idea) => idea.id != id).toList());
  }

  /// Lets another student show interest in something. See [SampleCampus].
  Future<void> campusMoves(int step) async {
    await future;
    final before = state.requireValue;
    final after = _campus.nextIdeaMove(before, _me, step);
    if (!identical(after, before)) await _update(after);
  }

  Future<void> saveAgain() => _save(state.requireValue);

  Future<void> _change(String id, Idea Function(Idea) change) async {
    await future;
    await _update([
      for (final idea in state.requireValue)
        if (idea.id == id) change(idea) else idea,
    ]);
  }

  /// Shows the change first and saves it second, so the screen never waits.
  Future<void> _update(List<Idea> ideas) {
    final wanted = ideas.where((idea) => idea.interested.isNotEmpty).toList();
    state = AsyncData(wanted);
    return _save(wanted);
  }

  Future<void> _save(List<Idea> ideas) => ref
      .read(saveFailedProvider.notifier)
      .watch('ideas', () => _store.save(ideas));
}

/// Ideas you haven't answered yet.
final deckProvider = Provider<List<Idea>>((ref) {
  final me = ref.watch(currentStudentProvider);
  return (ref.watch(ideasProvider).value ?? const [])
      .where((idea) => !idea.isInterested(me) && !idea.hasPassed(me))
      .toList();
});

/// Ideas you're interested in, with the ones ready to plan first.
final sparkedProvider = Provider<List<Idea>>((ref) {
  final me = ref.watch(currentStudentProvider);
  final mine = (ref.watch(ideasProvider).value ?? const []).where(
    (idea) => idea.isInterested(me),
  );
  return [
    ...mine.where((idea) => idea.isReady),
    ...mine.where((idea) => !idea.isReady),
  ];
});

/// Ideas of [me] that have just reached the number of people they needed.
List<Idea> newlyReady(List<Idea> before, List<Idea> after, Student me) {
  final waiting = {
    for (final idea in before)
      if (!idea.isReady) idea.id,
  };
  return after
      .where((i) => i.isReady && i.isInterested(me) && waiting.contains(i.id))
      .toList();
}
