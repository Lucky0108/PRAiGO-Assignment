import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/hangout_store.dart';
import '../data/idea_store.dart';
import '../data/profile_store.dart';
import '../data/sample_campus.dart';
import '../models/hangout.dart';
import '../models/profile.dart';
import 'profile_notifier.dart';

/// Where hangouts are saved. Tests replace this with an in-memory version.
final hangoutStoreProvider = Provider<HangoutStore>(
  (ref) => PhoneHangoutStore(),
);

final ideaStoreProvider = Provider<IdeaStore>((ref) => PhoneIdeaStore());

final profileStoreProvider = Provider<ProfileStore>(
  (ref) => PhoneProfileStore(),
);

/// Everyone else on campus. Tests replace this with one where nobody moves.
final sampleCampusProvider = Provider<SampleCampus>(
  (ref) => const SampleCampus(),
);

/// The student using this phone, as others see them.
final currentStudentProvider = Provider<Student>(
  (ref) => (ref.watch(profileProvider).value ?? const Profile()).asStudent(),
);

/// What couldn't be saved on this phone, so the screen can say so.
final saveFailedProvider = NotifierProvider<SaveFailed, Set<String>>(
  SaveFailed.new,
);

class SaveFailed extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  /// Runs [save] and remembers whether [what] was saved.
  Future<void> watch(String what, Future<void> Function() save) async {
    try {
      await save();
      if (state.contains(what)) state = {...state}..remove(what);
    } catch (_) {
      state = {...state, what};
    }
  }
}

/// Reads the time. Tests replace this so they never depend on the real clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The current time for the screen, refreshed every 15 seconds so that
/// "in 20 min" counts down and hangouts drop off the feed when they start.
final nowProvider = NotifierProvider<NowNotifier, DateTime>(NowNotifier.new);

class NowNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final timer = Timer.periodic(const Duration(seconds: 15), (_) => refresh());
    ref.onDispose(timer.cancel);
    return ref.watch(clockProvider)();
  }

  void refresh() => state = ref.read(clockProvider)();
}
