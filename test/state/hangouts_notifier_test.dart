import 'package:campus_hangouts/data/sample_campus.dart';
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

  Future<ProviderContainer> start(
    List<Hangout>? saved, {
    SampleCampus campus = const QuietCampus(),
  }) async {
    store = FakeStore(saved);
    final container = ProviderContainer.test(
      overrides: [
        hangoutStoreProvider.overrideWithValue(store),
        sampleCampusProvider.overrideWithValue(campus),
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

  group('editing', () {
    HangoutDraft move(Hangout from, {int maxPeople = 5}) => HangoutDraft(
      title: from.title,
      place: ' Coffee Kiosk ',
      startsAt: now.add(const Duration(hours: 1)),
      maxPeople: maxPeople,
      alreadyGoing: from.going.length,
    );

    test('changes the details and keeps everyone who joined', () async {
      final mine = hangout(going: [me, priya]);
      final container = await start([mine, other]);

      final saved = await container
          .read(hangoutsProvider.notifier)
          .edit('chai', move(mine));

      expect(saved, isTrue);
      final edited = find(container, 'chai');
      expect(edited.place, 'Coffee Kiosk');
      expect(edited.startsAt, now.add(const Duration(hours: 1)));
      expect(edited.maxPeople, 5);
      expect(edited.going, [me, priya]);
    });

    test("is refused for someone else's hangout", () async {
      final container = await start([hangout(), other]);
      final saved = await container
          .read(hangoutsProvider.notifier)
          .edit('chai', move(hangout()));
      expect(saved, isFalse);
      expect(find(container, 'chai').place, 'Main Canteen');
    });

    test('checks the group size against who is going right now', () async {
      // Two people joined while the host had the form open.
      final container = await start([
        hangout(going: [me, priya, arjun]),
        other,
      ]);
      final saved = await container
          .read(hangoutsProvider.notifier)
          .edit('chai', move(hangout(going: [me]), maxPeople: 2));
      expect(saved, isFalse);
    });
  });

  group('cancelling', () {
    test('marks your own hangout as called off and keeps it', () async {
      final container = await start([
        hangout(going: [me]),
        other,
      ]);
      await container.read(hangoutsProvider.notifier).cancel('chai');
      expect(find(container, 'chai').calledOff, isTrue);
    });

    test("leaves someone else's hangout alone", () async {
      final container = await start([hangout(), other]);
      await container.read(hangoutsProvider.notifier).cancel('chai');
      expect(find(container, 'chai').calledOff, isFalse);
    });
  });

  group('when the phone cannot save', () {
    test('the change still shows and the student is told', () async {
      final container = await start([hangout(), other]);
      store.failSaves = true;

      final block = await container
          .read(hangoutsProvider.notifier)
          .join('chai');

      expect(block, isNull);
      expect(find(container, 'chai').isGoing(me), isTrue);
      expect(container.read(saveFailedProvider), isNotEmpty);
    });

    test('trying again saves everything and clears the warning', () async {
      final container = await start([hangout(), other]);
      store.failSaves = true;
      await container.read(hangoutsProvider.notifier).join('chai');

      store.failSaves = false;
      await container.read(hangoutsProvider.notifier).saveAgain();

      expect(container.read(saveFailedProvider), isEmpty);
      expect(store.saved!.first.isGoing(me), isTrue);
    });
  });

  group('starting up', () {
    test('the first launch gets the sample week and saves it', () async {
      final container = await start(null, campus: const SampleCampus());
      expect(
        container.read(hangoutsProvider).requireValue.length,
        greaterThan(20),
      );
      expect(store.saved, isNotNull);
    });

    test('new plans appear if the app stays open until they run out', () async {
      final container = await start([hangout()], campus: const SampleCampus());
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
