import 'package:campus_hangouts/data/sample_campus.dart';
import 'package:campus_hangouts/models/idea.dart';
import 'package:campus_hangouts/state/ideas_notifier.dart';
import 'package:campus_hangouts/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  late FakeIdeaStore store;

  Future<ProviderContainer> start(
    List<Idea>? saved, {
    SampleCampus campus = const QuietCampus(),
  }) async {
    store = FakeIdeaStore(saved);
    final container = ProviderContainer.test(
      overrides: [
        ideaStoreProvider.overrideWithValue(store),
        sampleCampusProvider.overrideWithValue(campus),
        clockProvider.overrideWithValue(() => now),
        currentStudentProvider.overrideWithValue(me),
      ],
    );
    container.listen(ideasProvider, (_, _) {});
    await container.read(ideasProvider.future);
    return container;
  }

  List<Idea> all(ProviderContainer c) => c.read(ideasProvider).requireValue;

  final catan = idea(id: 'catan', needed: 3, interested: [priya]);
  final run = idea(id: 'run', title: 'Sunrise run', interested: [arjun]);

  test('interest is counted and saved', () async {
    final c = await start([catan, run]);
    await c.read(ideasProvider.notifier).showInterest('catan');
    expect(all(c).first.interested, [priya, me]);
    expect(all(c).last.interested, [arjun]);
    expect(store.saved!.first.isInterested(me), isTrue);
  });

  test('answered ideas leave the deck, and undo brings them back', () async {
    final c = await start([catan, run]);
    final notifier = c.read(ideasProvider.notifier);
    expect(c.read(deckProvider), hasLength(2));

    await notifier.showInterest('catan');
    await notifier.pass('run');
    expect(c.read(deckProvider), isEmpty);
    expect(c.read(sparkedProvider).single.id, 'catan');

    await notifier.clearAnswer('run');
    expect(c.read(deckProvider).single.id, 'run');
  });

  test('passed ideas can all be looked at again', () async {
    final c = await start([catan, run]);
    final notifier = c.read(ideasProvider.notifier);
    await notifier.pass('catan');
    await notifier.pass('run');
    await notifier.bringBackPassed();
    expect(c.read(deckProvider), hasLength(2));
  });

  test('your own idea starts with you interested, not in the deck', () async {
    final c = await start([run]);
    await c.read(ideasProvider.notifier).pop('  Catan night ', needed: 4);
    final mine = c.read(sparkedProvider).single;
    expect(mine.title, 'Catan night');
    expect(mine.needed, 4);
    expect(mine.interested, [me]);
    expect(c.read(deckProvider).single.id, 'run');
  });

  test('an idea with no title is refused', () async {
    final c = await start([run]);
    expect(
      () => c.read(ideasProvider.notifier).pop(' ', needed: 4),
      throwsArgumentError,
    );
  });

  test('an idea nobody wants any more is removed', () async {
    final c = await start([]);
    final notifier = c.read(ideasProvider.notifier);
    await notifier.pop('Catan', needed: 4);
    await notifier.clearAnswer(all(c).single.id);
    expect(all(c), isEmpty);
  });

  test('ideas that are ready to plan come first', () async {
    final c = await start([
      idea(id: 'a', needed: 5, interested: [priya, me]),
      idea(id: 'b', needed: 2, interested: [priya, me]),
    ]);
    expect(c.read(sparkedProvider).map((i) => i.id), ['b', 'a']);
  });

  test('tells you once when an idea of yours has enough people', () {
    final before = [
      idea(needed: 3, interested: [priya, me]),
      idea(id: 'other', needed: 2, interested: [priya]),
    ];
    final after = [for (final i in before) i.withInterest(arjun)];
    expect(newlyReady(before, after, me).single.id, 'idea');
    expect(newlyReady(after, after, me), isEmpty);
  });

  group('the sample campus', () {
    test('starts with ideas that each need more people', () async {
      final c = await start(null, campus: const SampleCampus());
      expect(c.read(deckProvider).length, greaterThan(6));
      expect(all(c).every((i) => !i.isReady), isTrue);
      expect(all(c).map((i) => i.id).toSet(), hasLength(all(c).length));
      expect(store.saved, isNotNull);
    });

    test('fills an idea you like until it is ready, then stops', () async {
      final c = await start([catan, run], campus: const SampleCampus());
      final notifier = c.read(ideasProvider.notifier);
      await notifier.showInterest('catan');
      for (var step = 0; step < 20; step++) {
        await notifier.campusMoves(step);
      }
      final after = all(c).first;
      expect(after.interested, hasLength(3));
      expect(after.interested.toSet(), hasLength(3));
    });

    test('never finishes an idea you have not answered', () async {
      final c = await start([run], campus: const SampleCampus());
      for (var step = 0; step < 40; step++) {
        await c.read(ideasProvider.notifier).campusMoves(step);
      }
      expect(all(c).single.stillNeeded, 1);
    });
  });
}
