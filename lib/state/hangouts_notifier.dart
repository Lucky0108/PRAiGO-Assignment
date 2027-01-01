import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hangout_store.dart';
import '../data/sample_hangouts.dart';
import '../models/hangout.dart';
import '../models/hangout_draft.dart';
import 'providers.dart';

/// Every hangout on campus. This is the only place that changes them.
final hangoutsProvider = AsyncNotifierProvider<HangoutsNotifier, List<Hangout>>(
  HangoutsNotifier.new,
);

class HangoutsNotifier extends AsyncNotifier<List<Hangout>> {
  HangoutStore get _store => ref.read(hangoutStoreProvider);
  Student get _me => ref.read(currentStudentProvider);
  DateTime get _now => ref.read(clockProvider)();

  @override
  Future<List<Hangout>> build() async {
    ref.listen(nowProvider, (_, now) => _topUp(now));

    final saved = await _store.load();
    final hangouts = saved == null
        ? sampleWeek(_now, _me)
        : keepCampusBusy(saved, _me, _now);
    if (!identical(hangouts, saved)) await _store.save(hangouts);
    return hangouts;
  }

  /// Joins a hangout. Returns the reason if that wasn't possible.
  ///
  /// The rule is checked here as well as on the button, because the hangout
  /// may have filled up or started since the button was drawn.
  Future<JoinBlock?> join(String id) async {
    final hangout = await _find(id);
    final block = hangout.joinBlock(_me, _now);
    if (block != null) return block;
    await _replace(hangout.withStudent(_me));
    return null;
  }

  /// Leaves a hangout. Returns the reason if that wasn't possible.
  Future<LeaveBlock?> leave(String id) async {
    final hangout = await _find(id);
    final block = hangout.leaveBlock(_me, _now);
    if (block != null) return block;
    await _replace(hangout.withoutStudent(_me));
    return null;
  }

  /// Adds a new hangout with the current student as host.
  Future<Hangout> create(HangoutDraft draft) async {
    await future;
    if (!draft.isValid(_now)) {
      throw ArgumentError.value(draft, 'draft', 'breaks the create rules');
    }
    final hangout = Hangout(
      id: '${_me.id}-${_now.microsecondsSinceEpoch}',
      title: draft.title.trim(),
      place: draft.place.trim(),
      findUs: draft.findUs.trim(),
      startsAt: draft.startsAt,
      maxPeople: draft.maxPeople,
      going: [_me],
    );
    await _update([...state.requireValue, hangout]);
    return hangout;
  }

  /// Calls off a hangout. Only the host can do this.
  Future<void> cancel(String id) async {
    final hangout = await _find(id);
    if (hangout.host != _me) return;
    await _update([...state.requireValue.where((other) => other.id != id)]);
  }

  Future<Hangout> _find(String id) async {
    await future; // Waits for the first load. After that it's instant.
    return state.requireValue.firstWhere((hangout) => hangout.id == id);
  }

  Future<void> _replace(Hangout changed) => _update([
    for (final hangout in state.requireValue)
      if (hangout.id == changed.id) changed else hangout,
  ]);

  /// Shows the change first and saves it second, so the screen never waits.
  Future<void> _update(List<Hangout> hangouts) {
    state = AsyncData(hangouts);
    return _store.save(hangouts);
  }

  void _topUp(DateTime now) {
    final hangouts = state.value;
    if (hangouts == null) return;
    final fresh = keepCampusBusy(hangouts, _me, now);
    if (!identical(fresh, hangouts)) _update(fresh);
  }
}
