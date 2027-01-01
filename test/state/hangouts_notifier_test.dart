import 'package:campus_hangouts/models/hangout.dart';
import 'package:campus_hangouts/models/hangout_draft.dart';
import 'package:campus_hangouts/state/hangouts_notifier.dart';
import 'package:campus_hangouts/state/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers.dart';

void main() {
  late FakeStore store;
  late DateTime clock;

  setUp(() => clock = now);

  Future<ProviderContainer> start(List<Hangout>? saved) async {
    store = FakeStore(saved);
    final container = ProviderContainer.test(
      overrides: [
        hangoutStoreProvider.overrideWithValue(store),
        clockProvider.overrideWithValue(() => clock),
        currentStudentProvider.overrideWithValue(me),
      ],
    );
    container.listen(hangoutsProvider, (_, _) {});
    await container.read(hangoutsProvider.future);
    return container;
  }

  Hangout find(ProviderContainer container, String id) => container
      .read(hangoutsProvider)
      .requireValue
      .singleWhere((h) => h.id == id);

  // Something else coming up, so the sample top-up stays out of the way.
  final other = hangout(id: 'other', startsIn: const Duration(hours: 2));

  group('joining', () {
    test('takes a spot straight away, before the save finishes', () async {
      final container = await start([hangout(maxPeople: 4), other]);
      store.holdSaves = true;

      container.read(hangoutsProvider.notifier).join('chai').ignore();
      await Future<void>.delayed(Duration.zero);

      expect(find(container, 'chai').spotsLeft, 2);
      expect(find(container, 'chai').isGoing(me), isTrue);
    });

    test('only changes the hangout you joined', () async {
      final container = await start([hangout(), other]);
      await container.read(hangoutsProvider.notifier).join('chai');
      expect(find(container, 'other').spotsLeft, other.spotsLeft);
    });

    test('a full hangout is refused and nobody is added', () async {
      final full = hangout(maxPeople: 2, going: [priya, arjun]);
      final container = await start([full, other]);

      final block = await container
          .read(hangoutsProvider.notifier)
          .join('chai');

      expect(block, JoinBlock.full);
      expect(find(container, 'chai').going, [priya, arjun]);
      expect(store.saveCount, 0);
    });

    test('two quick taps count once', () async {
      final container = await start([hangout(maxPeople: 4), other]);
      final notifier = container.read(hangoutsProvider.notifier);

      final results = await Future.wait([
        notifier.join('chai'),
        notifier.join('chai'),
      ]);

      expect(results, [null, JoinBlock.alreadyGoing]);
      expect(find(container, 'chai').spotsLeft, 2);
    });

    test('is refused if it started while the screen was open', () async {
      final container = await start([hangout(), other]);
      clock = now.add(const Duration(minutes: 20));

      final block = await container
          .read(hangoutsProvider.notifier)
          .join('chai');

      expect(block, JoinBlock.started);
    });

    test('is still there after the app restarts', () async {
      final container = await start([hangout(), other]);
      await container.read(hangoutsProvider.notifier).join('chai');

      final restarted = await start(store.saved);

      expect(find(restarted, 'chai').isGoing(me), isTrue);
    });
  });

  group('leaving', () {
    test('gives the spot back, so a full hangout opens up', () async {
      final full = hangout(maxPeople: 2, going: [priya, me]);
      final container = await start([full, other]);

      await container.read(hangoutsProvider.notifier).leave('chai');

      expect(find(container, 'chai').spotsLeft, 1);
      expect(find(container, 'chai').joinBlock(me, now), isNull);
    });

    test('is refused for the host', () async {
      final container = await start([
        hangout(going: [me, priya]),
        other,
      ]);

      final block = await container
          .read(hangoutsProvider.notifier)
          .leave('chai');

      expect(block, LeaveBlock.host);
      expect(find(container, 'chai').host, me);
    });
  });

  group('creating', () {
    HangoutDraft draft({String title = ' Chai break '}) => HangoutDraft(
      title: title,
      place: ' Main Canteen ',
      findUs: ' By the window ',
      startsAt: now.add(const Duration(minutes: 30)),
      maxPeople: 4,
    );

    test('adds it with you as host, taking one spot', () async {
      final container = await start([other]);

      final created = await container
          .read(hangoutsProvider.notifier)
          .create(draft());

      final saved = find(container, created.id);
      expect(saved.host, me);
      expect(saved.spotsLeft, 3);
      expect(saved.title, 'Chai break');
      expect(saved.place, 'Main Canteen');
      expect(saved.findUs, 'By the window');
    });

    test('refuses a draft that breaks the rules', () async {
      final container = await start([other]);
      final creating = container
          .read(hangoutsProvider.notifier)
          .create(draft(title: ''));
      await expectLater(creating, throwsArgumentError);
      expect(container.read(hangoutsProvider).requireValue, [other]);
    });
  });

  group('cancelling', () {
    test('removes your own hangout', () async {
      final container = await start([
        hangout(going: [me]),
        other,
      ]);
      await container.read(hangoutsProvider.notifier).cancel('chai');
      expect(container.read(hangoutsProvider).requireValue, [other]);
    });

    test("leaves someone else's hangout alone", () async {
      final container = await start([hangout(), other]);
      await container.read(hangoutsProvider.notifier).cancel('chai');
      expect(container.read(hangoutsProvider).requireValue, hasLength(2));
    });
  });

  group('starting up', () {
    test('the first launch gets the sample week and saves it', () async {
      final container = await start(null);
      expect(
        container.read(hangoutsProvider).requireValue.length,
        greaterThan(20),
      );
      expect(store.saved, isNotNull);
    });

    test('new plans appear if the app stays open until they run out', () async {
      final container = await start([hangout()]);
      clock = now.add(const Duration(hours: 1));

      container.read(nowProvider.notifier).refresh();
      await Future<void>.delayed(Duration.zero);

      final upcoming = container
          .read(hangoutsProvider)
          .requireValue
          .where((h) => !h.hasStarted(clock));
      expect(upcoming, isNotEmpty);
    });
  });
}
